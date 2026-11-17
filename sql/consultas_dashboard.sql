SELECT -1 AS valor, 'Todos' AS rotulo
UNION ALL
SELECT DISTINCT ano::INT, ano::TEXT FROM dw.dim_tempo
ORDER BY valor;

SELECT 'Todos' AS valor, 'Todos' AS rotulo, 0 AS ordem
UNION ALL
SELECT DISTINCT continente, continente, 1 FROM dw.dim_loja WHERE continente IS NOT NULL
ORDER BY 3, 1;

SELECT SUM(f.receita) AS receita,
       SUM(f.margem) AS margem,
       ROUND(100 * SUM(f.margem) / NULLIF(SUM(f.receita), 0), 1) AS margem_pct,
       COUNT(DISTINCT f.ordem_compra) AS pedidos
FROM dw.fato_vendas f
JOIN dw.dim_tempo t ON t.data_sk = f.data_sk
JOIN dw.dim_loja l ON l.loja_sk = f.loja_sk
WHERE (${p_ano} < 0 OR t.ano = ${p_ano})
  AND (CAST(${p_cont} AS TEXT) = 'Todos' OR l.continente = ${p_cont});

SELECT t.ano || '-' || LPAD(t.mes::TEXT, 2, '0') AS mes, SUM(f.receita) AS receita
FROM dw.fato_vendas f
JOIN dw.dim_tempo t ON t.data_sk = f.data_sk
JOIN dw.dim_loja l ON l.loja_sk = f.loja_sk
WHERE (${p_ano} < 0 OR t.ano = ${p_ano})
  AND (CAST(${p_cont} AS TEXT) = 'Todos' OR l.continente = ${p_cont})
GROUP BY t.ano, t.mes
ORDER BY t.ano, t.mes;

SELECT p.tipo_produto, SUM(f.receita) AS receita, SUM(f.margem) AS margem,
       ROUND(100 * SUM(f.margem) / NULLIF(SUM(f.receita), 0), 1) AS margem_pct
FROM dw.fato_vendas f
JOIN dw.dim_produto p ON p.produto_sk = f.produto_sk
JOIN dw.dim_tempo t ON t.data_sk = f.data_sk
JOIN dw.dim_loja l ON l.loja_sk = f.loja_sk
WHERE (${p_ano} < 0 OR t.ano = ${p_ano})
  AND (CAST(${p_cont} AS TEXT) = 'Todos' OR l.continente = ${p_cont})
GROUP BY p.tipo_produto
ORDER BY receita DESC;

SELECT l.continente, SUM(f.receita) AS receita
FROM dw.fato_vendas f
JOIN dw.dim_loja l ON l.loja_sk = f.loja_sk
JOIN dw.dim_tempo t ON t.data_sk = f.data_sk
WHERE (${p_ano} < 0 OR t.ano = ${p_ano})
GROUP BY l.continente
ORDER BY receita DESC;

SELECT l.nome_loja, l.tipo_loja, SUM(f.receita) AS receita
FROM dw.fato_vendas f
JOIN dw.dim_loja l ON l.loja_sk = f.loja_sk
JOIN dw.dim_tempo t ON t.data_sk = f.data_sk
WHERE (${p_ano} < 0 OR t.ano = ${p_ano})
  AND (CAST(${p_cont} AS TEXT) = 'Todos' OR l.continente = ${p_cont})
GROUP BY l.nome_loja, l.tipo_loja
ORDER BY receita DESC
LIMIT 5;
