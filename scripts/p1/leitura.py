import glob
import os
import pandas as pd

PASTA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "dados")


def arquivo(padrao):
    achados = sorted(glob.glob(os.path.join(PASTA, padrao)))
    if not achados:
        raise SystemExit("Arquivo nao encontrado na pasta dados/: " + padrao)
    return achados


def carregar():
    vendas = pd.concat([pd.read_excel(f) for f in arquivo("Base Vendas - *.xlsx")], ignore_index=True)
    vendas.columns = ["data", "ordem_compra", "sku", "id_cliente", "quantidade", "id_loja"]
    produtos = pd.read_excel(arquivo("Cadastro Produtos.xlsx")[0])
    produtos.columns = ["sku", "produto", "marca", "tipo_produto", "preco_unitario", "custo_unitario", "observacao"]
    lojas = pd.read_excel(arquivo("Cadastro Lojas.xlsx")[0])
    lojas.columns = ["id_loja", "nome_loja", "qtd_colaboradores", "tipo_loja", "id_localidade", "gerente", "documento_gerente"]
    locais = pd.read_excel(arquivo("Cadastro Localidades.xlsx")[0])
    locais.columns = ["id_localidade", "pais", "continente"]
    clientes = pd.read_excel(arquivo("Cadastro Clientes.xlsx")[0], header=2).iloc[:, :10]
    clientes.columns = ["id_cliente", "nome", "sobrenome", "email", "genero", "data_nascimento", "estado_civil", "num_filhos", "nivel_escolar", "documento"]
    clientes = clientes.dropna(subset=["id_cliente"])
    clientes["id_cliente"] = clientes["id_cliente"].astype(int)
    return vendas, produtos, lojas, locais, clientes


def esperado():
    vendas, produtos, lojas, locais, clientes = carregar()
    f = vendas.merge(produtos, on="sku").merge(lojas, on="id_loja")
    f["receita"] = f["quantidade"] * f["preco_unitario"]
    f["custo_total"] = f["quantidade"] * f["custo_unitario"]
    f["margem"] = f["receita"] - f["custo_total"]
    return {
        "linhas": len(f),
        "quantidade": int(f["quantidade"].sum()),
        "receita": round(float(f["receita"].sum()), 2),
        "custo": round(float(f["custo_total"].sum()), 2),
        "margem": round(float(f["margem"].sum()), 2),
        "pedidos": int(f["ordem_compra"].nunique()),
        "dim_produto": len(produtos),
        "dim_loja": len(lojas),
        "dim_cliente": len(clientes),
    }
