SELECT 'dim_tempo' AS tabela, COUNT(*) AS linhas FROM dw.dim_tempo
UNION ALL SELECT 'dim_produto', COUNT(*) FROM dw.dim_produto
UNION ALL SELECT 'dim_loja', COUNT(*) FROM dw.dim_loja
UNION ALL SELECT 'dim_cliente', COUNT(*) FROM dw.dim_cliente
UNION ALL SELECT 'fato_vendas', COUNT(*) FROM dw.fato_vendas;

SELECT COUNT(*) AS linhas, SUM(quantidade) AS quantidade, SUM(receita) AS receita, SUM(custo_total) AS custo, SUM(margem) AS margem, COUNT(DISTINCT ordem_compra) AS pedidos FROM dw.fato_vendas;

SELECT t.ano, COUNT(*) AS linhas, SUM(f.quantidade) AS quantidade, SUM(f.receita) AS receita FROM dw.fato_vendas f JOIN dw.dim_tempo t ON t.data_sk = f.data_sk GROUP BY t.ano ORDER BY t.ano;
