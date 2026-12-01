-- =====================================================================
-- 00 - CRIACAO DO BANCO DE DADOS
-- Executar conectado ao banco "postgres" como superusuario.
-- Depois, conectar ao novo banco (\c monitoramento_industrial) e
-- executar os demais scripts na ordem numerica.
-- =====================================================================
CREATE DATABASE monitoramento_industrial
    ENCODING 'UTF8';

-- No psql:
-- \c monitoramento_industrial
