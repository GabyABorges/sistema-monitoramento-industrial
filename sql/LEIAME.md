# Sistema de Monitoramento e Gestao de Dados Industriais

## Conteudo do projeto

O sistema possui 12 tabelas/entidades, 11 consultas SQL, 2 views, 2 funcoes de negocio,
1 procedure, 1 trigger e 4 perfis de acesso. A tabela MANUTENCAO_TECNICO resolve
o relacionamento N:N entre MANUTENCAO e TECNICO.

## Ordem de execucao - instalacao nova

Execute como superusuario `postgres`:

1. `00_criar_banco.sql` conectado ao banco `postgres`.
2. Conecte-se ao banco `monitoramento_industrial`.
3. `01_criacao_tabelas.sql`.
4. `02_dados_exemplo.sql` (carrega os dados iniciais: 49 leituras, 10 alertas e 5 manutencoes).
5. `03_consultas.sql` (11 consultas de demonstracao).
6. `04_views.sql` (2 views analiticas).
7. `05_funcoes.sql` (2 funcoes).
8. `06_procedures.sql` (procedure; o teste usa ROLLBACK e nao deixa linha extra).
9. `07_triggers.sql` (trigger; o teste usa ROLLBACK e nao deixa leitura/alerta extra).
10. `08_roles_permissoes.sql` (4 logins, senha SCRAM e privilegios).
11. `12_ajustes_severidade.sql` (reclassifica os alertas existentes segundo a mesma regra da funcao automatica).

O script `09_testes_autorizacao.sql` deve ser executado como `postgres`, bloco a bloco.
Os comandos anotados como ERRO ESPERADO devem ser executados para comprovar as restricoes.

## Regra de severidade

A funcao `fn_verificar_limites` calcula o desvio em relacao a largura da faixa operacional
(limite superior menos limite inferior): ate 5% = baixa; acima de 5% ate 12% = media;
acima de 12% ate 25% = alta; acima de 25% = critica. O script 12 atualiza a funcao armazenada e reclassifica os alertas
ja existentes para que os dados de exemplo e a regra automatica usem a mesma classificacao.
Leituras marcadas como `ruim` nao geram alertas e sao excluidas das estatisticas.

## Backup e restauracao

- O arquivo `monitoramento_industrial.backup` e o snapshot custom-format fornecido com o projeto.
  Ele representa a base de exemplo anterior aos testes isolados do trigger e da procedure.
- Antes de restaurar, execute `usuarios_roles.sql` como `postgres` para criar somente os quatro
  nomes de roles da aplicacao, sem exportar hashes ou alterar a conta `postgres`.
- Restaure com `pg_restore --no-owner --exit-on-error` para um banco de teste vazio.
- Depois execute `08_roles_permissoes.sql` e `12_ajustes_severidade.sql` no banco restaurado.
- Defina as senhas localmente com `\password` em uma sessao interativa do `psql`; nao as grave neste repositorio.
- `10_backup_restore.ps1` automatiza o processo e salva tambem um dump global do cluster
  sem hashes de senha. O arquivo global pode conter roles/tablespaces alheias ao projeto e
  deve ser mantido protegido; nao o restaure indiscriminadamente em outro cluster.

O backup enviado foi criado em PostgreSQL 13.23 e a evidencia de restauracao do relatorio
(pagina 43) registra 12 tabelas e os totais de 6 equipamentos, 9 sensores, 49 leituras,
5 manutencoes e 10 alertas. Para o trabalho, use a mesma versao ou
uma versao posterior compativel com o formato do arquivo.


## Arquivos

| Arquivo | Finalidade |
|---|---|
| `00_criar_banco.sql` | Cria o banco |
| `01_criacao_tabelas.sql` | Schema, tabelas, constraints e indices |
| `02_dados_exemplo.sql` | Dados iniciais e ajuste das sequences |
| `03_consultas.sql` | 11 consultas |
| `04_views.sql` | 2 views |
| `05_funcoes.sql` | Calculo de media e verificacao de limites |
| `06_procedures.sql` | Registro de manutencao com excecoes |
| `07_triggers.sql` | Geracao automatica de alertas |
| `08_roles_permissoes.sql` | Logins, autenticacao SCRAM e privilegios |
| `08a_roles_bootstrap.sql` | Cria roles sem senha para preparar um restore |
| `09_testes_autorizacao.sql` | Testes de autenticacao/autorizacao |
| `10_backup_restore.ps1` | Backup e teste automatizado de restore no Windows |
| `12_ajustes_severidade.sql` | Alinha os alertas existentes com a regra automatica |
| `usuarios_roles.sql` | Bootstrap seguro das quatro roles da aplicacao |
| `pg_hba_trecho.conf` | Exemplo de autenticacao SCRAM-SHA-256 |
