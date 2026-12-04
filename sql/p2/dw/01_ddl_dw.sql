DROP TABLE IF EXISTS fato_chamado, dim_tempo, dim_hora, dim_categoria, dim_prioridade, dim_tecnico, dim_solicitante CASCADE;

CREATE TABLE dim_tempo (
    data_sk        INTEGER PRIMARY KEY,
    data           DATE NOT NULL UNIQUE,
    ano            SMALLINT NOT NULL,
    trimestre      SMALLINT NOT NULL,
    mes            SMALLINT NOT NULL,
    nome_mes       VARCHAR(12) NOT NULL,
    dia            SMALLINT NOT NULL,
    dia_semana_num SMALLINT NOT NULL,
    dia_semana     VARCHAR(15) NOT NULL,
    fim_de_semana  BOOLEAN NOT NULL
);

CREATE TABLE dim_hora (
    hora_sk  SMALLINT PRIMARY KEY,
    hora     SMALLINT NOT NULL,
    periodo  VARCHAR(10) NOT NULL
);

CREATE TABLE dim_categoria (
    categoria_sk SERIAL PRIMARY KEY,
    id_categoria INTEGER NOT NULL UNIQUE,
    categoria    VARCHAR(60) NOT NULL,
    equipe       VARCHAR(60) NOT NULL
);

CREATE TABLE dim_prioridade (
    prioridade_sk SERIAL PRIMARY KEY,
    id_prioridade INTEGER NOT NULL UNIQUE,
    prioridade    VARCHAR(20) NOT NULL,
    sla_horas     INTEGER NOT NULL
);

CREATE TABLE dim_tecnico (
    tecnico_sk SERIAL PRIMARY KEY,
    id_tecnico INTEGER NOT NULL UNIQUE,
    tecnico    VARCHAR(100) NOT NULL,
    nivel      VARCHAR(10) NOT NULL,
    equipe     VARCHAR(60) NOT NULL
);

CREATE TABLE dim_solicitante (
    solicitante_sk SERIAL PRIMARY KEY,
    id_solicitante INTEGER NOT NULL UNIQUE,
    setor          VARCHAR(60) NOT NULL
);

CREATE TABLE fato_chamado (
    chamado_sk               SERIAL PRIMARY KEY,
    id_chamado               INTEGER NOT NULL UNIQUE,
    data_abertura_sk         INTEGER NOT NULL REFERENCES dim_tempo (data_sk),
    hora_abertura_sk         SMALLINT NOT NULL REFERENCES dim_hora (hora_sk),
    categoria_sk             INTEGER NOT NULL REFERENCES dim_categoria (categoria_sk),
    prioridade_sk            INTEGER NOT NULL REFERENCES dim_prioridade (prioridade_sk),
    tecnico_sk               INTEGER NOT NULL REFERENCES dim_tecnico (tecnico_sk),
    solicitante_sk           INTEGER NOT NULL REFERENCES dim_solicitante (solicitante_sk),
    qtd_chamados             SMALLINT NOT NULL DEFAULT 1,
    tempo_primeira_resposta_h NUMERIC(10,2) NOT NULL,
    tempo_resolucao_h        NUMERIC(10,2) NOT NULL,
    violou_sla               SMALLINT NOT NULL CHECK (violou_sla IN (0, 1)),
    nota_satisfacao          SMALLINT CHECK (nota_satisfacao BETWEEN 1 AND 5)
);

CREATE INDEX ix_fato_data ON fato_chamado (data_abertura_sk);
CREATE INDEX ix_fato_categoria ON fato_chamado (categoria_sk);
CREATE INDEX ix_fato_tecnico ON fato_chamado (tecnico_sk);

INSERT INTO dim_tempo
SELECT TO_CHAR(d, 'YYYYMMDD')::INTEGER,
       d::DATE,
       EXTRACT(YEAR FROM d),
       EXTRACT(QUARTER FROM d),
       EXTRACT(MONTH FROM d),
       (ARRAY['Janeiro','Fevereiro','Março','Abril','Maio','Junho','Julho','Agosto','Setembro','Outubro','Novembro','Dezembro'])[EXTRACT(MONTH FROM d)::INT],
       EXTRACT(DAY FROM d),
       EXTRACT(ISODOW FROM d),
       (ARRAY['Segunda','Terça','Quarta','Quinta','Sexta','Sábado','Domingo'])[EXTRACT(ISODOW FROM d)::INT],
       EXTRACT(ISODOW FROM d) >= 6
FROM GENERATE_SERIES('2024-01-01'::DATE, '2025-12-31'::DATE, INTERVAL '1 day') AS d;

INSERT INTO dim_hora
SELECT h,
       h,
       CASE WHEN h < 12 THEN 'Manhã' WHEN h < 18 THEN 'Tarde' ELSE 'Noite' END
FROM GENERATE_SERIES(0, 23) AS h;
