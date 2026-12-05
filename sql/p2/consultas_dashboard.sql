SELECT -1 AS valor, 'Todos' AS rotulo
UNION ALL
SELECT DISTINCT ano::INT, ano::TEXT FROM dim_tempo
ORDER BY valor;

SELECT 'Todas' AS valor, 'Todas' AS rotulo, 0 AS ordem
UNION ALL
SELECT categoria, categoria, 1 FROM dim_categoria
ORDER BY 3, 1;

SELECT COUNT(*) AS chamados,
       ROUND(100.0 * SUM(f.violou_sla) / NULLIF(COUNT(*), 0), 1) AS pct_sla,
       ROUND(AVG(f.tempo_resolucao_h), 1) AS tempo_resolucao,
       ROUND(AVG(f.nota_satisfacao), 2) AS nota
FROM fato_chamado f
JOIN dim_tempo t ON t.data_sk = f.data_abertura_sk
JOIN dim_categoria c ON c.categoria_sk = f.categoria_sk
WHERE (${p_ano} < 0 OR t.ano = ${p_ano})
  AND (CAST(${p_cat} AS TEXT) = 'Todas' OR c.categoria = ${p_cat});

SELECT t.ano || '-' || LPAD(t.mes::TEXT, 2, '0') AS mes, COUNT(*) AS chamados
FROM fato_chamado f
JOIN dim_tempo t ON t.data_sk = f.data_abertura_sk
JOIN dim_categoria c ON c.categoria_sk = f.categoria_sk
WHERE (${p_ano} < 0 OR t.ano = ${p_ano})
  AND (CAST(${p_cat} AS TEXT) = 'Todas' OR c.categoria = ${p_cat})
GROUP BY t.ano, t.mes
ORDER BY t.ano, t.mes;

SELECT t.dia_semana, COUNT(*) AS chamados
FROM fato_chamado f
JOIN dim_tempo t ON t.data_sk = f.data_abertura_sk
JOIN dim_categoria c ON c.categoria_sk = f.categoria_sk
WHERE (${p_ano} < 0 OR t.ano = ${p_ano})
  AND (CAST(${p_cat} AS TEXT) = 'Todas' OR c.categoria = ${p_cat})
GROUP BY t.dia_semana_num, t.dia_semana
ORDER BY t.dia_semana_num;

SELECT LPAD(h.hora::TEXT, 2, '0') || 'h' AS hora, COUNT(*) AS chamados
FROM fato_chamado f
JOIN dim_hora h ON h.hora_sk = f.hora_abertura_sk
JOIN dim_tempo t ON t.data_sk = f.data_abertura_sk
JOIN dim_categoria c ON c.categoria_sk = f.categoria_sk
WHERE (${p_ano} < 0 OR t.ano = ${p_ano})
  AND (CAST(${p_cat} AS TEXT) = 'Todas' OR c.categoria = ${p_cat})
GROUP BY h.hora
ORDER BY h.hora;

SELECT c.categoria, ROUND(100.0 * SUM(f.violou_sla) / COUNT(*), 1) AS pct_sla
FROM fato_chamado f
JOIN dim_categoria c ON c.categoria_sk = f.categoria_sk
JOIN dim_tempo t ON t.data_sk = f.data_abertura_sk
WHERE (${p_ano} < 0 OR t.ano = ${p_ano})
GROUP BY c.categoria
ORDER BY pct_sla DESC;

SELECT tc.tecnico, ROUND(AVG(f.tempo_resolucao_h), 1) AS tempo_resolucao
FROM fato_chamado f
JOIN dim_tecnico tc ON tc.tecnico_sk = f.tecnico_sk
JOIN dim_tempo t ON t.data_sk = f.data_abertura_sk
JOIN dim_categoria c ON c.categoria_sk = f.categoria_sk
WHERE (${p_ano} < 0 OR t.ano = ${p_ano})
  AND (CAST(${p_cat} AS TEXT) = 'Todas' OR c.categoria = ${p_cat})
GROUP BY tc.tecnico
ORDER BY tempo_resolucao DESC;