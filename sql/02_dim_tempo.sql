INSERT INTO dw.dim_tempo (data_sk, data, ano, trimestre, mes, nome_mes, dia, dia_semana)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INTEGER,
    d::DATE,
    EXTRACT(YEAR FROM d)::SMALLINT,
    EXTRACT(QUARTER FROM d)::SMALLINT,
    EXTRACT(MONTH FROM d)::SMALLINT,
    (ARRAY['Janeiro','Fevereiro','Março','Abril','Maio','Junho','Julho','Agosto','Setembro','Outubro','Novembro','Dezembro'])[EXTRACT(MONTH FROM d)::INT],
    EXTRACT(DAY FROM d)::SMALLINT,
    (ARRAY['Domingo','Segunda','Terça','Quarta','Quinta','Sexta','Sábado'])[EXTRACT(DOW FROM d)::INT + 1]
FROM generate_series('2020-01-01'::DATE, '2022-12-31'::DATE, INTERVAL '1 day') AS g(d);
