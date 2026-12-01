-- Roles da aplicacao para preparar a restauracao do backup.
-- Nao contem hashes nem senhas. Execute como superusuario antes de pg_restore.
-- Depois da restauracao, execute 08_roles_permissoes.sql para configurar
-- login SCRAM, senhas de demonstracao e privilegios no banco restaurado.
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
