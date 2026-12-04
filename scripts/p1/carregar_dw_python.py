import psycopg2
from psycopg2.extras import execute_values
from leitura import carregar

CONEXAO = dict(host="localhost", port=5432, dbname="dw_vendas", user="dw", password="dw123")


def linhas(df):
    return [tuple(None if v != v else v for v in r) for r in df.itertuples(index=False, name=None)]


def main():
    vendas, produtos, lojas, locais, clientes = carregar()
    lojas = lojas.merge(locais, on="id_localidade", how="left")
    clientes["ano_nascimento"] = clientes["data_nascimento"].astype(str).str.extract(r"(\d{4})")[0].astype(int)
    with psycopg2.connect(**CONEXAO) as con, con.cursor() as cur:
        cur.execute("TRUNCATE dw.fato_vendas, dw.dim_produto, dw.dim_loja, dw.dim_cliente RESTART IDENTITY CASCADE")
        execute_values(cur, "INSERT INTO dw.dim_produto (sku, produto, marca, tipo_produto, preco_unitario, custo_unitario) VALUES %s",
                       linhas(produtos[["sku", "produto", "marca", "tipo_produto", "preco_unitario", "custo_unitario"]]))
        execute_values(cur, "INSERT INTO dw.dim_loja (id_loja, nome_loja, tipo_loja, qtd_colaboradores, pais, continente) VALUES %s",
                       linhas(lojas[["id_loja", "nome_loja", "tipo_loja", "qtd_colaboradores", "pais", "continente"]]))
        execute_values(cur, "INSERT INTO dw.dim_cliente (id_cliente, genero, estado_civil, num_filhos, nivel_escolar, ano_nascimento) VALUES %s",
                       linhas(clientes[["id_cliente", "genero", "estado_civil", "num_filhos", "nivel_escolar", "ano_nascimento"]]))
        cur.execute("SELECT sku, produto_sk FROM dw.dim_produto")
        sk_p = dict(cur.fetchall())
        cur.execute("SELECT id_loja, loja_sk FROM dw.dim_loja")
        sk_l = dict(cur.fetchall())
        cur.execute("SELECT id_cliente, cliente_sk FROM dw.dim_cliente")
        sk_c = dict(cur.fetchall())
        preco = produtos.set_index("sku")["preco_unitario"].to_dict()
        custo = produtos.set_index("sku")["custo_unitario"].to_dict()
        saida = []
        for r in vendas.itertuples(index=False):
            q = int(r.quantidade)
            rec = round(q * float(preco[r.sku]), 2)
            cus = round(q * float(custo[r.sku]), 2)
            saida.append((int(r.data.strftime("%Y%m%d")), sk_p[r.sku], sk_l[int(r.id_loja)], sk_c[int(r.id_cliente)], r.ordem_compra, q, rec, cus, round(rec - cus, 2)))
        execute_values(cur, "INSERT INTO dw.fato_vendas (data_sk, produto_sk, loja_sk, cliente_sk, ordem_compra, quantidade, receita, custo_total, margem) VALUES %s",
                       saida, page_size=5000)
    print("Carga concluida:", len(saida), "linhas na fato")


main()
