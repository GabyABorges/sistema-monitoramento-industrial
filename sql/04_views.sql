-- =====================================================================
-- 04 - VIEWS
-- =====================================================================
SET search_path TO industrial, public;

-- VIEW 1: Resumo das leituras por sensor
-- Apresenta quantidade, media, minimo e maximo das leituras.
CREATE OR REPLACE VIEW industrial.vw_resumo_leituras AS
SELECT
    s.id_sensor,
    s.tag AS sensor,
    ts.nome AS tipo_sensor,
    u.sigla AS unidade,
    COUNT(l.id_leitura) AS quantidade_leituras,
    ROUND(AVG(l.valor), 2) AS media,
    MIN(l.valor) AS valor_minimo,
    MAX(l.valor) AS valor_maximo
FROM industrial.sensor s
JOIN industrial.tipo_sensor ts
    ON ts.id_tipo_sensor = s.id_tipo_sensor
JOIN industrial.unidade_medida u
    ON u.id_unidade = s.id_unidade
LEFT JOIN industrial.leitura l
    ON l.id_sensor = s.id_sensor
   AND l.qualidade IS DISTINCT FROM 'ruim'
GROUP BY
    s.id_sensor,
    s.tag,
    ts.nome,
    u.sigla;

-- VIEW 2: Alertas dos equipamentos
-- Apresenta alertas associados aos equipamentos e sensores.
CREATE OR REPLACE VIEW industrial.vw_alertas_equipamentos AS
SELECT
    a.id_alerta,
    a.data_hora,
    a.severidade,
    a.descricao,
    a.status,
    e.tag AS equipamento,
    e.nome AS nome_equipamento,
    s.tag AS sensor,
    l.valor AS valor_registrado,
    u.sigla AS unidade
FROM industrial.alerta a
JOIN industrial.leitura l
    ON l.id_leitura = a.id_leitura
JOIN industrial.sensor s
    ON s.id_sensor = l.id_sensor
JOIN industrial.equipamento e
    ON e.id_equipamento = s.id_equipamento
JOIN industrial.unidade_medida u
    ON u.id_unidade = s.id_unidade;

-- Testes
SELECT * FROM industrial.vw_resumo_leituras ORDER BY id_sensor;
SELECT * FROM industrial.vw_alertas_equipamentos ORDER BY id_alerta;
