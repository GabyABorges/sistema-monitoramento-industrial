# Sistema de Monitoramento e Gestao de Dados Industriais

Projeto final da disciplina Banco de Dados - Universidade Federal de Uberlandia (2026).

**Integrantes:** Carolina Helena Martins Batista e Gabrielly Alves Borges.

## Objetivo

Desenvolver um banco de dados relacional em PostgreSQL para organizar o monitoramento de uma planta industrial, incluindo plantas, linhas de producao, equipamentos, sensores, leituras, alertas e manutencoes.

## Escopo implementado

- 12 tabelas/entidades;
- relacionamentos 1:N e N:N (resolvido por `manutencao_tecnico`);
- normalizacao justificada ate a 3FN;
- 11 consultas SQL e 2 views;
- 2 funcoes, 1 procedure e 1 trigger;
- 4 perfis de acesso com privilegios diferenciados;
- backup logico em formato custom do PostgreSQL e roteiro de restauracao.

## Estrutura do repositorio

```text
.
|-- docs/
|   |-- Relatorio_Tecnico_BD.pdf
|   |-- Roteiro_Apresentacao_BD_Carolina_Gabrielly.pdf
|   `-- Roteiro_Apresentacao_BD_Carolina_Gabrielly.docx
|-- sql/
|   |-- 00_criar_banco.sql
|   |-- 01_criacao_tabelas.sql
|   |-- 02_dados_exemplo.sql
|   |-- 03_consultas.sql
|   |-- 04_views.sql
|   |-- 05_funcoes.sql
|   |-- 06_procedures.sql
|   |-- 07_triggers.sql
|   |-- 08_roles_permissoes.sql
|   |-- 08a_roles_bootstrap.sql
|   |-- 09_testes_autorizacao.sql
|   |-- 10_backup_restore.ps1
|   |-- 12_ajustes_severidade.sql
|   |-- monitoramento_industrial.backup
|   |-- pg_hba_trecho.conf
|   |-- usuarios_roles.sql
|   `-- LEIAME.md
`-- .gitignore
```

## Como criar o banco do zero

Use PostgreSQL e execute os arquivos na ordem indicada em [`sql/LEIAME.md`](sql/LEIAME.md). Em resumo:

1. Execute `sql/00_criar_banco.sql` conectado ao banco `postgres`.
2. Conecte-se ao banco `monitoramento_industrial`.
3. Execute os scripts de `01` a `08` na ordem indicada no LEIAME.
4. Execute `sql/12_ajustes_severidade.sql`.
5. Execute `sql/09_testes_autorizacao.sql` bloco a bloco para demonstrar as permissoes.

## Como restaurar o backup fornecido

O arquivo `sql/monitoramento_industrial.backup` e um dump custom-format do PostgreSQL. Para restaurar em um banco de teste vazio:

1. Crie as quatro roles da aplicacao como superusuario, executando `sql/usuarios_roles.sql`.
2. Crie o banco de teste vazio.
3. Execute `pg_restore -U postgres -d NOME_DO_BANCO --no-owner --exit-on-error sql/monitoramento_industrial.backup`.
4. Conecte-se ao banco restaurado e execute `sql/08_roles_permissoes.sql` e `sql/12_ajustes_severidade.sql`.
5. Defina senhas locais conforme a secao de seguranca abaixo.

## Seguranca: nao publique credenciais

Os scripts versionados **nao devem conter senhas reais, hashes, tokens ou arquivos `.env`**. O script `08_roles_permissoes.sql` configura os logins e privilegios, mas nao grava senhas. Em uma sessao interativa do `psql`, defina-as individualmente com:

```text
\password admin_industrial
\password operador
\password gestor_engenheiro
\password somente_leitura
```

O script define `password_encryption` como `scram-sha-256`. Use senhas fortes e diferentes em cada ambiente. O arquivo `.gitignore` bloqueia arquivos locais de segredo e dumps globais de roles.

## Versao do backup

O snapshot fornecido foi produzido no PostgreSQL 13.23. Para uso real, utilize uma versao do PostgreSQL que ainda receba atualizacoes de seguranca. O arquivo de backup foi mantido como parte do entregavel academico; sua restauracao deve ser testada em ambiente isolado.

## Documentacao

O relatorio tecnico esta em `docs/Relatorio_Tecnico_BD.pdf`. O roteiro de apresentacao e estudo esta disponivel em PDF e DOCX na pasta `docs/`.
