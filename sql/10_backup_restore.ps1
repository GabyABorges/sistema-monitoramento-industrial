# =====================================================================
# 10 - BACKUP E RESTORE (PowerShell / Windows)
# Ajuste $PgBin para a pasta bin da versao do PostgreSQL instalada.
# O backup custom do banco e o arquivo de roles da aplicacao sao separados.
# =====================================================================

$ErrorActionPreference = 'Stop'
$PgBin = 'C:\Program Files\PostgreSQL\13\bin'
$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$BackupDir = Join-Path $ProjectDir 'backup'
$BackupFile = Join-Path $BackupDir 'monitoramento_industrial.backup'
$GlobalsFile = Join-Path $BackupDir 'roles_globais_sem_senhas.sql'
$TestDb = 'monitoramento_industrial_teste'

New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null

# 1) Backup logico do banco (formato custom, adequado ao pg_restore).
& (Join-Path $PgBin 'pg_dump.exe') -U postgres -d monitoramento_industrial -F c -f $BackupFile
if ($LASTEXITCODE -ne 0 -or !(Test-Path $BackupFile)) { throw 'Falha ao gerar o backup do banco.' }

# 2) Backup global sem hashes de senha. Mantenha este arquivo protegido;
# ele pode conter outras roles/tablespaces do cluster, nao apenas deste projeto.
& (Join-Path $PgBin 'pg_dumpall.exe') -U postgres --globals-only --no-role-passwords -f $GlobalsFile
if ($LASTEXITCODE -ne 0 -or !(Test-Path $GlobalsFile)) { throw 'Falha ao exportar os objetos globais.' }

# 3) Preparar as quatro roles do projeto sem senha antes do pg_restore.
# O arquivo usuarios_roles.sql e seletivo e nao tenta recriar a role postgres.
& (Join-Path $PgBin 'psql.exe') -X -U postgres -d postgres -v ON_ERROR_STOP=1 -f (Join-Path $ProjectDir 'usuarios_roles.sql')
if ($LASTEXITCODE -ne 0) { throw 'Falha ao preparar as roles do projeto.' }

# 4) Recriar o banco de teste para garantir uma restauracao limpa.
& (Join-Path $PgBin 'psql.exe') -X -U postgres -d postgres -v ON_ERROR_STOP=1 -c "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$TestDb' AND pid <> pg_backend_pid();"
& (Join-Path $PgBin 'dropdb.exe') -U postgres --if-exists $TestDb
& (Join-Path $PgBin 'createdb.exe') -U postgres $TestDb
if ($LASTEXITCODE -ne 0) { throw 'Falha ao criar o banco de teste.' }

# 5) Restaurar e interromper em qualquer erro.
& (Join-Path $PgBin 'pg_restore.exe') -U postgres -d $TestDb --no-owner --exit-on-error $BackupFile
if ($LASTEXITCODE -ne 0) { throw 'Falha durante pg_restore.' }

# 6) Reaplicar logins, SCRAM e privilegios no banco restaurado; alinhar severidades.
& (Join-Path $PgBin 'psql.exe') -X -U postgres -d $TestDb -v ON_ERROR_STOP=1 -f (Join-Path $ProjectDir '08_roles_permissoes.sql')
if ($LASTEXITCODE -ne 0) { throw 'Falha ao reaplicar os privilegios no banco restaurado.' }
& (Join-Path $PgBin 'psql.exe') -X -U postgres -d $TestDb -v ON_ERROR_STOP=1 -f (Join-Path $ProjectDir '12_ajustes_severidade.sql')
if ($LASTEXITCODE -ne 0) { throw 'Falha ao alinhar a classificacao dos alertas.' }

# 7) Conferir os totais principais depois da restauracao.
& (Join-Path $PgBin 'psql.exe') -X -U postgres -d $TestDb -v ON_ERROR_STOP=1 -c @'
SELECT 'equipamento' AS tabela, COUNT(*) AS registros FROM industrial.equipamento
UNION ALL SELECT 'sensor', COUNT(*) FROM industrial.sensor
UNION ALL SELECT 'leitura', COUNT(*) FROM industrial.leitura
UNION ALL SELECT 'manutencao', COUNT(*) FROM industrial.manutencao
UNION ALL SELECT 'alerta', COUNT(*) FROM industrial.alerta
ORDER BY tabela;
'@
if ($LASTEXITCODE -ne 0) { throw 'Falha na verificacao dos totais.' }

Write-Host "Backup criado: $BackupFile"
Write-Host "Banco restaurado e validado: $TestDb"
