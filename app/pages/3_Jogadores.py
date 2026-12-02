
import streamlit as st
import plotly.express as px

from app.connection import fetch_query


st.set_page_config(
    page_title="Jogadores",
    page_icon="👥",
    layout="wide"
)

st.title("👥 Jogadores")
st.write("Análise das bibliotecas e da atividade dos jogadores.")

st.divider()


# --------------------------------------------------
# 1. BIBLIOTECAS E ATIVIDADE DOS JOGADORES
# --------------------------------------------------

df_jogadores = fetch_query("""
    SELECT
        j.id AS jogador_id,
        j.nickname,
        COUNT(b.item_id) AS total_itens_biblioteca,

        COUNT(DISTINCT b.item_id) FILTER (
            WHERE EXISTS (
                SELECT 1
                FROM Jogo jo
                WHERE jo.item_id = b.item_id
            )
        ) AS total_jogos,

        COUNT(DISTINCT b.item_id) FILTER (
            WHERE EXISTS (
                SELECT 1
                FROM DLC dlc
                WHERE dlc.item_id = b.item_id
            )
        ) AS total_dlcs,

        COALESCE(SUM(b.tempojogo), 0) AS tempo_total

    FROM Jogador j
    LEFT JOIN Biblioteca b ON b.nick_id = j.id

    GROUP BY j.id, j.nickname
    ORDER BY tempo_total DESC;
""")


# --------------------------------------------------
# 2. INDICADORES GERAIS
# --------------------------------------------------

total_jogadores = len(df_jogadores)

total_itens = df_jogadores["total_itens_biblioteca"].sum()

total_jogos = df_jogadores["total_jogos"].sum()

total_dlcs = df_jogadores["total_dlcs"].sum()

tempo_total = df_jogadores["tempo_total"].sum()

tempo_medio = (
    df_jogadores["tempo_total"].mean()
    if total_jogadores > 0
    else 0
)

st.subheader("Indicadores dos jogadores")

col1, col2, col3, col4 = st.columns(4)

col1.metric("Jogadores", total_jogadores)
col2.metric("Itens nas bibliotecas", int(total_itens))
col3.metric("Jogos registrados", int(total_jogos))
col4.metric("DLCs registrados", int(total_dlcs))

st.divider()


# --------------------------------------------------
# 3. TEMPO DE UTILIZAÇÃO
# --------------------------------------------------

st.subheader("Atividade dos jogadores")

col1, col2 = st.columns(2)

with col1:
    st.metric(
        "Tempo total registrado",
        f"{tempo_total:,.0f} horas".replace(",", ".")
    )

with col2:
    st.metric(
        "Tempo médio por jogador",
        f"{tempo_medio:,.2f} horas".replace(",", ".")
    )


# --------------------------------------------------
# 4. GRÁFICO DE TEMPO POR JOGADOR
# --------------------------------------------------

st.subheader("Tempo de utilização por jogador")

df_grafico = df_jogadores.sort_values(
    "tempo_total",
    ascending=True
)

grafico_tempo = px.bar(
    df_grafico,
    x="tempo_total",
    y="nickname",
    orientation="h",
    title="Tempo total registrado por jogador",
    labels={
        "nickname": "Jogador",
        "tempo_total": "Tempo total (horas)"
    },
    text="tempo_total"
)

st.plotly_chart(
    grafico_tempo,
    use_container_width=True
)

st.divider()


# --------------------------------------------------
# 5. COMPOSIÇÃO DAS BIBLIOTECAS
# --------------------------------------------------

st.subheader("Composição das bibliotecas")

df_composicao = df_jogadores[
    ["nickname", "total_jogos", "total_dlcs"]
].copy()

df_composicao = df_composicao.melt(
    id_vars="nickname",
    value_vars=["total_jogos", "total_dlcs"],
    var_name="tipo",
    value_name="quantidade"
)

df_composicao["tipo"] = df_composicao["tipo"].map({
    "total_jogos": "Jogos",
    "total_dlcs": "DLCs"
})

grafico_bibliotecas = px.bar(
    df_composicao,
    x="nickname",
    y="quantidade",
    color="tipo",
    barmode="stack",
    title="Jogos e DLCs por jogador",
    labels={
        "nickname": "Jogador",
        "quantidade": "Quantidade",
        "tipo": "Tipo de item"
    }
)

st.plotly_chart(
    grafico_bibliotecas,
    use_container_width=True
)

st.divider()


# --------------------------------------------------
# 6. TABELA DETALHADA
# --------------------------------------------------

st.subheader("Detalhamento das bibliotecas")

st.dataframe(
    df_jogadores,
    use_container_width=True,
    hide_index=True
)
