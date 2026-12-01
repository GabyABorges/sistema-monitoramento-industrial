-- =====================================================================
-- 02 - POPULACAO COM DADOS DE EXEMPLO
-- IMPORTANTE: executar ANTES do trigger (07_triggers.sql). Se o trigger
-- ja existir, cada leitura fora dos limites geraria um alerta duplicado
-- ao lado dos alertas inseridos manualmente abaixo.
-- =====================================================================
SET search_path TO industrial, public;

BEGIN;

-- PLANTA
INSERT INTO industrial.planta (id_planta, nome, localizacao, responsavel) VALUES
(1, 'Planta Industrial Sul', 'Distrito Industrial, Minas Gerais', 'Carlos Menezes');

-- LINHA_PRODUCAO
INSERT INTO industrial.linha_producao (id_linha, nome, descricao, id_planta) VALUES
(1, 'Linha de Usinagem', 'Usinagem e acabamento de peças metálicas', 1),
(2, 'Linha de Tratamento Térmico', 'Fornos de têmpera e revenimento', 1);

-- EQUIPAMENTO
INSERT INTO industrial.equipamento (id_equipamento, tag, nome, fabricante, modelo, data_instalacao, status, id_linha) VALUES
(1, 'MOT-001', 'Motor Elétrico Principal', 'WEG', 'W22 75cv', '2022-03-15', 'ativo', 1),
(2, 'BMB-001', 'Bomba Centrífuga de Refrigeração', 'KSB', 'Meganorm 50-200', '2021-08-10', 'ativo', 1),
(3, 'CMP-001', 'Compressor de Ar', 'Schulz', 'SRP 3025', '2020-11-05', 'ativo', 1),
(4, 'FRN-001', 'Forno de Têmpera', 'Thermotec', 'FT-200', '2019-05-20', 'ativo', 2),
(5, 'FRN-002', 'Forno de Revenimento', 'Thermotec', 'FR-100', '2023-01-12', 'manutencao', 2),
(6, 'EXA-001', 'Exaustor Industrial', 'Ventec', 'EX-450', '2018-09-30', 'inativo', 2);

-- TIPO_SENSOR
INSERT INTO industrial.tipo_sensor (id_tipo_sensor, nome, descricao) VALUES
(1, 'Temperatura', 'Mede a temperatura de componentes e ambientes'),
(2, 'Vibração', 'Mede a vibração mecânica de máquinas rotativas'),
(3, 'Corrente elétrica', 'Mede a corrente consumida por motores e cargas'),
(4, 'Pressão', 'Mede a pressão de fluidos e gases');

-- UNIDADE_MEDIDA
INSERT INTO industrial.unidade_medida (id_unidade, sigla, descricao) VALUES
(1, '°C', 'Graus Celsius'),
(2, 'mm/s', 'Milímetros por segundo (velocidade de vibração)'),
(3, 'A', 'Ampère'),
(4, 'bar', 'Bar (pressão)');

-- SENSOR
INSERT INTO industrial.sensor (id_sensor, tag, descricao, limite_inferior, limite_superior, id_equipamento, id_tipo_sensor, id_unidade) VALUES
(1, 'TT-MOT-001', 'Temperatura do enrolamento do motor', 20, 90, 1, 1, 1),
(2, 'VT-MOT-001', 'Vibração no mancal do motor', 0, 7.1, 1, 2, 2),
(3, 'IT-MOT-001', 'Corrente de alimentação do motor', 0, 45, 1, 3, 3),
(4, 'PT-BMB-001', 'Pressão de descarga da bomba', 1.5, 6, 2, 4, 4),
(5, 'TT-BMB-001', 'Temperatura do mancal da bomba', 20, 75, 2, 1, 1),
(6, 'PT-CMP-001', 'Pressão da linha de ar comprimido', 6, 9, 3, 4, 4),
(7, 'TT-FRN-001', 'Temperatura da câmara do forno de têmpera', 700, 900, 4, 1, 1),
(8, 'TT-FRN-002', 'Temperatura da câmara do forno de revenimento', 400, 600, 5, 1, 1),
(9, 'VT-VEN-001', 'Vibração do exaustor', 0, 7.1, 6, 2, 2);

