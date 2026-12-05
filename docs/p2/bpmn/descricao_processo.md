# Descrição do processo: atendimento de chamados de TI

## Contexto

O processo analisado é o atendimento de chamados de suporte de TI de uma empresa fictícia. Os colaboradores (solicitantes) abrem chamados quando têm um problema com rede, servidores, sistemas, e-mail, acessos, impressoras ou equipamentos. O Service Desk registra e classifica cada chamado, e uma equipe de técnicos o resolve.

## Atores

| Ator | Papel |
|---|---|
| Solicitante | Colaborador de qualquer setor que abre o chamado, confirma a solução e responde à pesquisa de satisfação |
| Service Desk | Registra o chamado, define a categoria e a prioridade e atribui o chamado a um técnico |
| Técnico de TI | Responde, diagnostica, resolve e registra a solução. Pertence a uma das equipes: Infraestrutura, Sistemas ou Atendimento N1 |

## Fluxo

1. O solicitante identifica um problema de TI e abre um chamado.
2. O Service Desk registra o chamado e o classifica por categoria e prioridade.
3. Se o chamado não é válido (por exemplo, o solicitante desistiu), ele é cancelado e o processo termina.
4. Se é válido, o Service Desk o atribui a um técnico da equipe responsável pela categoria.
5. O técnico envia a primeira resposta ao solicitante.
6. O técnico diagnostica e tenta resolver. Enquanto o problema não for resolvido, continua o diagnóstico.
7. Resolvido o problema, o técnico registra a solução.
8. O solicitante confirma a solução. Se não aceita, o chamado volta ao técnico para novo diagnóstico.
9. Aceita a solução, o solicitante responde à pesquisa de satisfação (nota de 1 a 5) e o chamado é fechado.

## Prioridades e prazo (SLA)

Cada prioridade tem um prazo máximo de resolução, contado desde a abertura:

| Prioridade | SLA |
|---|---|
| Crítica | 4 horas |
| Alta | 8 horas |
| Média | 24 horas |
| Baixa | 72 horas |

Um chamado que passa do prazo "estoura o SLA". Esse é o principal indicador do processo.

## Estados do chamado

Aberto, Em atendimento (primeira resposta enviada), Resolvido (solução registrada), Fechado e Cancelado. Cada mudança de estado fica registrada na tabela de atendimentos, com data e hora.

## Problemas do processo e decisões que a gerência precisa tomar

- Chamados de algumas categorias demoram mais e estouram o SLA com frequência.
- O volume de chamados se concentra em certos dias e horários, o que pode sobrecarregar a equipe.
- O tempo de resolução varia entre os técnicos.
- A satisfação do solicitante cai quando o SLA é estourado.

O sistema de informações gerenciais deve responder: onde o SLA é mais violado, quando os chamados se concentram, quais técnicos ou equipes precisam de apoio e como isso afeta a satisfação.
