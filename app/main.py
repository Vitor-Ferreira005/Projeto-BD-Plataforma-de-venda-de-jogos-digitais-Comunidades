
import streamlit as st

from app.connection import fetch_query


st.set_page_config(
    page_title="Plataforma de Jogos",
    page_icon="🎮",
    layout="wide"
)

st.title("🎮 Plataforma de Venda de Jogos Digitais")

st.write("Teste de consulta ao banco de dados Neon.")

if st.button("Consultar jogos"):

    try:
        df = fetch_query("""
            SELECT
                i.id,
                i.titulo,
                i.genero,
                i.preco
            FROM Jogo j
            JOIN Item i ON i.id = j.item_id
            ORDER BY i.titulo;
        """)

        st.success("Consulta executada com sucesso!")

        st.dataframe(
            df,
            use_container_width=True,
            hide_index=True
        )

    except Exception as erro:
        st.error("Erro ao executar a consulta.")
        st.exception(erro)
