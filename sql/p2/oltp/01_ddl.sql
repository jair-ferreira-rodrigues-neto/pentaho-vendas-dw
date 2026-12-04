DROP TABLE IF EXISTS atendimento, chamado, solicitante, tecnico, categoria, prioridade, equipe, setor CASCADE;

CREATE TABLE setor (
    id_setor    SERIAL PRIMARY KEY,
    nome        VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE equipe (
    id_equipe   SERIAL PRIMARY KEY,
    nome        VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE tecnico (
    id_tecnico  SERIAL PRIMARY KEY,
    nome        VARCHAR(100) NOT NULL,
    nivel       VARCHAR(10) NOT NULL CHECK (nivel IN ('Júnior', 'Pleno', 'Sênior')),
    id_equipe   INTEGER NOT NULL REFERENCES equipe (id_equipe)
);

CREATE TABLE categoria (
    id_categoria SERIAL PRIMARY KEY,
    nome         VARCHAR(60) NOT NULL UNIQUE,
    id_equipe    INTEGER NOT NULL REFERENCES equipe (id_equipe)
);

CREATE TABLE prioridade (
    id_prioridade SERIAL PRIMARY KEY,
    nome          VARCHAR(20) NOT NULL UNIQUE,
    sla_horas     INTEGER NOT NULL CHECK (sla_horas > 0)
);

CREATE TABLE solicitante (
    id_solicitante SERIAL PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    email          VARCHAR(120) NOT NULL UNIQUE,
    id_setor       INTEGER NOT NULL REFERENCES setor (id_setor)
);

CREATE TABLE chamado (
    id_chamado          SERIAL PRIMARY KEY,
    id_solicitante      INTEGER NOT NULL REFERENCES solicitante (id_solicitante),
    id_categoria        INTEGER NOT NULL REFERENCES categoria (id_categoria),
    id_prioridade       INTEGER NOT NULL REFERENCES prioridade (id_prioridade),
    id_tecnico          INTEGER REFERENCES tecnico (id_tecnico),
    titulo              VARCHAR(150) NOT NULL,
    status              VARCHAR(15) NOT NULL CHECK (status IN ('Aberto', 'Em atendimento', 'Resolvido', 'Fechado', 'Cancelado')),
    dt_abertura         TIMESTAMP NOT NULL,
    dt_primeira_resposta TIMESTAMP,
    dt_resolucao        TIMESTAMP,
    dt_fechamento       TIMESTAMP,
    nota_satisfacao     SMALLINT CHECK (nota_satisfacao BETWEEN 1 AND 5)
);

CREATE TABLE atendimento (
    id_atendimento SERIAL PRIMARY KEY,
    id_chamado     INTEGER NOT NULL REFERENCES chamado (id_chamado),
    id_tecnico     INTEGER REFERENCES tecnico (id_tecnico),
    dt_evento      TIMESTAMP NOT NULL,
    status_novo    VARCHAR(15) NOT NULL,
    observacao     VARCHAR(200)
);

CREATE INDEX ix_chamado_abertura ON chamado (dt_abertura);
CREATE INDEX ix_chamado_categoria ON chamado (id_categoria);
CREATE INDEX ix_atendimento_chamado ON atendimento (id_chamado);
