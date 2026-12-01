-- =====================================================================
-- 07 - TRIGGER: geracao automatica de alertas
-- Executar DEPOIS de 02_dados_exemplo.sql e 05_funcoes.sql.
-- =====================================================================
SET search_path TO industrial, public;

-- Funcao executada pela trigger.
CREATE OR REPLACE FUNCTION industrial.trg_gerar_alerta()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN

    PERFORM industrial.fn_verificar_limites(
        NEW.id_leitura
    );

    RETURN NEW;

END;
$$;

DROP TRIGGER IF EXISTS trigger_verificar_leitura
ON industrial.leitura;

CREATE TRIGGER trigger_verificar_leitura
AFTER INSERT ON industrial.leitura
FOR EACH ROW
EXECUTE FUNCTION industrial.trg_gerar_alerta();

-- Teste do trigger: leitura de 110 C em sensor com limite superior de 90 C.
-- Execute o bloco para visualizar o alerta gerado. O ROLLBACK remove tanto
-- a leitura de teste quanto o alerta, preservando os totais do conjunto inicial.
BEGIN;
WITH leitura_teste AS (
    INSERT INTO industrial.leitura (data_hora, valor, qualidade, id_sensor)
    VALUES (CURRENT_TIMESTAMP, 110, 'boa', 1)
    RETURNING id_leitura
)
SELECT a.id_alerta, a.severidade, a.descricao, a.status, a.id_leitura
FROM industrial.alerta a
JOIN leitura_teste t ON t.id_leitura = a.id_leitura;
ROLLBACK;
