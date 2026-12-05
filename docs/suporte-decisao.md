# Suporte à decisão: atendimento de chamados de TI

## O que o painel mostra

| Achado | Dado |
|---|---|
| SLA estourado no total | 23,8% (1.387 de 5.825 chamados fechados) |
| Categorias mais críticas | Rede e VPN com 56,4% e Servidores com 45,3% de SLA estourado |
| Concentração por dia da semana | Segunda-feira concentra 25,7% dos chamados (1.496); sábado e domingo somam 1,7% |
| Concentração por hora | Das 8h às 10h chegam 2.511 chamados, 43,1% do total |
| Prioridade e SLA | Chamados críticos estouram o SLA tanto quanto os de baixa prioridade (21,8% contra 24,8%) |
| Nível do técnico | Júnior: 29,4 h em média e 31,8% de SLA estourado. Sênior: 19,7 h e 16,1% |
| Satisfação | Nota média 4,27 quando o SLA é cumprido e 2,59 quando é violado |

## Decisões apoiadas pelo sistema

1. **Reforçar a Infraestrutura (Rede e VPN, Servidores).** Alocar técnico sênior, criar roteiros de solução para os problemas recorrentes e monitoramento para evitar a abertura do chamado.
2. **Reforçar o atendimento nas segundas-feiras, das 8h às 10h.** Escala com mais técnicos no pico, em vez de equipe fixa o dia todo.
3. **Criar fila de prioridade e alerta de SLA.** Hoje a prioridade não muda o resultado: um chamado crítico, com prazo de 4 horas, deveria estourar menos que um de baixa prioridade, com prazo de 72 horas, e isso não acontece.
4. **Mentoria e treinamento para técnicos júnior.** Atribuir em dupla com um sênior os chamados mais complexos.
5. **Usar a nota de satisfação como meta ligada ao SLA.** Cumprir o prazo melhora a nota em 1,68 ponto.

## Como o sistema colaborou para a melhoria da decisão e do processo

Antes, a gerência via apenas o total de chamados. Com o DW, o cubo e o painel, passa a ver onde (categoria), quando (dia e hora) e com quem (técnico e nível) o SLA é violado, e pode agir em cada ponto. O painel interativo permite combinar filtros de ano e categoria e conferir o efeito de cada decisão sobre os indicadores.

## Limites

- Os dados são fictícios, gerados por script, com padrões embutidos para fins didáticos.
- O ganho esperado de cada decisão é uma hipótese, não um resultado medido.
- Os tempos de resolução são contados em horas corridas, sem descontar noites e fins de semana.
