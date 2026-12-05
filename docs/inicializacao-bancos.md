# Inicialização dos bancos de dados

Este passo a passo sobe os bancos usados no projeto: `dw_vendas` (Parte 1) e `oltp_helpdesk` e `dw_helpdesk` (Parte 2). Todos ficam no mesmo contêiner PostgreSQL.

## Pré-requisitos

- Docker com Docker Compose.
- Um cliente SQL com suporte ao PostgreSQL (por exemplo pgAdmin, DataGrip ou o `psql`). O MySQL Workbench não conecta ao PostgreSQL. Quem preferir não usar cliente SQL pode seguir a alternativa por terminal indicada em cada etapa.
- Python 3 com `psycopg2-binary` (`pip install psycopg2-binary`).
- O repositório clonado.

Dados de conexão, iguais para os três bancos:

| Campo | Valor |
|---|---|
| Host | `localhost` |
| Porta | `5432` |
| Usuário | `dw` |
| Senha | `dw123` |

A senha serve só para uso local e didático.

## 1. Subir o PostgreSQL

Na raiz do projeto:

```
docker compose up -d
```

Isso cria o contêiner `dw_vendas` e o banco `dw_vendas`, ainda vazio. Os scripts da Parte 1 ficam em `sql/p1/` e não são executados automaticamente.

## 2. Criar os bancos da Parte 2

```
docker exec -it dw_vendas psql -U dw -d postgres -c "CREATE DATABASE oltp_helpdesk;"
docker exec -it dw_vendas psql -U dw -d postgres -c "CREATE DATABASE dw_helpdesk;"
```

## 3. Executar os scripts SQL

Em cada etapa abaixo, abra o script no cliente SQL, conectado ao banco indicado, e execute-o como script (todos os comandos de uma vez, não só a linha atual).

Alternativa sem cliente SQL, válida em qualquer sistema operacional: copie o arquivo para o contêiner e execute com o `psql`. Exemplo:

```
docker cp sql/p2/oltp/01_ddl.sql dw_vendas:/tmp/01_ddl.sql
docker exec dw_vendas psql -U dw -d oltp_helpdesk -f /tmp/01_ddl.sql
```

### 3.1 Parte 1: banco `dw_vendas` (opcional para a Parte 2)

Execute, nesta ordem:

1. `sql/p1/01_ddl.sql`
2. `sql/p1/02_dim_tempo.sql`

A carga dos dados é feita pelo job `pdi/p1/j_carga_dw.kjb` no Spoon. Os caminhos das planilhas ficam salvos nas transformations e precisam ser reapontados para a pasta `dados/p1/` da sua máquina.

### 3.2 Parte 2: banco transacional `oltp_helpdesk`

1. Execute `sql/p2/oltp/01_ddl.sql`.
2. Gere os dados fictícios:
   ```
   python scripts/p2/gerar_dados_oltp.py
   ```
   A saída esperada é `chamados: 6000` e `atendimentos: 23650`. O script usa semente fixa, então todos obtêm os mesmos dados. Se o contêiner não estiver na porta padrão, use as opções `--host`, `--port`, `--db`, `--user` e `--senha`.
3. Execute `sql/p2/oltp/02_validacao.sql` e confira:

| Item | Valor esperado |
|---|---|
| chamados | 6.000 |
| fechados | 5.825 |
| cancelados | 175 |
| atendimentos | 23.650 |
| solicitantes | 120 |
| tecnicos | 12 |

### 3.3 Parte 2: DW `dw_helpdesk`

1. Execute `sql/p2/dw/01_ddl_dw.sql`. Ele cria as tabelas e preenche `dim_tempo` (731 linhas) e `dim_hora` (24 linhas).
2. No Spoon, abra `pdi/p2/j_carga_dw.kjb` e execute o job inteiro. Nunca execute a transformation da fato sozinha.
3. Confira as contagens no `dw_helpdesk`:

| Tabela | Linhas esperadas |
|---|---|
| `fato_chamado` | 5.825 |
| `dim_categoria` | 8 |
| `dim_prioridade` | 4 |
| `dim_tecnico` | 12 |
| `dim_solicitante` | 120 |

## 4. Pentaho Server, cubo e dashboard

Necessário só no computador que vai apresentar.

1. Inicie o Pentaho Server e entre como `admin`.
2. Em Manage Data Sources, crie a conexão `dw_helpdesk` (PostgreSQL, `localhost:5432`) e importe `cubo/p2/helpdesk.mondrian.xml`.
3. Envie os arquivos de `relatorio/p2/cde/` (`.wcdf`, `.cdfde` e `.cda`) para a pasta `/public/Helpdesk` do servidor.
4. Abra o painel pelo servidor e confira: com os filtros em Todos, o painel mostra 5.825 chamados, 23,8% de SLA estourado, 24,1 h de resolução média e nota 3,87.

## Observações

- Parar o contêiner sem perder dados: `docker compose stop` (ou `docker compose down`).
- `docker compose down -v` apaga o volume e **todos os bancos**. Depois, é preciso repetir os passos 1 a 3.
- Se o comando do passo 2 informar que o banco já existe, ele já foi criado e pode seguir para o passo 3.
- Se a porta 5432 estiver ocupada por outro PostgreSQL na máquina, pare o outro serviço ou altere a porta em `docker-compose.yml` e use a nova porta nas conexões.
