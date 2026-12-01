-- =====================================================================
-- 01 - MODELO FISICO: schema, tabelas, restricoes e indices
-- =====================================================================
CREATE SCHEMA industrial;
SET search_path TO industrial, public;

-- Unidade industrial
CREATE TABLE industrial.planta (
    id_planta    SERIAL,
    nome         VARCHAR(100) NOT NULL,
    localizacao  VARCHAR(150),
    responsavel  VARCHAR(100),
    CONSTRAINT pk_planta PRIMARY KEY (id_planta)
);

-- Tipos de sensores utilizados na industria
CREATE TABLE industrial.tipo_sensor (
    id_tipo_sensor  SERIAL,
    nome            VARCHAR(50)  NOT NULL,
    descricao       VARCHAR(200),
    CONSTRAINT pk_tipo_sensor PRIMARY KEY (id_tipo_sensor),
    CONSTRAINT uq_tipo_sensor_nome UNIQUE (nome)
);

-- Unidades de medida
CREATE TABLE industrial.unidade_medida (
    id_unidade  SERIAL,
    sigla       VARCHAR(10)  NOT NULL,
    descricao   VARCHAR(100),
    CONSTRAINT pk_unidade_medida PRIMARY KEY (id_unidade),
    CONSTRAINT uq_unidade_sigla UNIQUE (sigla)
);

-- Tecnicos responsaveis pelas manutencoes
CREATE TABLE industrial.tecnico (
    id_tecnico     SERIAL,
    nome           VARCHAR(100) NOT NULL,
    especialidade  VARCHAR(100),
    contato        VARCHAR(30),
    CONSTRAINT pk_tecnico PRIMARY KEY (id_tecnico)
);

-- Categorias de manutencao
CREATE TABLE industrial.tipo_manutencao (
    id_tipo_manutencao  SERIAL,
    nome                VARCHAR(50)  NOT NULL,
    descricao           VARCHAR(200),
    CONSTRAINT pk_tipo_manutencao PRIMARY KEY (id_tipo_manutencao),
    CONSTRAINT uq_tipo_manutencao_nome UNIQUE (nome)
);

-- ---------------------------------------------------------------------
-- ESTRUTURA FISICA: planta 1:N linha_producao 1:N equipamento
-- ---------------------------------------------------------------------

CREATE TABLE industrial.linha_producao (
    id_linha   SERIAL,
    nome       VARCHAR(100) NOT NULL,
    descricao  VARCHAR(200),
    id_planta  INTEGER      NOT NULL,
    CONSTRAINT pk_linha_producao PRIMARY KEY (id_linha),
    CONSTRAINT fk_linha_planta FOREIGN KEY (id_planta)
        REFERENCES industrial.planta (id_planta)
);

CREATE TABLE industrial.equipamento (
    id_equipamento   SERIAL,
    tag              VARCHAR(30)  NOT NULL,
    nome             VARCHAR(100) NOT NULL,
    fabricante       VARCHAR(100),
    modelo           VARCHAR(100),
    data_instalacao  DATE,
    status           VARCHAR(20)  NOT NULL,
    id_linha         INTEGER      NOT NULL,
    CONSTRAINT pk_equipamento PRIMARY KEY (id_equipamento),
    CONSTRAINT uq_equipamento_tag UNIQUE (tag),
    CONSTRAINT ck_equipamento_status
        CHECK (status IN ('ativo', 'inativo', 'manutencao')),
    CONSTRAINT fk_equipamento_linha FOREIGN KEY (id_linha)
        REFERENCES industrial.linha_producao (id_linha)
);

-- ---------------------------------------------------------------------
-- INSTRUMENTACAO: sensor, leitura e alerta
-- ---------------------------------------------------------------------

CREATE TABLE industrial.sensor (
    id_sensor        SERIAL,
    tag              VARCHAR(30)   NOT NULL,
    descricao        VARCHAR(200),
    limite_inferior  NUMERIC(10,2),
    limite_superior  NUMERIC(10,2),
    id_equipamento   INTEGER       NOT NULL,
    id_tipo_sensor   INTEGER       NOT NULL,
    id_unidade       INTEGER       NOT NULL,
    CONSTRAINT pk_sensor PRIMARY KEY (id_sensor),
    CONSTRAINT uq_sensor_tag UNIQUE (tag),
    CONSTRAINT ck_sensor_limites
        CHECK (limite_inferior IS NULL
               OR limite_superior IS NULL
               OR limite_inferior <= limite_superior),
    CONSTRAINT fk_sensor_equipamento FOREIGN KEY (id_equipamento)
        REFERENCES industrial.equipamento (id_equipamento),
    CONSTRAINT fk_sensor_tipo_sensor FOREIGN KEY (id_tipo_sensor)
        REFERENCES industrial.tipo_sensor (id_tipo_sensor),
    CONSTRAINT fk_sensor_unidade FOREIGN KEY (id_unidade)
        REFERENCES industrial.unidade_medida (id_unidade)
);

