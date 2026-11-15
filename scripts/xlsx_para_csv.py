import os
from leitura import carregar, PASTA

vendas, produtos, lojas, locais, clientes = carregar()
saida = os.path.join(PASTA, "csv")
os.makedirs(saida, exist_ok=True)
clientes = clientes.drop(columns=["nome", "sobrenome", "email", "documento"])
lojas = lojas.drop(columns=["gerente", "documento_gerente"])
vendas["data"] = vendas["data"].dt.strftime("%Y-%m-%d")
produtos.drop(columns=["observacao"]).to_csv(os.path.join(saida, "produtos.csv"), index=False, encoding="utf-8")
lojas.to_csv(os.path.join(saida, "lojas.csv"), index=False, encoding="utf-8")
locais.to_csv(os.path.join(saida, "localidades.csv"), index=False, encoding="utf-8")
clientes.to_csv(os.path.join(saida, "clientes.csv"), index=False, encoding="utf-8")
vendas.to_csv(os.path.join(saida, "vendas.csv"), index=False, encoding="utf-8")
print("CSVs gerados em", saida)
