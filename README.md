# Data Warehouse com Pentaho (SAD, Atividade Avaliativa 02)

Trabalho de Sistemas de Apoio à Decisão (IF Sudeste MG, Campus Juiz de Fora), disciplina de Ferramentas de BI, professor Emerson Moraes.

**Autores:** Jair Ferreira Rodrigues Neto, Jefferson Douglas e Silva de Souza e Mauro Lucas de Oliveira Araujo.

 O repositório tem duas partes que usam o mesmo contêiner PostgreSQL 16 (Docker Compose) e o Pentaho CE 9.4 (Spoon, Server, Schema Workbench e, na Parte 1, Report Designer), instalado à parte.

| Parte | Tema | Bancos |
| --- | --- | --- |
| 1 | Data Warehouse de vendas, a partir de planilhas Excel | `dw_vendas` |
| 2 | Help Desk de TI: do sistema transacional ao data warehouse | `oltp_helpdesk` e `dw_helpdesk` |

## Estrutura

| Pasta ou arquivo | Parte 1 | Parte 2 |
| --- | --- | --- |
| `sql/` | `p1/`: DDL, `dim_tempo`, validação e consultas do painel | `p2/oltp/`: DDL e validação do OLTP; `p2/dw/`: DDL do DW; `p2/consultas_dashboard.sql` |
| `scripts/` | `p1/`: conferência e alternativa em Python | `p2/gerar_dados_oltp.py`: gera os dados fictícios |
| `pdi/` | `p1/`: transformations e job de vendas | `p2/`: `j_carga_dw.kjb` e cinco transformations (quatro dimensões e o fato) |
| `cubo/` | `p1/vendas.mondrian.xml` | `p2/helpdesk.mondrian.xml` |
| `relatorio/` | `p1/`: `.prpt` e `p1/cde/` | `p2/cde/`: dashboard CDE de chamados |
| `docs/` | `p1/capturas/` | `p2/`: capturas, BPMN, descrição do processo e notas |
| `dados/p1/` | Planilhas `.xlsx` (não versionadas) | não usa |

Também na raiz: `docker-compose.yml` e `docs/cde-dashboard.md` (como o dashboard CDE foi montado).

## Como subir o ambiente

1. Instale Docker (no Windows, Docker Desktop com WSL 2), Git, um cliente SQL para PostgreSQL e, para a Parte 2, Python com `psycopg2-binary`.
2. Clone o repositório: `git clone https://github.com/jair-ferreira-rodrigues-neto/pentaho-vendas-dw.git` e `cd pentaho-vendas-dw`.
3. Suba o PostgreSQL: `docker compose up -d`. Confira com `docker compose ps`.
4. Crie os bancos e execute os scripts na ordem indicada em **`docs/p2/inicializacao-bancos.md`**.

Os scripts SQL **não** são executados automaticamente: os bancos são criados e preenchidos manualmente, conforme esse passo a passo. Conexão: `localhost:5432`, usuário `dw`, senha `dw123`.

`docker compose down -v` apaga todos os bancos. Depois dele, repita o passo a passo.

## Parte 1: vendas

Copie as planilhas para `dados/p1/`, crie o banco `dw_vendas`, rode `sql/p1/01_ddl.sql` e `sql/p1/02_dim_tempo.sql` e execute o job de `pdi/p1/` no Spoon, apontando os caminhos das planilhas para `dados/p1/`.

Valores esperados: 56.046 linhas em `fato_vendas`, receita 15.226.080,56, 25.164 pedidos distintos e 1.096 linhas em `dim_tempo`.

Há dois painéis sobre esse DW: o relatório do Report Designer (`relatorio/p1/painel_vendas.prpt`) e o dashboard CDE (`relatorio/p1/cde/`). Alternativas em Python: `scripts/p1/xlsx_para_csv.py` e `scripts/p1/carregar_dw_python.py`.

## Parte 2: Help Desk de TI

Fluxo completo:

1. **Processo e BPMN:** `docs/p2/atendimento_chamados.bpmn` (e `.png`) e `docs/p2/descricao_processo.md`.
2. **Modelo transacional:** crie `oltp_helpdesk` e rode `sql/p2/oltp/01_ddl.sql` (8 tabelas).
3. **Dados do processo:** rode `python scripts/p2/gerar_dados_oltp.py` (semente fixa). Valide com `sql/p2/oltp/02_validacao.sql`: 6.000 chamados e 23.650 atendimentos.
4. **Modelo dimensional:** crie `dw_helpdesk` e rode `sql/p2/dw/01_ddl_dw.sql` (esquema estrela com `fato_chamado` e seis dimensões).
5. **ETL:** execute `pdi/p2/j_carga_dw.kjb` no Spoon (sempre o job inteiro). Esperado: 5.825 linhas em `fato_chamado`, 731 em `dim_tempo`, 24 em `dim_hora`, 8 categorias, 4 prioridades, 12 técnicos e 120 solicitantes.
6. **Cubo:** `cubo/p2/helpdesk.mondrian.xml`, aberto no Schema Workbench (cubo `Chamados`). A edição Community não tem o Analyzer; a conferência é por consulta MDX.
7. **Dashboard:** `relatorio/p2/cde/` (`painel_chamados_cde`), com as consultas em `sql/p2/consultas_dashboard.sql` e fonte JNDI `dw_helpdesk`. Publique em `/public/Helpdesk` no Pentaho Server.
8. **Suporte à decisão:** `docs/p2/suporte-decisao.md`.

Valores para conferir no painel (todos os anos, todas as categorias): 23,8% de chamados com SLA estourado (1.387 de 5.825); Rede e VPN 56,4% e Servidores 45,3%.

Os dados são fictícios, gerados por script, e as conclusões são hipóteses de demonstração.

## Arquivos entregues no SIGAA

O ZIP da entrega é um resumo deste repositório. Correspondência de pastas:

| No ZIP | No repositório |
| --- | --- |
| `bpmn/` | `docs/p2/` (`atendimento_chamados.bpmn`, `.png` e `descricao_processo.md`) |
| `modelos/` | `docs/p2/capturas/` (diagramas do OLTP e do DW) |
| `sql/` | `sql/p2/oltp/` e `sql/p2/dw/` |
| `suporte-decisao.md` | `docs/p2/suporte-decisao.md` |

Os demais arquivos (PDI, cubo, dashboard CDE, scripts e notas) estão apenas no repositório.

## Cuidados

- Os dados `.xlsx` da Parte 1 são uma base pública divulgada pela Hashtag Treinamentos em material de treinamento de BI e são usados aqui apenas para fins didáticos. O repositório é público e o cadastro de clientes traz e-mail e documento, então essas planilhas não são versionadas: `dados/` está no `.gitignore`. Para reproduzir a Parte 1, baixe a base no site da Hashtag Treinamentos.
- Os binários do Pentaho e a pasta `.idea/` também não entram no repositório.
- A senha `dw123` é só para uso local e didático.
