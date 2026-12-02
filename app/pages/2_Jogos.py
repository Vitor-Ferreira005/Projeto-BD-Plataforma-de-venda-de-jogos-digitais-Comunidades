
import streamlit as st
import plotly.express as px

from app.connection import fetch_query


st.set_page_config(
    page_title="Jogos",
    page_icon="🎮",
    layout="wide"
)

st.title("🎮 Jogos")
st.write("Análise dos jogos disponíveis na plataforma.")

st.divider()


# --------------------------------------------------
# 1. JOGOS, DISTRIBUIDORAS E TEMPO DE JOGO
# --------------------------------------------------

df_jogos = fetch_query("""
    SELECT
        i.id AS jogo_id,
        i.titulo AS jogo,
        d.nomeDistribuidor AS distribuidora,
        COUNT(DISTINCT b.nick_id) AS total_jogadores,
        ROUND(AVG(b.tempojogo)::numeric, 2) AS tempo_medio_horas
    FROM Jogo j
    JOIN Item i ON i.id = j.item_id
    LEFT JOIN Distribuidor d ON d.id = i.distribuidor_id
    LEFT JOIN Biblioteca b ON b.item_id = j.item_id
    GROUP BY i.id, i.titulo, d.nomeDistribuidor
    ORDER BY total_jogadores DESC, i.titulo;
""")

st.subheader("Catálogo de jogos")

st.dataframe(
    df_jogos,
    use_container_width=True,
    hide_index=True
)


st.divider()


# --------------------------------------------------
# 2. DISTRIBUIÇÃO POR GÊNERO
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

st.subheader("Análise por gênero")

col1, col2 = st.columns(2)

with col1:

    grafico_generos = px.pie(
        df_generos,
        names="genero",
        values="total_jogos",
        title="Quantidade de jogos por gênero",
        hole=0.4
    )

    st.plotly_chart(
        grafico_generos,
        use_container_width=True
    )

with col2:

    grafico_precos_genero = px.bar(
        df_generos,
        x="genero",
        y="preco_medio",
        title="Preço médio por gênero",
        labels={
            "genero": "Gênero",
            "preco_medio": "Preço médio (R$)"
        },
        text="preco_medio"
    )

    st.plotly_chart(
        grafico_precos_genero,
        use_container_width=True
    )

st.dataframe(
    df_generos,
    use_container_width=True,
    hide_index=True
)


st.divider()


# --------------------------------------------------
# 3. JOGOS POR DISTRIBUIDORA
# --------------------------------------------------

df_distribuidoras = fetch_query("""
    SELECT
        d.id AS distribuidora_id,
        d.nomeDistribuidor AS distribuidora,
        COUNT(j.item_id) AS total_jogos,
        ROUND(AVG(i.preco)::numeric, 2) AS preco_medio,
        ROUND(AVG(i.desconto)::numeric, 2) AS desconto_medio
    FROM Distribuidor d
    JOIN Item i ON i.distribuidor_id = d.id
    JOIN Jogo j ON j.item_id = i.id
    GROUP BY d.id, d.nomeDistribuidor
    ORDER BY total_jogos DESC, d.nomeDistribuidor;
""")

st.subheader("Jogos por distribuidora")

grafico_distribuidoras = px.bar(
    df_distribuidoras,
    x="distribuidora",
    y="total_jogos",
    title="Quantidade de jogos por distribuidora",
    labels={
        "distribuidora": "Distribuidora",
        "total_jogos": "Quantidade de jogos"
    },
    text="total_jogos"
)

grafico_distribuidoras.update_layout(
    xaxis_tickangle=-35
)

st.plotly_chart(
    grafico_distribuidoras,
    use_container_width=True
)

st.dataframe(
    df_distribuidoras,
    use_container_width=True,
    hide_index=True
)


st.divider()


# --------------------------------------------------
# 4. POPULARIDADE DOS JOGOS
# --------------------------------------------------

df_popularidade = fetch_query("""
    SELECT
        i.titulo AS jogo,
        COUNT(DISTINCT b.nick_id) AS total_jogadores,
        COALESCE(SUM(b.tempojogo), 0) AS horas_totais,
        ROUND(AVG(b.tempojogo)::numeric, 2) AS horas_medias,
        MAX(b.tempojogo) AS maior_tempo_individual
    FROM Jogo j
    JOIN Item i ON i.id = j.item_id
    LEFT JOIN Biblioteca b ON b.item_id = j.item_id
    GROUP BY i.id, i.titulo
    ORDER BY horas_totais DESC, i.titulo;
""")

st.subheader("Popularidade dos jogos")

grafico_popularidade = px.bar(
    df_popularidade.sort_values(
        "horas_totais",
        ascending=True
    ),
    x="horas_totais",
    y="jogo",
    orientation="h",
    title="Jogos com maior tempo total de utilização",
    labels={
        "jogo": "Jogo",
        "horas_totais": "Horas totais"
    },
    text="horas_totais"
)

st.plotly_chart(
    grafico_popularidade,
    use_container_width=True
)

st.dataframe(
    df_popularidade,
    use_container_width=True,
    hide_index=True
)
