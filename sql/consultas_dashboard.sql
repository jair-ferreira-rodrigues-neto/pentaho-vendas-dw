SELECT t.ano || '-' || LPAD(t.mes::TEXT, 2, '0') AS mes, SUM(f.receita) AS receita
FROM dw.fato_vendas f JOIN dw.dim_tempo t ON t.data_sk = f.data_sk
GROUP BY t.ano, t.mes ORDER BY t.ano, t.mes;

SELECT p.tipo_produto, SUM(f.receita) AS receita, SUM(f.margem) AS margem, ROUND(100 * SUM(f.margem) / SUM(f.receita), 1) AS margem_pct
FROM dw.fato_vendas f JOIN dw.dim_produto p ON p.produto_sk = f.produto_sk
GROUP BY p.tipo_produto ORDER BY receita DESC;

SELECT l.continente, SUM(f.receita) AS receita
FROM dw.fato_vendas f JOIN dw.dim_loja l ON l.loja_sk = f.loja_sk
GROUP BY l.continente ORDER BY receita DESC;

SELECT l.nome_loja, l.tipo_loja, SUM(f.receita) AS receita
FROM dw.fato_vendas f JOIN dw.dim_loja l ON l.loja_sk = f.loja_sk
GROUP BY l.nome_loja, l.tipo_loja ORDER BY receita DESC LIMIT 5;
