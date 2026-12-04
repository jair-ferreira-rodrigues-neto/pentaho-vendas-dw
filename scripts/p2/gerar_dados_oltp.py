import argparse
import datetime as dt
import math
import random

import psycopg2
from psycopg2.extras import execute_values

SEMENTE = 42
TOTAL_CHAMADOS = 6000
INICIO = dt.date(2024, 1, 1)
FIM = dt.date(2025, 12, 31)

SETORES = ["Financeiro", "Comercial", "RH", "Jurídico", "Marketing", "Logística", "Diretoria", "Atendimento ao Cliente"]
EQUIPES = ["Infraestrutura", "Sistemas", "Atendimento N1"]

CATEGORIAS = [
    ("Rede e VPN", 1, 1.8, 14),
    ("Servidores", 1, 1.6, 6),
    ("Sistema ERP", 2, 1.5, 12),
    ("Software e licenças", 2, 1.0, 14),
    ("E-mail", 2, 0.6, 8),
    ("Acesso e senhas", 3, 0.4, 22),
    ("Impressoras", 3, 0.8, 12),
    ("Hardware", 3, 1.4, 12),
]

PRIORIDADES = [("Crítica", 4, 5), ("Alta", 8, 20), ("Média", 24, 50), ("Baixa", 72, 25)]

TECNICOS = [
    ("Rafael Lima", "Júnior", 1, 1.5),
    ("Camila Duarte", "Sênior", 1, 0.8),
    ("Bruno Teixeira", "Pleno", 1, 1.0),
    ("Fernanda Rocha", "Sênior", 2, 0.8),
    ("Diego Martins", "Pleno", 2, 1.0),
    ("Patrícia Gomes", "Júnior", 2, 1.3),
    ("Lucas Pereira", "Pleno", 2, 1.0),
    ("Aline Nogueira", "Júnior", 3, 1.2),
    ("Thiago Barbosa", "Pleno", 3, 1.0),
    ("Juliana Freitas", "Sênior", 3, 0.8),
    ("Marcelo Ribeiro", "Júnior", 3, 1.3),
    ("Renata Campos", "Pleno", 3, 1.0),
]

NOMES = ["Ana", "Bruno", "Carla", "Daniel", "Eduarda", "Felipe", "Gabriela", "Henrique", "Isabela", "João", "Karina", "Leonardo", "Marina", "Nicolas", "Olívia", "Pedro", "Queila", "Ricardo", "Sabrina", "Tiago", "Úrsula", "Vinícius", "Wesley", "Yasmin", "Zélia"]
SOBRENOMES = ["Almeida", "Barros", "Cardoso", "Dias", "Esteves", "Farias", "Gonçalves", "Henriques", "Ibrahim", "Junqueira", "Klein", "Lacerda", "Monteiro", "Nunes", "Oliveira", "Pinto", "Queiroz", "Ramos", "Siqueira", "Torres", "Vasconcelos", "Xavier"]

TITULOS = {
    "Rede e VPN": ["Sem acesso à VPN", "Internet lenta no setor", "Wi-Fi caindo"],
    "Servidores": ["Servidor de arquivos fora do ar", "Pasta compartilhada inacessível"],
    "Sistema ERP": ["Erro ao emitir pedido no ERP", "ERP travando no fechamento"],
    "Software e licenças": ["Instalar software", "Licença expirada"],
    "E-mail": ["Caixa de e-mail cheia", "E-mail não sincroniza"],
    "Acesso e senhas": ["Redefinir senha", "Usuário bloqueado"],
    "Impressoras": ["Impressora não imprime", "Papel atolado e erro na fila"],
    "Hardware": ["Computador não liga", "Monitor sem imagem", "Teclado com defeito"],
}

PESO_DIA_SEMANA = [1.4, 1.1, 1.0, 1.0, 0.9, 0.05, 0.05]
PESO_HORA = {7: 2, 8: 10, 9: 12, 10: 9, 11: 6, 12: 2, 13: 5, 14: 8, 15: 7, 16: 6, 17: 3, 18: 1}


def sortear(itens, pesos):
    return random.choices(itens, weights=pesos, k=1)[0]


def lognormal_com_mediana(mediana, sigma):
    return random.lognormvariate(math.log(mediana), sigma)


