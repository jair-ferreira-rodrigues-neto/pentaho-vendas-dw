# Data Warehouse de vendas com Pentaho (SAD, Atividade Avaliativa 02)

Exemplo prático do trabalho de Sistemas de Apoio à Decisão (IF Sudeste MG, Campus Juiz de Fora). O repositório sobe o banco do Data Warehouse (PostgreSQL) com Docker Compose e traz os scripts, as consultas, o esquema do cubo e as ferramentas de conferência. O Pentaho (Spoon, Server, Schema Workbench e Report Designer) é instalado à parte, conforme o guia do grupo.

## O que o repositório contém

| Pasta ou arquivo | Função |
| --- | --- |
| `docker-compose.yml` | Sobe o PostgreSQL 16 (usuário `dw`, senha `dw123`, banco `dw_vendas`, porta 5432) |
| `sql/01_ddl.sql` | Cria o esquema `dw` com 4 dimensões e a tabela fato |
| `sql/02_dim_tempo.sql` | Preenche `dim_tempo` de 2020 a 2022 |
| `sql/validacao.sql` | Contagens e totais para conferir a carga |
| `sql/consultas_dashboard.sql` | As quatro consultas do painel |
| `cubo/vendas.mondrian.xml` | Esquema do cubo, para importar ou usar de referência no Schema Workbench |
| `pdi/` | Transformations `t_dim_produto`, `t_dim_loja`, `t_dim_cliente`, `t_fato_vendas` e o job `j_carga_dw` (Spoon) |
| `relatorio/` | Relatório `painel_vendas.prpt` do Report Designer (painel publicado no Pentaho Server) |
| `docs/capturas/` | Capturas de tela do Spoon, DBeaver, Schema Workbench e do painel |
| `scripts/` | Conferência da carga e alternativa em Python |
| `dados/` | Recebe os arquivos `.xlsx` da base (não são versionados) |

Os arquivos `sql/` são executados automaticamente na primeira vez que o contêiner é criado.

## Como executar

1. Instale Docker (Docker Desktop no Windows, com WSL 2) e Git.
2. Clone o repositório e entre na pasta:
   `git clone <URL-do-repositorio>` e `cd pentaho-vendas-dw`
3. Copie para a pasta `dados/` os arquivos da pasta "7. Vendas": `Base Vendas - 2020.xlsx`, `Base Vendas - 2021.xlsx`, `Base Vendas - 2022.xlsx`, `Cadastro Clientes.xlsx`, `Cadastro Produtos.xlsx`, `Cadastro Lojas.xlsx` e `Cadastro Localidades.xlsx`.
4. Suba o banco: `docker compose up -d`. Confira com `docker compose ps`.
5. Instale o Pentaho conforme o guia e execute o job `j_carga_dw` no Spoon, sempre o job inteiro, nunca a `t_fato_vendas` sozinha. O job limpa as tabelas (TRUNCATE), carrega dimensões e fato e, no fim, recalcula receita, custo e margem com um `UPDATE`, porque o Table output gravava esses valores arredondados.
   Os caminhos dos arquivos nos `.ktr` e no `.kjb` são absolutos da máquina do autor (`C:\Users\shoda\IdeaProjects\pentaho-vendas-dw`): ao clonar em outro local, abra cada arquivo no Spoon e reaponte as planilhas (Excel Input) e as transformations do job.
6. Confira a carga: `docker compose exec -T dw psql -U dw -d dw_vendas < sql/validacao.sql` ou, com Python, `python scripts/conferir_dw.py`.
7. Para recomeçar do zero: `docker compose down -v` e `docker compose up -d`.

## Resultados esperados após a carga

| Verificação | Valor |
| --- | --- |
| Linhas em `fato_vendas` | 56.046 |
| Soma de `quantidade` | 84.174 |
| Soma de `receita` | 15.226.080,56 |
| Soma de `custo_total` | 3.860.844,90 |
| Soma de `margem` | 11.365.235,66 |
| Pedidos distintos | 25.164 |
| Linhas em `dim_produto` / `dim_loja` / `dim_cliente` | 293 / 306 / 18.148 |
| Linhas em `dim_tempo` | 1.096 |

Se o ETL do Pentaho der esses números, a carga está correta.

## Cubo e painel

- Cubo: `cubo/vendas.mondrian.xml` (cubo Vendas, dimensões Tempo, Produto, Loja e Cliente; medidas Quantidade, Receita, Custo, Margem e Pedidos). Foi testado com consultas MDX no Schema Workbench e importado no servidor em Manage Data Sources > Import Analysis.
- Painel: `relatorio/painel_vendas.prpt` (Report Designer, quatro gráficos em sub-relatórios), publicado em `/public/Vendas`. Consultas em `sql/consultas_dashboard.sql`.
- Versão: Pentaho CE 9.4.0.0-343. O CDE não instala nesta versão, por isso o painel é um relatório, sem filtros interativos.

## Alternativas se o PDI ou o Excel derem problema

- `python scripts/xlsx_para_csv.py` converte os arquivos para CSV em `dados/csv/`, já sem e-mail, CPF, nome e dados dos gerentes.
- `python scripts/carregar_dw_python.py` faz a mesma carga que o job do Pentaho. Serve de gabarito e como plano B. Requer `pip install pandas openpyxl psycopg2-binary`.

## Cuidados

- Os dados do `.xlsx` não devem ser enviados ao GitHub: a licença da base não é conhecida pelo grupo, e o cadastro de clientes traz e-mail e documento. Por isso `dados/` está no `.gitignore`.
- Os binários do Pentaho também não entram no repositório.
- A senha `dw123` é apenas para uso local e didático.
