-- =====================================================================
-- 03 - CONSULTAS (11)
-- =====================================================================

-- Consulta 1: equipamentos por planta e linha de producao
SELECT p.nome AS planta,
       l.nome AS linha,
       e.tag,
       e.nome AS equipamento,
       e.status
FROM industrial.equipamento e
JOIN industrial.linha_producao l ON l.id_linha = e.id_linha
JOIN industrial.planta p ON p.id_planta = l.id_planta
ORDER BY p.nome, l.nome, e.tag;

-- Consulta 2: leituras de um sensor em um intervalo de tempo
SELECT s.tag AS sensor,
       l.data_hora,
       l.valor,
       u.sigla AS unidade
FROM industrial.leitura l
JOIN industrial.sensor s ON s.id_sensor = l.id_sensor
JOIN industrial.unidade_medida u ON u.id_unidade = s.id_unidade
WHERE s.tag = 'TT-MOT-001'
  AND l.data_hora BETWEEN '2026-11-22 00:00:00' AND '2026-11-25 23:59:59'
ORDER BY l.data_hora;

-- Consulta 3: estatisticas das leituras por sensor (leituras validas)
SELECT s.tag AS sensor,
       t.nome AS tipo,
       COUNT(*) AS qtd_leituras,
       ROUND(AVG(l.valor), 2) AS media,
       MIN(l.valor) AS minimo,
       MAX(l.valor) AS maximo,
       u.sigla AS unidade
FROM industrial.leitura l
JOIN industrial.sensor s ON s.id_sensor = l.id_sensor
JOIN industrial.tipo_sensor t ON t.id_tipo_sensor = s.id_tipo_sensor
JOIN industrial.unidade_medida u ON u.id_unidade = s.id_unidade
WHERE l.qualidade IS DISTINCT FROM 'ruim'
GROUP BY s.tag, t.nome, u.sigla
ORDER BY s.tag;

-- Consulta 4: leituras fora dos limites do sensor
SELECT e.tag AS equipamento,
       s.tag AS sensor,
       l.data_hora,
       l.valor,
       s.limite_inferior,
       s.limite_superior,
       CASE WHEN l.valor > s.limite_superior
            THEN 'acima do limite superior'
            ELSE 'abaixo do limite inferior'
       END AS situacao
FROM industrial.leitura l
JOIN industrial.sensor s ON s.id_sensor = l.id_sensor
JOIN industrial.equipamento e ON e.id_equipamento = s.id_equipamento
WHERE l.valor < s.limite_inferior
   OR l.valor > s.limite_superior
ORDER BY l.data_hora;

-- Consulta 5: equipamentos criticos (ranking por alertas)
SELECT e.tag,
       e.nome AS equipamento,
       COUNT(*) AS total_alertas,
       COUNT(*) FILTER (WHERE a.severidade = 'critica') AS alertas_criticos,
       COUNT(*) FILTER (WHERE a.status <> 'resolvido') AS alertas_pendentes
FROM industrial.equipamento e
JOIN industrial.sensor s ON s.id_equipamento = e.id_equipamento
JOIN industrial.leitura l ON l.id_sensor = s.id_sensor
JOIN industrial.alerta a ON a.id_leitura = l.id_leitura
GROUP BY e.id_equipamento, e.tag, e.nome
ORDER BY alertas_criticos DESC, total_alertas DESC;

-- Consulta 6: equipamentos que nunca geraram alerta
SELECT e.tag, e.nome AS equipamento, e.status
FROM industrial.equipamento e
WHERE NOT EXISTS (
    SELECT 1
    FROM industrial.sensor s
    JOIN industrial.leitura l ON l.id_sensor = s.id_sensor
    JOIN industrial.alerta a ON a.id_leitura = l.id_leitura
    WHERE s.id_equipamento = e.id_equipamento
)
ORDER BY e.tag;

-- Consulta 7: quantidade de leituras e de alertas por dia
SELECT DATE(l.data_hora) AS dia,
       COUNT(DISTINCT l.id_leitura) AS qtd_leituras,
       COUNT(a.id_alerta) AS qtd_alertas
FROM industrial.leitura l
LEFT JOIN industrial.alerta a ON a.id_leitura = l.id_leitura
GROUP BY DATE(l.data_hora)
ORDER BY dia;

-- Consulta 8: ultima leitura registrada de cada sensor
SELECT s.tag AS sensor,
       l.data_hora,
       l.valor,
       u.sigla AS unidade
FROM industrial.sensor s
JOIN industrial.leitura l ON l.id_sensor = s.id_sensor
JOIN industrial.unidade_medida u ON u.id_unidade = s.id_unidade
WHERE l.data_hora = (
    SELECT MAX(l2.data_hora)
    FROM industrial.leitura l2
    WHERE l2.id_sensor = s.id_sensor
)
ORDER BY s.tag;

-- Consulta 9: manutencoes com os tecnicos envolvidos
SELECT m.id_manutencao,
       e.tag AS equipamento,
       tm.nome AS tipo,
       m.status,
       m.data_inicio,
       m.data_fim,
       STRING_AGG(t.nome || ' (' || COALESCE(mt.funcao_exercida, '-') || ')',
                  ', ' ORDER BY t.nome) AS tecnicos
FROM industrial.manutencao m
JOIN industrial.equipamento e ON e.id_equipamento = m.id_equipamento
JOIN industrial.tipo_manutencao tm ON tm.id_tipo_manutencao = m.id_tipo_manutencao
JOIN industrial.manutencao_tecnico mt ON mt.id_manutencao = m.id_manutencao
JOIN industrial.tecnico t ON t.id_tecnico = mt.id_tecnico
GROUP BY m.id_manutencao, e.tag, tm.nome, m.status, m.data_inicio, m.data_fim
ORDER BY m.data_inicio;

-- Consulta 10: duracao media das manutencoes concluidas por tipo
SELECT tm.nome AS tipo,
       COUNT(*) AS qtd_concluidas,
       AVG(m.data_fim - m.data_inicio) AS duracao_media
FROM industrial.manutencao m
JOIN industrial.tipo_manutencao tm ON tm.id_tipo_manutencao = m.id_tipo_manutencao
WHERE m.status = 'concluida'
GROUP BY tm.nome
ORDER BY duracao_media DESC;

-- Consulta 11: sensores com mais de uma ocorrencia fora dos limites
SELECT s.tag AS sensor,
       COUNT(*) AS ocorrencias
FROM industrial.leitura l
JOIN industrial.sensor s ON s.id_sensor = l.id_sensor
WHERE l.valor < s.limite_inferior
   OR l.valor > s.limite_superior
GROUP BY s.tag
HAVING COUNT(*) > 1
ORDER BY ocorrencias DESC, s.tag;