-- LEITURA (49 leituras entre 20/11/2026 e 27/11/2026; algumas fora dos limites)
INSERT INTO industrial.leitura (id_leitura, data_hora, valor, qualidade, id_sensor) VALUES
(1, '2026-11-20 06:00:00', 7.8, 'boa', 6),
(2, '2026-11-20 08:00:00', 1.9, 'boa', 9),
(3, '2026-11-21 07:30:00', 4.2, 'boa', 4),
(4, '2026-11-21 07:35:00', 48.5, 'boa', 5),
(5, '2026-11-21 08:00:00', 2.2, 'boa', 9),
(6, '2026-11-21 09:00:00', 820.5, 'boa', 7),
(7, '2026-11-21 12:00:00', 8.1, 'boa', 6),
(8, '2026-11-22 08:00:00', 62.4, 'boa', 1),
(9, '2026-11-22 08:05:00', 2.3, 'boa', 2),
(10, '2026-11-22 08:10:00', 38.2, 'boa', 3),
(11, '2026-11-22 09:00:00', 835, 'boa', 7),
(12, '2026-11-22 14:30:00', 71.8, 'boa', 1),
(13, '2026-11-22 14:35:00', 3.1, 'boa', 2),
(14, '2026-11-22 14:40:00', 41.5, 'boa', 3),
(15, '2026-11-22 15:10:00', 4.5, 'boa', 4),
(16, '2026-11-22 15:15:00', 52.3, 'boa', 5),
(17, '2026-11-22 18:00:00', 7.5, 'boa', 6),
(18, '2026-11-23 09:00:00', 810.2, 'boa', 7),
(19, '2026-11-23 09:15:00', 68.2, 'boa', 1),
(20, '2026-11-23 09:20:00', 2.8, 'boa', 2),
(21, '2026-11-23 09:25:00', 39.7, 'boa', 3),
(22, '2026-11-23 10:00:00', 4.1, 'boa', 4),
(23, '2026-11-23 10:05:00', 55.1, 'boa', 5),
(24, '2026-11-24 00:00:00', 8.9, 'boa', 6),
(25, '2026-11-24 09:00:00', 845.7, 'boa', 7),
(26, '2026-11-24 10:00:00', 455, 'boa', 8),
(27, '2026-11-24 12:40:00', 1.1, 'boa', 4),
(28, '2026-11-24 12:45:00', 49.8, 'boa', 5),
(29, '2026-11-24 16:45:00', 93.5, 'boa', 1),
(30, '2026-11-24 16:50:00', 8.4, 'boa', 2),
(31, '2026-11-24 16:55:00', 36.9, 'boa', 3),
(32, '2026-11-24 22:00:00', 470.3, 'boa', 8),
(33, '2026-11-25 06:00:00', 9.6, 'boa', 6),
(34, '2026-11-25 08:30:00', 120.5, 'ruim', 8),
(35, '2026-11-25 11:00:00', 66.9, 'boa', 1),
(36, '2026-11-25 11:05:00', 3, 'boa', 2),
(37, '2026-11-25 11:10:00', 47.8, 'boa', 3),
(38, '2026-11-25 18:20:00', 4.4, 'boa', 4),
(39, '2026-11-25 18:25:00', 50.2, 'boa', 5),
(40, '2026-11-25 21:30:00', 930.4, 'boa', 7),
(41, '2026-11-26 07:50:00', 4.3, 'boa', 4),
(42, '2026-11-26 09:00:00', 828.9, 'boa', 7),
(43, '2026-11-26 12:00:00', 8, 'boa', 6),
(44, '2026-11-26 13:20:00', 97.2, 'boa', 1),
(45, '2026-11-26 13:25:00', 2.6, 'boa', 2),
(46, '2026-11-26 13:30:00', 40.1, 'boa', 3),
(47, '2026-11-27 03:10:00', 1015, 'boa', 7),
(48, '2026-11-27 09:40:00', 12.8, 'boa', 2),
(49, '2026-11-27 11:30:00', 81.6, 'boa', 5);

