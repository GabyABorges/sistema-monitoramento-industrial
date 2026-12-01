-- =====================================================================
-- 05 - FUNCOES
-- =====================================================================
SET search_path TO industrial, public;

-- FUNCAO 1: media das leituras de um sensor em um periodo
CREATE OR REPLACE FUNCTION industrial.fn_media_leituras(
    p_id_sensor INTEGER,
    p_data_inicio TIMESTAMP,
    p_data_fim TIMESTAMP
)
RETURNS NUMERIC(12,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_media NUMERIC(12,2);
BEGIN

    IF p_data_inicio IS NULL OR p_data_fim IS NULL THEN
        RAISE EXCEPTION
            'As datas inicial e final sao obrigatorias.';
    END IF;

    IF p_data_inicio > p_data_fim THEN
        RAISE EXCEPTION
            'A data inicial nao pode ser maior que a data final.';
    END IF;

    SELECT ROUND(AVG(valor), 2)
    INTO v_media
    FROM industrial.leitura
    WHERE id_sensor = p_id_sensor
      AND data_hora BETWEEN p_data_inicio AND p_data_fim
      AND qualidade IS DISTINCT FROM 'ruim';

    RETURN v_media;

END;
$$;


-- FUNCAO 2: verifica limites e gera alerta
CREATE OR REPLACE FUNCTION industrial.fn_verificar_limites(
    p_id_leitura INTEGER
)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_leitura RECORD;
    v_severidade VARCHAR(20);
    v_descricao VARCHAR(250);
    v_id_alerta INTEGER;
    v_desvio NUMERIC;
    v_faixa NUMERIC;
    v_percentual_desvio NUMERIC;
BEGIN

    SELECT
        l.id_leitura,
        l.valor,
        l.qualidade,
        s.tag AS sensor,
        s.limite_inferior,
        s.limite_superior
    INTO v_leitura
    FROM industrial.leitura l
    JOIN industrial.sensor s
        ON s.id_sensor = l.id_sensor
    WHERE l.id_leitura = p_id_leitura;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Leitura % nao encontrada.', p_id_leitura;
    END IF;

    -- Leituras de qualidade ruim nao geram alertas.
    IF v_leitura.qualidade = 'ruim' THEN
        RETURN NULL;
    END IF;

    -- Nao verifica sensores sem limites configurados.
    IF v_leitura.limite_inferior IS NULL
       OR v_leitura.limite_superior IS NULL THEN
        RETURN NULL;
    END IF;

    -- Verifica se existe alguma violacao dos limites.
    IF v_leitura.valor >= v_leitura.limite_inferior
       AND v_leitura.valor <= v_leitura.limite_superior THEN
        RETURN NULL;
    END IF;

    -- Evita gerar dois alertas para a mesma leitura.
    SELECT id_alerta
    INTO v_id_alerta
    FROM industrial.alerta
    WHERE id_leitura = p_id_leitura
    LIMIT 1;

    IF FOUND THEN
        RETURN v_id_alerta;
    END IF;

    -- Calcula o desvio em relacao ao limite ultrapassado.
    v_faixa := GREATEST(
        v_leitura.limite_superior -
        v_leitura.limite_inferior,
        1
    );

    IF v_leitura.valor > v_leitura.limite_superior THEN
        v_desvio :=
            v_leitura.valor - v_leitura.limite_superior;
    ELSE
        v_desvio :=
            v_leitura.limite_inferior - v_leitura.valor;
    END IF;

    -- Severidade proporcional ao tamanho da faixa operacional.
    -- Ate 5%: baixa; ate 12%: media; ate 25%: alta; acima de 25%: critica.
    v_percentual_desvio := (v_desvio / v_faixa) * 100;

    IF v_percentual_desvio <= 5 THEN
        v_severidade := 'baixa';
    ELSIF v_percentual_desvio <= 12 THEN
        v_severidade := 'media';
    ELSIF v_percentual_desvio <= 25 THEN
        v_severidade := 'alta';
    ELSE
        v_severidade := 'critica';
    END IF;

    v_descricao := FORMAT(
        'Valor %s fora dos limites do sensor %s. Limite inferior: %s. Limite superior: %s.',
        v_leitura.valor,
        v_leitura.sensor,
        v_leitura.limite_inferior,
        v_leitura.limite_superior
    );

    -- Insere automaticamente o alerta.
    INSERT INTO industrial.alerta (
        data_hora,
        severidade,
        descricao,
        status,
        id_leitura
    )
    VALUES (
        CURRENT_TIMESTAMP,
        v_severidade,
        v_descricao,
        'aberto',
        p_id_leitura
    )
    RETURNING id_alerta INTO v_id_alerta;

    RETURN v_id_alerta;

END;
$$;

-- Testes
SELECT industrial.fn_media_leituras(1, '2026-11-20 00:00:00', '2026-11-27 23:59:59') AS media_leituras;

-- Leitura 8 (62.4 C) esta dentro dos limites: retorna NULL.
SELECT industrial.fn_verificar_limites(8);
