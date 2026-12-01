-- =====================================================================
-- 09 - TESTES DE AUTORIZACAO (MENOR PRIVILEGIO) E AUTENTICACAO
-- Executar como postgres, bloco a bloco, tirando print de cada resultado.
-- Os comandos marcados "ERRO ESPERADO" devem falhar com
-- "permission denied" - esse e o print que serve de evidencia.
-- =====================================================================

-- ---------------------------------------------------------------------
-- A) Matriz de privilegios (uma consulta mostra os 4 perfis)
-- ---------------------------------------------------------------------
SELECT r.rolname AS usuario,
       t.tabela,
       has_table_privilege(r.rolname, 'industrial.' || t.tabela, 'SELECT') AS pode_select,
       has_table_privilege(r.rolname, 'industrial.' || t.tabela, 'INSERT') AS pode_insert,
       has_table_privilege(r.rolname, 'industrial.' || t.tabela, 'UPDATE') AS pode_update,
       has_table_privilege(r.rolname, 'industrial.' || t.tabela, 'DELETE') AS pode_delete
FROM (VALUES ('admin_industrial'), ('operador'),
             ('gestor_engenheiro'), ('somente_leitura')) AS r(rolname)
CROSS JOIN (VALUES ('equipamento'), ('leitura'), ('alerta')) AS t(tabela)
ORDER BY r.rolname, t.tabela;

-- ---------------------------------------------------------------------
-- B) somente_leitura: SELECT ok; INSERT/UPDATE/DELETE negados
-- ---------------------------------------------------------------------
SET ROLE somente_leitura;
SELECT * FROM industrial.equipamento;                                   -- OK
INSERT INTO industrial.leitura (data_hora, valor, qualidade, id_sensor)
VALUES (CURRENT_TIMESTAMP, 50, 'boa', 1);                               -- ERRO ESPERADO
UPDATE industrial.equipamento SET status = 'inativo' WHERE id_equipamento = 1;  -- ERRO ESPERADO
DELETE FROM industrial.leitura WHERE id_leitura = 1;                    -- ERRO ESPERADO
RESET ROLE;

-- ---------------------------------------------------------------------
-- C) operador: consulta/insere leitura; UPDATE/DELETE negados
-- (o insert abaixo aciona o trigger e pode gerar alerta)
-- ---------------------------------------------------------------------
SET ROLE operador;
SELECT * FROM industrial.sensor;                                        -- OK
BEGIN;
INSERT INTO industrial.leitura (data_hora, valor, qualidade, id_sensor)
VALUES (CURRENT_TIMESTAMP, 55, 'boa', 1);                               -- OK
ROLLBACK;
UPDATE industrial.leitura SET valor = 0 WHERE id_leitura = 1;           -- ERRO ESPERADO
DELETE FROM industrial.alerta WHERE id_alerta = 1;                      -- ERRO ESPERADO
SELECT * FROM industrial.manutencao;                                    -- ERRO ESPERADO (sem acesso)
RESET ROLE;

-- ---------------------------------------------------------------------
-- D) gestor_engenheiro: views ok; tabelas base negadas
-- ---------------------------------------------------------------------
SET ROLE gestor_engenheiro;
SELECT * FROM industrial.vw_resumo_leituras;                            -- OK
SELECT * FROM industrial.vw_alertas_equipamentos;                       -- OK
SELECT * FROM industrial.leitura;                                       -- ERRO ESPERADO
INSERT INTO industrial.leitura (data_hora, valor, qualidade, id_sensor)
VALUES (CURRENT_TIMESTAMP, 50, 'boa', 1);                               -- ERRO ESPERADO
RESET ROLE;

-- ---------------------------------------------------------------------
-- E) admin_industrial: acesso amplo
-- ---------------------------------------------------------------------
SET ROLE admin_industrial;
SELECT COUNT(*) FROM industrial.equipamento;                            -- OK
RESET ROLE;

-- ---------------------------------------------------------------------
-- F) Autenticacao: usuario conectado (rodar em cada conexao do pgAdmin)
-- ---------------------------------------------------------------------
SELECT CURRENT_USER AS usuario_conectado,
       CURRENT_DATABASE() AS banco_conectado;

-- Formato de armazenamento das senhas (deve iniciar com SCRAM-SHA-256)
SELECT rolname AS usuario,
       LEFT(rolpassword, 14) AS formato_da_senha
FROM pg_authid
WHERE rolname IN ('admin_industrial', 'operador',
                  'gestor_engenheiro', 'somente_leitura')
ORDER BY rolname;

SELECT current_setting('password_encryption') AS criptografia_de_senha,
       version() AS versao_do_servidor;

-- Localizacao do pg_hba.conf e recarga da configuracao
SHOW hba_file;
SELECT pg_reload_conf();

-- Regras ativas do pg_hba.conf (evidencia do scram-sha-256)
SELECT line_number AS linha, type AS tipo, database AS banco,
       user_name AS usuario, address AS endereco,
       auth_method AS metodo, error AS erro
FROM pg_hba_file_rules
ORDER BY line_number
LIMIT 12;
