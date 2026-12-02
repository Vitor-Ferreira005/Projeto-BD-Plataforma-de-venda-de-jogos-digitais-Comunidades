
import streamlit as st
import plotly.express as px

from app.connection import fetch_query


st.set_page_config(
    page_title="Comunidades",
    page_icon="💬",
    layout="wide"
)

st.title("💬 Comunidades")
st.write("Análise da atividade e participação nas comunidades.")

st.divider()


# --------------------------------------------------
# 1. CONSULTA DE ATIVIDADE DAS COMUNIDADES
# --------------------------------------------------

df_comunidades = fetch_query("""
    SELECT
        c.id AS comunidade_id,
        c.nomecomunidade AS comunidade,
        i.titulo AS jogo,
        COUNT(p.id) AS total_postagens,
        COUNT(DISTINCT p.nick_id) AS jogadores_ativos,
        MAX(p.datapublicacao) AS postagem_mais_recente

    FROM Comunidade c

    JOIN Jogo j ON j.item_id = c.jogo_id
    JOIN Item i ON i.id = j.item_id

    LEFT JOIN Postagem p ON p.comunidade_id = c.id

    GROUP BY c.id, c.nomecomunidade, i.titulo

    ORDER BY total_postagens DESC, c.nomecomunidade;
""")


# --------------------------------------------------
# 2. INDICADORES GERAIS
# --------------------------------------------------

total_comunidades = len(df_comunidades)

total_postagens = int(
    df_comunidades["total_postagens"].sum()
)

comunidades_ativas = int(
    (df_comunidades["total_postagens"] > 0).sum()
)

comunidades_sem_postagens = (
    total_comunidades - comunidades_ativas
)

st.subheader("Indicadores das comunidades")

col1, col2, col3, col4 = st.columns(4)

col1.metric(
    "Comunidades",
    total_comunidades
)

col2.metric(
    "Total de postagens",
    total_postagens
)

col3.metric(
    "Com postagens",
    comunidades_ativas
)

col4.metric(
    "Sem postagens",
    comunidades_sem_postagens
)


st.divider()


# --------------------------------------------------
# 3. POSTAGENS POR COMUNIDADE
# --------------------------------------------------

st.subheader("Atividade das comunidades")

df_grafico = df_comunidades.sort_values(
    "total_postagens",
    ascending=True
)

grafico_postagens = px.bar(
    df_grafico,
    x="total_postagens",
    y="comunidade",
    orientation="h",
    title="Quantidade de postagens por comunidade",
    labels={
        "comunidade": "Comunidade",
        "total_postagens": "Total de postagens"
    },
    text="total_postagens"
)

st.plotly_chart(
    grafico_postagens,
    use_container_width=True
)


st.divider()


# --------------------------------------------------
# 4. JOGADORES PARTICIPANTES
# --------------------------------------------------

st.subheader("Participação dos jogadores")

grafico_jogadores = px.bar(
    df_comunidades.sort_values(
        "jogadores_ativos",
        ascending=True
    ),
    x="jogadores_ativos",
    y="comunidade",
    orientation="h",
    title="Quantidade de jogadores participantes por comunidade",
    labels={
        "comunidade": "Comunidade",
        "jogadores_ativos": "Jogadores participantes"
    },
    text="jogadores_ativos"
)

st.plotly_chart(
    grafico_jogadores,
    use_container_width=True
)


st.divider()


# --------------------------------------------------
# 5. DETALHAMENTO DAS COMUNIDADES
# --------------------------------------------------

st.subheader("Detalhamento das comunidades")

st.dataframe(
    df_comunidades,
    use_container_width=True,
    hide_index=True
)


st.divider()


# --------------------------------------------------
# 6. COMUNIDADES SEM POSTAGENS
# --------------------------------------------------

st.subheader("Comunidades sem postagens")

df_sem_postagens = df_comunidades[
    df_comunidades["total_postagens"] == 0
]

if not df_sem_postagens.empty:

    st.info(
        f"Existem {len(df_sem_postagens)} comunidades "
        "que ainda não possuem postagens."
    )

    st.dataframe(
        df_sem_postagens[
            ["comunidade", "jogo"]
        ],
        use_container_width=True,
        hide_index=True
    )

else:

    st.success(
        "Todas as comunidades possuem pelo menos uma postagem."
    )
