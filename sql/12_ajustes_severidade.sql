-- =====================================================================
-- 12 - AJUSTE DA REGRA DE SEVERIDADE
-- Executar depois de 05_funcoes.sql (ou depois de restaurar o backup).
-- A severidade e calculada pela porcentagem do desvio em relacao a largura
-- da faixa operacional: <=5 baixa; <=12 media; <=25 alta; >25 critica.
-- Reclassifica alertas ja existentes para usar a mesma regra da funcao.
-- =====================================================================

-- Atualiza a funcao armazenada para que os proximos alertas usem a mesma regra.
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


UPDATE industrial.alerta a
SET severidade = CASE
    WHEN d.percentual_desvio <= 5 THEN 'baixa'
    WHEN d.percentual_desvio <= 12 THEN 'media'
    WHEN d.percentual_desvio <= 25 THEN 'alta'
    ELSE 'critica'
END
FROM (
    SELECT a2.id_alerta,
           (
               CASE
                   WHEN l.valor > s.limite_superior
                       THEN l.valor - s.limite_superior
                   ELSE s.limite_inferior - l.valor
               END
               / GREATEST(s.limite_superior - s.limite_inferior, 1)
           ) * 100 AS percentual_desvio
    FROM industrial.alerta a2
    JOIN industrial.leitura l ON l.id_leitura = a2.id_leitura
    JOIN industrial.sensor s ON s.id_sensor = l.id_sensor
    WHERE s.limite_inferior IS NOT NULL
      AND s.limite_superior IS NOT NULL
      AND (l.valor < s.limite_inferior OR l.valor > s.limite_superior)
) d
WHERE a.id_alerta = d.id_alerta;

-- Conferencia: nenhum alerta precisa ficar com severidade fora do dominio.
SELECT severidade, COUNT(*) AS quantidade
FROM industrial.alerta
GROUP BY severidade
ORDER BY severidade;