def gerar_datas_abertura(n):
    dias = []
    d = INICIO
    while d <= FIM:
        dias.append(d)
        d += dt.timedelta(days=1)
    total = len(dias)
    pesos = [PESO_DIA_SEMANA[x.weekday()] * (1 + 0.5 * i / total) for i, x in enumerate(dias)]
    escolhidos = random.choices(dias, weights=pesos, k=n)
    horas = list(PESO_HORA.keys())
    pesos_hora = list(PESO_HORA.values())
    resultado = []
    for dia in escolhidos:
        h = random.choices(horas, weights=pesos_hora, k=1)[0]
        resultado.append(dt.datetime(dia.year, dia.month, dia.day, h, random.randint(0, 59), random.randint(0, 59)))
    resultado.sort()
    return resultado


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--host", default="localhost")
    ap.add_argument("--port", type=int, default=5432)
    ap.add_argument("--db", default="oltp_helpdesk")
    ap.add_argument("--user", default="dw")
    ap.add_argument("--senha", default="dw123")
    args = ap.parse_args()

    random.seed(SEMENTE)

    con = psycopg2.connect(host=args.host, port=args.port, dbname=args.db, user=args.user, password=args.senha)
    cur = con.cursor()
    cur.execute("TRUNCATE atendimento, chamado, solicitante, tecnico, categoria, prioridade, equipe, setor RESTART IDENTITY CASCADE")

    execute_values(cur, "INSERT INTO setor (nome) VALUES %s", [(s,) for s in SETORES])
    execute_values(cur, "INSERT INTO equipe (nome) VALUES %s", [(e,) for e in EQUIPES])
    execute_values(cur, "INSERT INTO tecnico (nome, nivel, id_equipe) VALUES %s", [(t[0], t[1], t[2]) for t in TECNICOS])
    execute_values(cur, "INSERT INTO categoria (nome, id_equipe) VALUES %s", [(c[0], c[1]) for c in CATEGORIAS])
    execute_values(cur, "INSERT INTO prioridade (nome, sla_horas) VALUES %s", [(p[0], p[1]) for p in PRIORIDADES])

    solicitantes = []
    usados = set()
    while len(solicitantes) < 120:
        nome = random.choice(NOMES)
        sobrenome = random.choice(SOBRENOMES)
        email = f"{nome}.{sobrenome}".lower().replace("ú", "u").replace("é", "e").replace("í", "i").replace("ó", "o").replace("ã", "a").replace("ç", "c").replace("ê", "e") + "@empresa.exemplo"
        if email in usados:
            continue
        usados.add(email)
        solicitantes.append((f"{nome} {sobrenome}", email, random.randint(1, len(SETORES))))
    execute_values(cur, "INSERT INTO solicitante (nome, email, id_setor) VALUES %s", solicitantes)

    aberturas = gerar_datas_abertura(TOTAL_CHAMADOS)
    pesos_cat = [c[3] for c in CATEGORIAS]
    pesos_pri = [p[2] for p in PRIORIDADES]
    tecnicos_por_equipe = {}
    for i, t in enumerate(TECNICOS, start=1):
        tecnicos_por_equipe.setdefault(t[2], []).append(i)

    chamados = []
    eventos = []
    for id_chamado, abertura in enumerate(aberturas, start=1):
        id_solic = random.randint(1, len(solicitantes))
        idx_cat = random.choices(range(len(CATEGORIAS)), weights=pesos_cat, k=1)[0]
        cat_nome, equipe, mult, _ = CATEGORIAS[idx_cat]
        idx_pri = random.choices(range(len(PRIORIDADES)), weights=pesos_pri, k=1)[0]
        _, sla, _ = PRIORIDADES[idx_pri]
        id_tec = random.choice(tecnicos_por_equipe[equipe])
        fator_tec = TECNICOS[id_tec - 1][3]
        titulo = random.choice(TITULOS[cat_nome])

        if random.random() < 0.03:
            fechamento = abertura + dt.timedelta(hours=random.uniform(1, 30))
            chamados.append((id_solic, idx_cat + 1, idx_pri + 1, None, titulo, "Cancelado", abertura, None, None, fechamento, None))
            eventos.append((id_chamado, None, abertura, "Aberto", "Chamado aberto pelo solicitante"))
            eventos.append((id_chamado, None, fechamento, "Cancelado", "Cancelado pelo solicitante"))
            continue

        horas_res = lognormal_com_mediana(sla * 0.55 * mult * fator_tec, 0.6)
        horas_res = max(horas_res, 0.3)
        horas_resp = min(lognormal_com_mediana(sla * 0.08, 0.5), horas_res * 0.9)
        horas_resp = max(horas_resp, 0.05)
        primeira = abertura + dt.timedelta(hours=horas_resp)
        resolucao = abertura + dt.timedelta(hours=horas_res)
        fechamento = resolucao + dt.timedelta(hours=random.uniform(1, 48))
        violou = horas_res > sla
        if random.random() < 0.7:
            pesos_nota = [25, 25, 25, 15, 10] if violou else [2, 3, 10, 35, 50]
            nota = random.choices([1, 2, 3, 4, 5], weights=pesos_nota, k=1)[0]
        else:
            nota = None

        chamados.append((id_solic, idx_cat + 1, idx_pri + 1, id_tec, titulo, "Fechado", abertura, primeira, resolucao, fechamento, nota))
        eventos.append((id_chamado, None, abertura, "Aberto", "Chamado aberto pelo solicitante"))
        eventos.append((id_chamado, id_tec, primeira, "Em atendimento", "Primeira resposta do técnico"))
        eventos.append((id_chamado, id_tec, resolucao, "Resolvido", "Solução aplicada"))
        eventos.append((id_chamado, id_tec, fechamento, "Fechado", "Fechado após confirmação"))

    execute_values(
        cur,
        "INSERT INTO chamado (id_solicitante, id_categoria, id_prioridade, id_tecnico, titulo, status, dt_abertura, dt_primeira_resposta, dt_resolucao, dt_fechamento, nota_satisfacao) VALUES %s",
        chamados,
        page_size=1000,
    )
    execute_values(
        cur,
        "INSERT INTO atendimento (id_chamado, id_tecnico, dt_evento, status_novo, observacao) VALUES %s",
        eventos,
        page_size=1000,
    )
    con.commit()

    cur.execute("SELECT COUNT(*) FROM chamado")
    print("chamados:", cur.fetchone()[0])
    cur.execute("SELECT COUNT(*) FROM atendimento")
    print("atendimentos:", cur.fetchone()[0])
    cur.close()
    con.close()


if __name__ == "__main__":
    main()
