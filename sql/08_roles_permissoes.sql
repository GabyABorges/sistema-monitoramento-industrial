-- =====================================================================
-- 08 - USUARIOS (ROLES), GRANT E REVOKE
-- Executar como superusuario depois de criar tabelas, views, funcoes,
-- procedure e trigger. Este script NAO define nem armazena senhas.
-- Configure senhas localmente no psql com \password, sem publica-las no repositorio.
-- =====================================================================

SET password_encryption = 'scram-sha-256';

-- Cria os perfis caso ainda nao existam. O arquivo usuarios_roles.sql
-- tambem pode ser executado antes do restore para preparar os nomes das roles.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'admin_industrial') THEN
        CREATE ROLE admin_industrial NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'operador') THEN
        CREATE ROLE operador NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'gestor_engenheiro') THEN
        CREATE ROLE gestor_engenheiro NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'somente_leitura') THEN
        CREATE ROLE somente_leitura NOLOGIN;
    END IF;
END;
$$;

-- Garante login e atributos limitados, sem definir senhas no arquivo versionado.
ALTER ROLE admin_industrial WITH LOGIN NOSUPERUSER INHERIT NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE operador WITH LOGIN NOSUPERUSER INHERIT NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE gestor_engenheiro WITH LOGIN NOSUPERUSER INHERIT NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE somente_leitura WITH LOGIN NOSUPERUSER INHERIT NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;

-- CONNECT no banco em que o script esta sendo executado (inclui o banco de teste).
DO $$
BEGIN
    EXECUTE format(
        'GRANT CONNECT ON DATABASE %I TO admin_industrial, operador, gestor_engenheiro, somente_leitura',
        current_database()
    );
END;
$$;

-- ---------------------------------------------------------------------
-- ADMINISTRADOR DA APLICACAO (nao e SUPERUSER do servidor)
-- ---------------------------------------------------------------------
GRANT USAGE, CREATE ON SCHEMA industrial TO admin_industrial;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA industrial TO admin_industrial;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA industrial TO admin_industrial;
GRANT EXECUTE ON FUNCTION industrial.fn_media_leituras(INTEGER, TIMESTAMP, TIMESTAMP) TO admin_industrial;
GRANT EXECUTE ON FUNCTION industrial.fn_verificar_limites(INTEGER) TO admin_industrial;
GRANT EXECUTE ON PROCEDURE industrial.sp_registrar_manutencao(INTEGER, INTEGER, TIMESTAMP, VARCHAR, INTEGER[]) TO admin_industrial;

-- ---------------------------------------------------------------------
-- OPERADOR: consulta cadastros e insere leituras/alertas.
-- Nao pode alterar nem excluir historico.
-- ---------------------------------------------------------------------
GRANT USAGE ON SCHEMA industrial TO operador;
GRANT SELECT ON industrial.sensor,
                industrial.equipamento,
                industrial.tipo_sensor,
                industrial.unidade_medida
TO operador;
GRANT SELECT, INSERT ON industrial.leitura TO operador;
GRANT SELECT, INSERT ON industrial.alerta TO operador;
GRANT USAGE, SELECT ON SEQUENCE
    industrial.leitura_id_leitura_seq,
    industrial.alerta_id_alerta_seq
TO operador;
GRANT EXECUTE ON FUNCTION industrial.fn_verificar_limites(INTEGER) TO operador;
REVOKE UPDATE, DELETE, TRUNCATE ON industrial.leitura FROM operador;
REVOKE UPDATE, DELETE, TRUNCATE ON industrial.alerta FROM operador;

-- ---------------------------------------------------------------------
-- GESTOR/ENGENHEIRO: somente consulta as duas views analiticas.
-- ---------------------------------------------------------------------
GRANT USAGE ON SCHEMA industrial TO gestor_engenheiro;
GRANT SELECT ON industrial.vw_resumo_leituras,
                industrial.vw_alertas_equipamentos
TO gestor_engenheiro;

-- ---------------------------------------------------------------------
-- SOMENTE LEITURA: SELECT em todas as tabelas e views do schema.
-- Nenhuma operacao de escrita e permitida.
-- ---------------------------------------------------------------------
GRANT USAGE ON SCHEMA industrial TO somente_leitura;
GRANT SELECT ON ALL TABLES IN SCHEMA industrial TO somente_leitura;
REVOKE INSERT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER
ON ALL TABLES IN SCHEMA industrial FROM somente_leitura;

-- Remove EXECUTE implicito de PUBLIC e libera somente o necessario.
REVOKE EXECUTE ON FUNCTION industrial.fn_media_leituras(INTEGER, TIMESTAMP, TIMESTAMP) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION industrial.fn_verificar_limites(INTEGER) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION industrial.trg_gerar_alerta() FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE industrial.sp_registrar_manutencao(INTEGER, INTEGER, TIMESTAMP, VARCHAR, INTEGER[]) FROM PUBLIC;

-- Verificacao dos quatro perfis.
SELECT rolname AS usuario, rolcanlogin AS permite_login,
       rolsuper AS superusuario
FROM pg_roles
WHERE rolname IN ('admin_industrial','operador','gestor_engenheiro','somente_leitura')
ORDER BY rolname;

-- Depois de executar este arquivo no psql, defina as senhas interativamente:
-- \password admin_industrial
-- \password operador
-- \password gestor_engenheiro
-- \password somente_leitura
-- O password_encryption foi definido como SCRAM-SHA-256 no inicio do script.
