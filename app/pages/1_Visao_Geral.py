
import streamlit as st
import plotly.express as px

from app.connection import fetch_query


st.set_page_config(
    page_title="Visão Geral",
    page_icon="📊",
    layout="wide"
)

st.title("📊 Visão Geral")
st.write("Indicadores gerais da plataforma de jogos digitais.")

st.divider()


# --------------------------------------------------
# 1. INDICADORES GERAIS
# --------------------------------------------------

df_indicadores = fetch_query("""
    SELECT
        (SELECT COUNT(*) FROM Jogador) AS total_jogadores,
        (SELECT COUNT(*) FROM Jogo) AS total_jogos,
        (SELECT COUNT(*) FROM DLC) AS total_dlcs,
        (SELECT COUNT(*) FROM Distribuidor) AS total_distribuidoras,
        (SELECT COUNT(*) FROM Item) AS total_itens;
""")

dados = df_indicadores.iloc[0]

st.subheader("Indicadores da plataforma")

col1, col2, col3, col4, col5 = st.columns(5)

col1.metric("Jogadores", dados["total_jogadores"])
col2.metric("Jogos", dados["total_jogos"])
col3.metric("DLCs", dados["total_dlcs"])
col4.metric("Distribuidoras", dados["total_distribuidoras"])
col5.metric("Itens", dados["total_itens"])


st.divider()


# --------------------------------------------------
# 2. ESTATÍSTICAS DE PREÇOS E DESCONTOS
# --------------------------------------------------

df_precos = fetch_query("""
    SELECT
        COUNT(*) AS total_itens,
        COUNT(preco) AS itens_com_preco,
        ROUND(MIN(preco)::numeric, 2) AS menor_preco,
        ROUND(MAX(preco)::numeric, 2) AS maior_preco,
        ROUND(AVG(preco)::numeric, 2) AS preco_medio,
        ROUND(AVG(
            preco * (1 - COALESCE(desconto, 0) / 100.0)
        )::numeric, 2) AS preco_medio_com_desconto,
        ROUND(AVG(COALESCE(desconto, 0))::numeric, 2) AS desconto_medio
    FROM Item;
""")

precos = df_precos.iloc[0]

st.subheader("Estatísticas de preços")

col1, col2, col3, col4 = st.columns(4)

col1.metric(
    "Preço médio",
    f"R$ {precos['preco_medio']:.2f}"
)

col2.metric(
    "Preço médio com desconto",
    f"R$ {precos['preco_medio_com_desconto']:.2f}"
)

col3.metric(
    "Maior preço",
    f"R$ {precos['maior_preco']:.2f}"
)

col4.metric(
    "Desconto médio",
    f"{precos['desconto_medio']:.2f}%"
)


st.divider()


# --------------------------------------------------
# 3. DISTRIBUIÇÃO DE JOGOS POR GÊNERO
# --------------------------------------------------

df_generos = fetch_query("""
    SELECT
        i.genero,
        COUNT(j.item_id) AS total_jogos,
        ROUND(AVG(i.preco)::numeric, 2) AS preco_medio,
        ROUND(AVG(i.desconto)::numeric, 2) AS desconto_medio
    FROM Jogo j
    JOIN Item i ON i.id = j.item_id
    GROUP BY i.genero
    ORDER BY total_jogos DESC, i.genero;
""")

st.subheader("Distribuição de jogos por gênero")

col1, col2 = st.columns(2)

with col1:

    grafico_generos = px.pie(
        df_generos,
        names="genero",
        values="total_jogos",
        title="Proporção de jogos por gênero",
        hole=0.4
    )

    st.plotly_chart(
        grafico_generos,
        use_container_width=True
    )

with col2:

    grafico_quantidade = px.bar(
        df_generos,
        x="genero",
        y="total_jogos",
        title="Quantidade de jogos por gênero",
        labels={
            "genero": "Gênero",
            "total_jogos": "Quantidade de jogos"
        },
        text="total_jogos"
    )

    st.plotly_chart(
        grafico_quantidade,
        use_container_width=True
    )


st.subheader("Dados detalhados por gênero")

st.dataframe(
    df_generos,
    use_container_width=True,
    hide_index=True
)
