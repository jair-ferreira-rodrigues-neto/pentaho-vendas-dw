CREATE SCHEMA IF NOT EXISTS dw;

CREATE TABLE dw.dim_tempo (
    data_sk      INTEGER PRIMARY KEY,
    data         DATE NOT NULL UNIQUE,
    ano          SMALLINT NOT NULL,
    trimestre    SMALLINT NOT NULL,
    mes          SMALLINT NOT NULL,
    nome_mes     VARCHAR(12) NOT NULL,
    dia          SMALLINT NOT NULL,
    dia_semana   VARCHAR(15) NOT NULL
);

CREATE TABLE dw.dim_produto (
    produto_sk       SERIAL PRIMARY KEY,
    sku              VARCHAR(20) NOT NULL UNIQUE,
    produto          VARCHAR(120) NOT NULL,
    marca            VARCHAR(60),
    tipo_produto     VARCHAR(40),
    preco_unitario   NUMERIC(10,2),
    custo_unitario   NUMERIC(10,2)
);

CREATE TABLE dw.dim_loja (
    loja_sk             SERIAL PRIMARY KEY,
    id_loja             INTEGER NOT NULL UNIQUE,
    nome_loja           VARCHAR(80) NOT NULL,
    tipo_loja           VARCHAR(20),
    qtd_colaboradores   INTEGER,
    pais                VARCHAR(60),
    continente          VARCHAR(40)
);

CREATE TABLE dw.dim_cliente (
    cliente_sk       SERIAL PRIMARY KEY,
    id_cliente       INTEGER NOT NULL UNIQUE,
    genero           CHAR(1),
    estado_civil     CHAR(1),
    num_filhos       SMALLINT,
    nivel_escolar    VARCHAR(40),
    ano_nascimento   SMALLINT
);

CREATE TABLE dw.fato_vendas (
    venda_sk       BIGSERIAL PRIMARY KEY,
    data_sk        INTEGER NOT NULL REFERENCES dw.dim_tempo (data_sk),
    produto_sk     INTEGER NOT NULL REFERENCES dw.dim_produto (produto_sk),
    loja_sk        INTEGER NOT NULL REFERENCES dw.dim_loja (loja_sk),
    cliente_sk     INTEGER NOT NULL REFERENCES dw.dim_cliente (cliente_sk),
    ordem_compra   VARCHAR(20) NOT NULL,
    quantidade     INTEGER NOT NULL,
    receita        NUMERIC(14,2) NOT NULL,
    custo_total    NUMERIC(14,2) NOT NULL,
    margem         NUMERIC(14,2) NOT NULL
);

CREATE INDEX ix_fato_data    ON dw.fato_vendas (data_sk);
CREATE INDEX ix_fato_produto ON dw.fato_vendas (produto_sk);
CREATE INDEX ix_fato_loja    ON dw.fato_vendas (loja_sk);
CREATE INDEX ix_fato_cliente ON dw.fato_vendas (cliente_sk);