-- ALERTA (10 alertas, um para cada leitura fora dos limites com qualidade valida)
INSERT INTO industrial.alerta (id_alerta, data_hora, severidade, descricao, status, id_leitura) VALUES
(1, '2026-11-24 12:40:02', 'media', 'Pressão de descarga da bomba abaixo do limite inferior (1.1 bar contra limite de 1.5 bar) - sensor PT-BMB-001', 'resolvido', 27),
(2, '2026-11-24 16:45:02', 'baixa', 'Temperatura do enrolamento acima do limite superior (93.5 °C contra limite de 90 °C) - sensor TT-MOT-001', 'resolvido', 29),
(3, '2026-11-24 16:50:02', 'alta', 'Vibração do motor acima do limite superior (8.4 mm/s contra limite de 7.1 mm/s) - sensor VT-MOT-001', 'resolvido', 30),
(4, '2026-11-25 06:00:02', 'alta', 'Pressão da linha de ar comprimido acima do limite superior (9.6 bar contra limite de 9 bar) - sensor PT-CMP-001', 'resolvido', 33),
(5, '2026-11-25 11:10:02', 'media', 'Corrente do motor acima do limite superior (47.8 A contra limite de 45 A) - sensor IT-MOT-001', 'resolvido', 37),
(6, '2026-11-25 21:30:02', 'alta', 'Temperatura da câmara do forno acima do limite superior (930.4 °C contra limite de 900 °C) - sensor TT-FRN-001', 'em_atendimento', 40),
(7, '2026-11-26 13:20:02', 'media', 'Temperatura do enrolamento acima do limite superior (97.2 °C contra limite de 90 °C) - sensor TT-MOT-001', 'em_atendimento', 44),
(8, '2026-11-27 03:10:02', 'critica', 'Temperatura da câmara do forno acima do limite superior (1015 °C contra limite de 900 °C) - sensor TT-FRN-001', 'aberto', 47),
(9, '2026-11-27 09:40:02', 'critica', 'Vibração do motor acima do limite superior (12.8 mm/s contra limite de 7.1 mm/s) - sensor VT-MOT-001', 'aberto', 48),
(10, '2026-11-27 11:30:02', 'media', 'Temperatura do mancal acima do limite superior (81.6 °C contra limite de 75 °C) - sensor TT-BMB-001', 'aberto', 49);

-- TECNICO
INSERT INTO industrial.tecnico (id_tecnico, nome, especialidade, contato) VALUES
(1, 'Ricardo Alves', 'Mecânica', '(11) 90000-0001'),
(2, 'Fernanda Costa', 'Elétrica', '(11) 90000-0002'),
(3, 'Paulo Henrique', 'Instrumentação', '(11) 90000-0003'),
(4, 'Mariana Lopes', 'Automação', '(11) 90000-0004');

-- TIPO_MANUTENCAO
INSERT INTO industrial.tipo_manutencao (id_tipo_manutencao, nome, descricao) VALUES
(1, 'Preventiva', 'Realizada em intervalos programados para evitar falhas'),
(2, 'Corretiva', 'Realizada após a ocorrência de uma falha'),
(3, 'Preditiva', 'Baseada na análise de condição e tendência dos equipamentos');

-- MANUTENCAO
INSERT INTO industrial.manutencao (id_manutencao, data_inicio, data_fim, descricao, status, id_equipamento, id_tipo_manutencao) VALUES
(1, '2026-10-05 08:00', '2026-10-05 12:30', 'Revisão trimestral do motor: lubrificação e reaperto de bornes', 'concluida', 1, 1),
(2, '2026-11-10 14:00', '2026-11-11 10:00', 'Troca do selo mecânico da bomba de refrigeração', 'concluida', 2, 2),
(3, '2026-11-18 09:00', '2026-11-18 16:00', 'Análise de vibração e termografia do compressor', 'concluida', 3, 3),
(4, '2026-11-25 09:00', NULL, 'Substituição das resistências do forno de revenimento', 'em_andamento', 5, 2),
(5, '2026-11-30 08:00', NULL, 'Calibração dos termopares do forno de têmpera', 'aberta', 4, 1);

