-- =====================================================================
-- 06 - PROCEDURES
-- =====================================================================
SET search_path TO industrial, public;

-- Registra uma manutencao e associa um ou mais tecnicos.
-- Possui tratamento de excecao (foreign_key_violation, unique_violation).
CREATE OR REPLACE PROCEDURE industrial.sp_registrar_manutencao(
    p_id_equipamento INTEGER,
    p_id_tipo_manutencao INTEGER,
    p_data_inicio TIMESTAMP,
    p_descricao VARCHAR(250),
    p_ids_tecnicos INTEGER[]
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_id_manutencao INTEGER;
    v_id_tecnico INTEGER;
BEGIN

    IF p_data_inicio IS NULL THEN
        RAISE EXCEPTION
            'A data de inicio e obrigatoria.';
    END IF;

    IF p_ids_tecnicos IS NULL
       OR CARDINALITY(p_ids_tecnicos) = 0 THEN
        RAISE EXCEPTION
            'Informe pelo menos um tecnico.';
    END IF;

    -- Registra a manutencao.
    INSERT INTO industrial.manutencao (
        data_inicio,
        descricao,
        status,
        id_equipamento,
        id_tipo_manutencao
    )
    VALUES (
        p_data_inicio,
        p_descricao,
        'aberta',
        p_id_equipamento,
        p_id_tipo_manutencao
    )
    RETURNING id_manutencao
    INTO v_id_manutencao;

    -- Associa os tecnicos a manutencao.
    FOREACH v_id_tecnico IN ARRAY p_ids_tecnicos
    LOOP

        INSERT INTO industrial.manutencao_tecnico (
            id_manutencao,
            id_tecnico,
            funcao_exercida
        )
        VALUES (
            v_id_manutencao,
            v_id_tecnico,
            'Responsavel'
        );

    END LOOP;

    RAISE NOTICE
        'Manutencao % registrada com sucesso.',
        v_id_manutencao;

EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE EXCEPTION
            'Erro: equipamento, tipo de manutencao ou tecnico inexistente.';

    WHEN unique_violation THEN
        RAISE EXCEPTION
            'Erro: tecnico duplicado na mesma manutencao.';

END;
$$;

-- Teste (sucesso) isolado em transacao.
-- O ROLLBACK preserva os 5 registros de manutencao do conjunto de exemplo.
BEGIN;
CALL industrial.sp_registrar_manutencao(
    1, 1, CURRENT_TIMESTAMP, 'Manutencao preventiva de teste', ARRAY[1,2]
);
ROLLBACK;

-- Teste (excecao: tecnico inexistente -> foreign_key_violation tratada)
-- CALL industrial.sp_registrar_manutencao(
--     1, 1, CURRENT_TIMESTAMP, 'Teste com tecnico invalido', ARRAY[99]
-- );
