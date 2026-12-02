#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Migração do banco "Steam" (PostgreSQL) para MongoDB.

Fluxo: EXTRAIR (PostgreSQL) -> TRANSFORMAR (em memória) -> CARREGAR (MongoDB).

Dependências:  pip install psycopg2-binary pymongo

Uso:
  export PG_DSN="dbname=steam user=postgres password=... host=localhost"
  export MONGO_URI="mongodb://localhost:27017"
  python migrar_postgres_para_mongo.py              # migra de verdade
  python migrar_postgres_para_mongo.py --dry-run    # só transforma e valida

Atenção: as 6 coleções de destino são APAGADAS e recriadas a cada execução,
o que torna o script idempotente (pode ser rodado quantas vezes for preciso).

Decisões de modelagem (16 tabelas -> 6 coleções):
  jogadores     <- Jogador + Biblioteca + ConteudoInstalado + Conquistas (embutidos)
  distribuidores<- Distribuidor
  itens         <- Item + Jogo + DLC (campo "tipo") + Promocao (embutida)
  comunidades   <- Comunidade
  postagens     <- Postagem + Analise + Guia + Discussao (embutidos)
  conjuntos     <- Conjunto + ItemConjunto (lista de jogos embutida)
Os ids do PostgreSQL são mantidos como _id, então todas as referências
(distribuidor_id, jogo_id, nick_id...) continuam válidas sem remapeamento.
"""
import argparse
import os
import sys
from collections import defaultdict
from datetime import date, datetime
from decimal import Decimal

TABELAS = [
    "jogador", "distribuidor", "item", "jogo", "dlc", "comunidade", "postagem",
    "biblioteca", "promocao", "analise", "guia", "discussao",
    "conteudoinstalado", "conquistas", "conjunto", "itemconjunto",
]

# Índices úteis para as consultas (o _id já é indexado automaticamente).
INDICES = {
    "itens": ["tipo", "distribuidor_id", "jogo_id"],
    "jogadores": ["biblioteca.item_id", "conteudoInstalado", "conquistas.jogo_id"],
    "comunidades": ["jogo_id"],
    "postagens": ["comunidade_id", "nick_id", "distribuidor_id"],
}


# --------------------------------------------------------------------------
# Utilitários
# --------------------------------------------------------------------------
def _norm(v):
    """Converte tipos do psycopg2 que o BSON não aceita."""
    if isinstance(v, datetime):
        return v
    if isinstance(v, date):          # DATE -> Date (meia-noite)
        return datetime(v.year, v.month, v.day)
    if isinstance(v, Decimal):       # NUMERIC -> double
        return float(v)
    return v


def doc(**campos):
    """Monta um documento: normaliza os tipos e omite campos nulos."""
    return {k: _norm(v) for k, v in campos.items() if v is not None}


def agrupar(linhas, chave):
    grupos = defaultdict(list)
    for r in linhas:
        grupos[r[chave]].append(r)
    return grupos


# --------------------------------------------------------------------------
# EXTRAIR
# --------------------------------------------------------------------------
def extrair(conn):
    """Lê todas as tabelas. O PostgreSQL devolve nomes de coluna em minúsculas."""
    import psycopg2.extras
    dados = {}
    with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
        for tabela in TABELAS:
            cur.execute(f"SELECT * FROM {tabela}")
            dados[tabela] = [dict(r) for r in cur.fetchall()]
    return dados


# --------------------------------------------------------------------------
# TRANSFORMAR  (função pura: dict de tabelas -> dict de coleções)
# --------------------------------------------------------------------------
def transformar(d):
    c = {}

    # --- jogadores (biblioteca, conteúdo instalado e conquistas embutidos) ---
    bib = agrupar(sorted(d["biblioteca"], key=lambda r: r["item_id"]), "nick_id")
    inst = agrupar(sorted(d["conteudoinstalado"], key=lambda r: r["conteudo_id"]), "nick_id")
    conq = agrupar(sorted(d["conquistas"], key=lambda r: r["id"]), "nick_id")
    c["jogadores"] = [
        doc(
            _id=j["id"],
            nickname=j["nickname"],
            nomeJogador=j["nomejogador"],
            dataCriacao=j["datacriacao"],
            biblioteca=[
                doc(item_id=b["item_id"], tempoJogo=b["tempojogo"],
                    dataUltima=b["dataultima"], dataAquisicao=b["dataaquisicao"])
                for b in bib[j["id"]]
            ],
            conteudoInstalado=[x["conteudo_id"] for x in inst[j["id"]]],
            conquistas=[doc(id=q["id"], jogo_id=q["jogo_id"]) for q in conq[j["id"]]],
        )
        for j in sorted(d["jogador"], key=lambda r: r["id"])
    ]

    # --- distribuidores ---
    c["distribuidores"] = [
        doc(_id=x["id"], nomeDistribuidor=x["nomedistribuidor"], dataCriacao=x["datacriacao"])
        for x in sorted(d["distribuidor"], key=lambda r: r["id"])
    ]

    # --- itens (Item + Jogo + DLC unificados; promoções embutidas) ---
    jogos = {r["item_id"]: r for r in d["jogo"]}
    dlcs = {r["item_id"]: r for r in d["dlc"]}
    promos = agrupar(sorted(d["promocao"], key=lambda r: r["id"]), "item_id")
    itens = []
    for i in sorted(d["item"], key=lambda r: r["id"]):
        if i["id"] in jogos:
            tipo, extra = "jogo", {"tipoLancamento": jogos[i["id"]]["tipolancamento"]}
        elif i["id"] in dlcs:
            tipo, extra = "dlc", {"jogo_id": dlcs[i["id"]]["jogo_id"]}
        else:
            tipo, extra = "item", {}
        itens.append(doc(
            _id=i["id"],
            tipo=tipo,
            titulo=i["titulo"],
            genero=i["genero"],
            preco=i["preco"],
            desconto=i["desconto"],
            dataLancamento=i["datalancamento"],
            avaliacaoRecente=i["avaliacaorecente"],
            avaliacaoHistorica=i["avaliacaohistorica"],
            distribuidor_id=i["distribuidor_id"],
            **extra,
            promocoes=[
                doc(id=p["id"], tema=p["tema"], dataInicio=p["datainicio"], dataFim=p["datafim"])
                for p in promos[i["id"]]
            ],
        ))
    c["itens"] = itens

    # --- comunidades ---
    c["comunidades"] = [
        doc(_id=x["id"], nomeComunidade=x["nomecomunidade"], jogo_id=x["jogo_id"])
        for x in sorted(d["comunidade"], key=lambda r: r["id"])
    ]

    # --- postagens (Analise, Guia e Discussao embutidos) ---
    # Analise tem id próprio (pode haver várias por postagem) -> array.
    # Guia e Discussao têm postagem_id como PK (no máximo 1) -> subdocumento.
    # Os três são opcionais e NÃO exclusivos: nos dados, cada postagem tem os três.
    analises = agrupar(sorted(d["analise"], key=lambda r: r["id"]), "postagem_id")
    guias = {g["postagem_id"]: g for g in d["guia"]}
    discussoes = {x["postagem_id"]: x for x in d["discussao"]}
    c["postagens"] = [
        doc(
            _id=p["id"],
            titulo=p["titulo"],
            dataPublicacao=p["datapublicacao"],
            distribuidor_id=p["distribuidor_id"],
            comunidade_id=p["comunidade_id"],
            nick_id=p["nick_id"],
            analises=[
                doc(id=a["id"], descricao=a["descricao"], recomendacao=a["recomendacao"])
                for a in analises[p["id"]]
            ],
            guia=doc(conteudo=guias[p["id"]]["conteudo"]) if p["id"] in guias else None,
            discussao=doc(topico=discussoes[p["id"]]["topico"]) if p["id"] in discussoes else None,
        )
        for p in sorted(d["postagem"], key=lambda r: r["id"])
    ]

    # --- conjuntos (ItemConjunto vira a lista "jogos") ---
    membros = agrupar(sorted(d["itemconjunto"], key=lambda r: r["jogo_id"]), "conjunto_id")
    c["conjuntos"] = [
        doc(
            _id=x["id"],
            nome=x["nome"],
            preco=x["preco"],
            desconto=x["desconto"],
            jogos=[m["jogo_id"] for m in membros[x["id"]]],
        )
        for x in sorted(d["conjunto"], key=lambda r: r["id"])
    ]
    return c


# --------------------------------------------------------------------------
# VALIDAR
# --------------------------------------------------------------------------
def conferir_contagens(d, c):
    """Compara o nº de linhas de cada tabela com o nº de documentos/subdocumentos."""
    problemas = []

    def cmp(nome, origem, destino):
        ok = origem == destino
        print(f"  {nome:<40} origem={origem:<4} destino={destino:<4} {'OK' if ok else 'DIVERGENTE'}")
        if not ok:
            problemas.append(nome)

    cmp("Jogador -> jogadores", len(d["jogador"]), len(c["jogadores"]))
    cmp("Distribuidor -> distribuidores", len(d["distribuidor"]), len(c["distribuidores"]))
    cmp("Item -> itens", len(d["item"]), len(c["itens"]))
    cmp("Jogo -> itens (tipo=jogo)", len(d["jogo"]), sum(i["tipo"] == "jogo" for i in c["itens"]))
    cmp("DLC -> itens (tipo=dlc)", len(d["dlc"]), sum(i["tipo"] == "dlc" for i in c["itens"]))
    cmp("Comunidade -> comunidades", len(d["comunidade"]), len(c["comunidades"]))
    cmp("Postagem -> postagens", len(d["postagem"]), len(c["postagens"]))
    cmp("Conjunto -> conjuntos", len(d["conjunto"]), len(c["conjuntos"]))
    cmp("Biblioteca -> jogadores.biblioteca", len(d["biblioteca"]),
        sum(len(j["biblioteca"]) for j in c["jogadores"]))
    cmp("ConteudoInstalado -> jogadores.conteudoInstalado", len(d["conteudoinstalado"]),
        sum(len(j["conteudoInstalado"]) for j in c["jogadores"]))
    cmp("Conquistas -> jogadores.conquistas", len(d["conquistas"]),
        sum(len(j["conquistas"]) for j in c["jogadores"]))
    cmp("Promocao -> itens.promocoes", len(d["promocao"]),
        sum(len(i["promocoes"]) for i in c["itens"]))
    cmp("Analise -> postagens.analises", len(d["analise"]),
        sum(len(p["analises"]) for p in c["postagens"]))
    cmp("Guia -> postagens.guia", len(d["guia"]), sum("guia" in p for p in c["postagens"]))
    cmp("Discussao -> postagens.discussao", len(d["discussao"]),
        sum("discussao" in p for p in c["postagens"]))
    cmp("ItemConjunto -> conjuntos.jogos", len(d["itemconjunto"]),
        sum(len(x["jogos"]) for x in c["conjuntos"]))
    return problemas


def conferir_referencias(c):
    """Procura referências para _id inexistentes (o MongoDB não tem FOREIGN KEY)."""
    ids = {nome: {x["_id"] for x in docs} for nome, docs in c.items()}

    def vals(colecao, getter):
        out = []
        for x in c[colecao]:
            v = getter(x)
            out.extend(v if isinstance(v, list) else [v])
        return [v for v in out if v is not None]

    refs = [
        ("itens.distribuidor_id", vals("itens", lambda x: x.get("distribuidor_id")), "distribuidores"),
        ("itens.jogo_id (DLC)", vals("itens", lambda x: x.get("jogo_id")), "itens"),
        ("comunidades.jogo_id", vals("comunidades", lambda x: x.get("jogo_id")), "itens"),
        ("postagens.distribuidor_id", vals("postagens", lambda x: x.get("distribuidor_id")), "distribuidores"),
        ("postagens.comunidade_id", vals("postagens", lambda x: x.get("comunidade_id")), "comunidades"),
        ("postagens.nick_id", vals("postagens", lambda x: x.get("nick_id")), "jogadores"),
        ("jogadores.biblioteca.item_id", vals("jogadores", lambda x: [b["item_id"] for b in x["biblioteca"]]), "itens"),
        ("jogadores.conteudoInstalado", vals("jogadores", lambda x: x["conteudoInstalado"]), "itens"),
        ("jogadores.conquistas.jogo_id", vals("jogadores", lambda x: [q["jogo_id"] for q in x["conquistas"]]), "itens"),
        ("conjuntos.jogos", vals("conjuntos", lambda x: x["jogos"]), "itens"),
    ]
    problemas = []
    print("Integridade referencial:")
    for nome, valores, alvo in refs:
        orfaos = sorted(set(valores) - ids[alvo])
        print(f"  {nome:<34} -> {alvo:<15} {'OK' if not orfaos else 'ÓRFÃOS: ' + str(orfaos)}")
        if orfaos:
            problemas.append(nome)
    return problemas


def avisar_qualidade(c):
    """Avisos que não impedem a migração (dados suspeitos já presentes na origem)."""
    lancamento = {i["_id"]: i.get("dataLancamento") for i in c["itens"]}
    suspeitos = [
        (j["_id"], b["item_id"])
        for j in c["jogadores"] for b in j["biblioteca"]
        if lancamento.get(b["item_id"]) and b["dataAquisicao"] < lancamento[b["item_id"]]
    ]
    if suspeitos:
        print(f"Aviso: {len(suspeitos)} itens de biblioteca com dataAquisicao anterior ao "
              f"lançamento do item (jogador, item): {suspeitos}")
    if not any(x["jogos"] for x in c["conjuntos"]):
        print("Aviso: nenhum conjunto possui jogos (ItemConjunto vazio na origem).")


# --------------------------------------------------------------------------
# CARREGAR
# --------------------------------------------------------------------------
def carregar(c, uri, nome_db):
    from pymongo import MongoClient
    db = MongoClient(uri)[nome_db]
    for nome, docs in c.items():
        db[nome].drop()
        if docs:
            db[nome].insert_many(docs)
        print(f"  {nome:<16} {db[nome].count_documents({}):>4} documentos")
    for nome, campos in INDICES.items():
        for campo in campos:
            db[nome].create_index(campo)
    print("Índices criados.")
    return db


def main():
    ap = argparse.ArgumentParser(description="Migra o banco Steam do PostgreSQL para o MongoDB.")
    ap.add_argument("--pg", default=os.getenv("PG_DSN", "dbname=steam"), help="DSN do PostgreSQL")
    ap.add_argument("--mongo", default=os.getenv("MONGO_URI", "mongodb://localhost:27017"))
    ap.add_argument("--db", default=os.getenv("MONGO_DB", "steam"), help="nome do banco no MongoDB")
    ap.add_argument("--dry-run", action="store_true", help="transforma e valida, sem gravar")
    args = ap.parse_args()

    import psycopg2
    conn = psycopg2.connect(args.pg)
    try:
        dados = extrair(conn)
    finally:
        conn.close()

    colecoes = transformar(dados)
    print("Conferência de contagens:")
    problemas = conferir_contagens(dados, colecoes)
    problemas += conferir_referencias(colecoes)
    avisar_qualidade(colecoes)

    if args.dry_run:
        print("\n--dry-run: nada foi gravado no MongoDB.")
    else:
        print("\nCarregando no MongoDB:")
        carregar(colecoes, args.mongo, args.db)

    if problemas:
        print(f"\nConcluído com pendências: {problemas}")
        return 1
    print("\nConcluído sem pendências.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