-- MANUTENCAO_TECNICO
INSERT INTO industrial.manutencao_tecnico (id_manutencao, id_tecnico, funcao_exercida) VALUES
(1, 1, 'Responsável'),
(1, 2, 'Auxiliar'),
(2, 1, 'Responsável'),
(3, 3, 'Responsável'),
(3, 2, 'Auxiliar'),
(4, 2, 'Responsável'),
(4, 4, 'Auxiliar'),
(5, 3, 'Responsável');

-- Ajuste das sequences (os ids foram inseridos manualmente)
SELECT setval(pg_get_serial_sequence('industrial.planta', 'id_planta'), (SELECT MAX(id_planta) FROM industrial.planta));
SELECT setval(pg_get_serial_sequence('industrial.linha_producao', 'id_linha'), (SELECT MAX(id_linha) FROM industrial.linha_producao));
SELECT setval(pg_get_serial_sequence('industrial.equipamento', 'id_equipamento'), (SELECT MAX(id_equipamento) FROM industrial.equipamento));
SELECT setval(pg_get_serial_sequence('industrial.tipo_sensor', 'id_tipo_sensor'), (SELECT MAX(id_tipo_sensor) FROM industrial.tipo_sensor));
SELECT setval(pg_get_serial_sequence('industrial.unidade_medida', 'id_unidade'), (SELECT MAX(id_unidade) FROM industrial.unidade_medida));
SELECT setval(pg_get_serial_sequence('industrial.sensor', 'id_sensor'), (SELECT MAX(id_sensor) FROM industrial.sensor));
SELECT setval(pg_get_serial_sequence('industrial.leitura', 'id_leitura'), (SELECT MAX(id_leitura) FROM industrial.leitura));
SELECT setval(pg_get_serial_sequence('industrial.alerta', 'id_alerta'), (SELECT MAX(id_alerta) FROM industrial.alerta));
SELECT setval(pg_get_serial_sequence('industrial.tecnico', 'id_tecnico'), (SELECT MAX(id_tecnico) FROM industrial.tecnico));
SELECT setval(pg_get_serial_sequence('industrial.tipo_manutencao', 'id_tipo_manutencao'), (SELECT MAX(id_tipo_manutencao) FROM industrial.tipo_manutencao));
SELECT setval(pg_get_serial_sequence('industrial.manutencao', 'id_manutencao'), (SELECT MAX(id_manutencao) FROM industrial.manutencao));

COMMIT;

-- ---------------------------------------------------------------------
-- VERIFICACAO: quantidade de registros por tabela
-- ---------------------------------------------------------------------
SELECT 'planta' AS tabela, COUNT(*) AS registros FROM industrial.planta
UNION ALL SELECT 'linha_producao', COUNT(*) FROM industrial.linha_producao
UNION ALL SELECT 'equipamento', COUNT(*) FROM industrial.equipamento
UNION ALL SELECT 'tipo_sensor', COUNT(*) FROM industrial.tipo_sensor
UNION ALL SELECT 'unidade_medida', COUNT(*) FROM industrial.unidade_medida
UNION ALL SELECT 'sensor', COUNT(*) FROM industrial.sensor
UNION ALL SELECT 'leitura', COUNT(*) FROM industrial.leitura
UNION ALL SELECT 'alerta', COUNT(*) FROM industrial.alerta
UNION ALL SELECT 'tecnico', COUNT(*) FROM industrial.tecnico
UNION ALL SELECT 'tipo_manutencao', COUNT(*) FROM industrial.tipo_manutencao
UNION ALL SELECT 'manutencao', COUNT(*) FROM industrial.manutencao
UNION ALL SELECT 'manutencao_tecnico', COUNT(*) FROM industrial.manutencao_tecnico
ORDER BY tabela;