-- O equipamento e obtido via sensor; nao e armazenado aqui (3FN)
CREATE TABLE industrial.leitura (
    id_leitura  SERIAL,
    data_hora   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor       NUMERIC(12,3) NOT NULL,
    qualidade   VARCHAR(30),
    id_sensor   INTEGER       NOT NULL,
    CONSTRAINT pk_leitura PRIMARY KEY (id_leitura),
    CONSTRAINT fk_leitura_sensor FOREIGN KEY (id_sensor)
        REFERENCES industrial.sensor (id_sensor)
);

CREATE TABLE industrial.alerta (
    id_alerta   SERIAL,
    data_hora   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    severidade  VARCHAR(20)  NOT NULL,
    descricao   VARCHAR(250) NOT NULL,
    status      VARCHAR(20)  NOT NULL DEFAULT 'aberto',
    id_leitura  INTEGER      NOT NULL,
    CONSTRAINT pk_alerta PRIMARY KEY (id_alerta),
    CONSTRAINT ck_alerta_severidade
        CHECK (severidade IN ('baixa', 'media', 'alta', 'critica')),
    CONSTRAINT ck_alerta_status
        CHECK (status IN ('aberto', 'em_atendimento', 'resolvido')),
    CONSTRAINT fk_alerta_leitura FOREIGN KEY (id_leitura)
        REFERENCES industrial.leitura (id_leitura)
);

-- ---------------------------------------------------------------------
-- MANUTENCAO
-- ---------------------------------------------------------------------

CREATE TABLE industrial.manutencao (
    id_manutencao       SERIAL,
    data_inicio         TIMESTAMP    NOT NULL,
    data_fim            TIMESTAMP,
    descricao           VARCHAR(250),
    status              VARCHAR(20)  NOT NULL,
    id_equipamento      INTEGER      NOT NULL,
    id_tipo_manutencao  INTEGER      NOT NULL,
    CONSTRAINT pk_manutencao PRIMARY KEY (id_manutencao),
    CONSTRAINT ck_manutencao_status
        CHECK (status IN ('aberta', 'em_andamento', 'concluida')),
    CONSTRAINT ck_manutencao_datas
        CHECK (data_fim IS NULL OR data_fim >= data_inicio),
    CONSTRAINT fk_manutencao_equipamento FOREIGN KEY (id_equipamento)
        REFERENCES industrial.equipamento (id_equipamento),
    CONSTRAINT fk_manutencao_tipo FOREIGN KEY (id_tipo_manutencao)
        REFERENCES industrial.tipo_manutencao (id_tipo_manutencao)
);

-- Participacao dos tecnicos nas manutencoes (resolve o N:N)
CREATE TABLE industrial.manutencao_tecnico (
    id_manutencao    INTEGER     NOT NULL,
    id_tecnico       INTEGER     NOT NULL,
    funcao_exercida  VARCHAR(50),
    CONSTRAINT pk_manutencao_tecnico PRIMARY KEY (id_manutencao, id_tecnico),
    CONSTRAINT fk_mt_manutencao FOREIGN KEY (id_manutencao)
        REFERENCES industrial.manutencao (id_manutencao),
    CONSTRAINT fk_mt_tecnico FOREIGN KEY (id_tecnico)
        REFERENCES industrial.tecnico (id_tecnico)
);

-- ---------------------------------------------------------------------
-- INDICES
-- O PostgreSQL cria indice automaticamente para PK e UNIQUE, mas nao
-- para chaves estrangeiras. Os indices abaixo aceleram juncoes e as
-- consultas por periodo.
-- ---------------------------------------------------------------------
CREATE INDEX idx_linha_planta         ON industrial.linha_producao (id_planta);
CREATE INDEX idx_equipamento_linha    ON industrial.equipamento (id_linha);
CREATE INDEX idx_sensor_equipamento   ON industrial.sensor (id_equipamento);
CREATE INDEX idx_sensor_tipo          ON industrial.sensor (id_tipo_sensor);
CREATE INDEX idx_sensor_unidade       ON industrial.sensor (id_unidade);
CREATE INDEX idx_leitura_sensor_data  ON industrial.leitura (id_sensor, data_hora);
CREATE INDEX idx_leitura_data         ON industrial.leitura (data_hora);
CREATE INDEX idx_alerta_leitura       ON industrial.alerta (id_leitura);
CREATE INDEX idx_alerta_status        ON industrial.alerta (status);
CREATE INDEX idx_manutencao_equip     ON industrial.manutencao (id_equipamento);
CREATE INDEX idx_manutencao_tipo      ON industrial.manutencao (id_tipo_manutencao);
CREATE INDEX idx_mt_tecnico           ON industrial.manutencao_tecnico (id_tecnico);

-- ---------------------------------------------------------------------
-- VERIFICACAO: lista as tabelas criadas (deve retornar 12)
-- ---------------------------------------------------------------------
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'industrial' AND table_type = 'BASE TABLE'
ORDER BY table_name;
