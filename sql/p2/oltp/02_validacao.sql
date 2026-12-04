SELECT 'chamados' AS item, COUNT(*) AS valor FROM chamado
UNION ALL SELECT 'fechados', COUNT(*) FROM chamado WHERE status = 'Fechado'
UNION ALL SELECT 'cancelados', COUNT(*) FROM chamado WHERE status = 'Cancelado'
UNION ALL SELECT 'atendimentos', COUNT(*) FROM atendimento
UNION ALL SELECT 'solicitantes', COUNT(*) FROM solicitante
UNION ALL SELECT 'tecnicos', COUNT(*) FROM tecnico;

SELECT cat.nome AS categoria,
       COUNT(*) AS chamados,
       ROUND(100.0 * SUM(CASE WHEN EXTRACT(EPOCH FROM (c.dt_resolucao - c.dt_abertura)) / 3600 > p.sla_horas THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_violou_sla
FROM chamado c
JOIN categoria cat ON cat.id_categoria = c.id_categoria
JOIN prioridade p ON p.id_prioridade = c.id_prioridade
WHERE c.status = 'Fechado'
GROUP BY cat.nome
ORDER BY pct_violou_sla DESC;
