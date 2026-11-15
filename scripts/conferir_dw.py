import sys
import psycopg2
from leitura import esperado

CONEXAO = dict(host="localhost", port=5432, dbname="dw_vendas", user="dw", password="dw123")

SQL = """
SELECT COUNT(*), SUM(quantidade), SUM(receita), SUM(custo_total), SUM(margem), COUNT(DISTINCT ordem_compra),
       (SELECT COUNT(*) FROM dw.dim_produto), (SELECT COUNT(*) FROM dw.dim_loja), (SELECT COUNT(*) FROM dw.dim_cliente)
FROM dw.fato_vendas
"""


def main():
    esp = esperado()
    with psycopg2.connect(**CONEXAO) as con, con.cursor() as cur:
        cur.execute(SQL)
        linha = cur.fetchone()
    chaves = ["linhas", "quantidade", "receita", "custo", "margem", "pedidos", "dim_produto", "dim_loja", "dim_cliente"]
    ok = True
    for chave, valor in zip(chaves, linha):
        obtido = round(float(valor or 0), 2)
        igual = abs(obtido - float(esp[chave])) < 0.01
        ok = ok and igual
        print("%-12s esperado=%-14s dw=%-14s %s" % (chave, esp[chave], obtido, "OK" if igual else "DIFERENTE"))
    sys.exit(0 if ok else 1)


main()
