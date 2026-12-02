
import os
from pathlib import Path

import psycopg2
import pandas as pd
import streamlit as st
from dotenv import load_dotenv


# Localiza a raiz do projeto
ROOT_DIR = Path(__file__).resolve().parent.parent

# Carrega as variáveis do arquivo .env
load_dotenv(ROOT_DIR / ".env")


def get_database_url():
    """
    Obtém a URL do banco de dados.

    Primeiro procura no ambiente local (.env).
    Caso não encontre, procura nas Secrets do Streamlit Cloud.
    """

    database_url = os.getenv("DATABASE_URL")

    if database_url:
        return database_url

    try:
        return st.secrets["DATABASE_URL"]
    except Exception:
        raise ValueError(
            "DATABASE_URL não foi configurada. "
            "Configure o arquivo .env ou as Secrets do Streamlit."
        )


def get_connection():
    """
    Estabelece e retorna uma conexão com o PostgreSQL.
    """

    database_url = get_database_url()

    return psycopg2.connect(
        database_url,
        connect_timeout=10
    )


def fetch_query(query, params=None):
    """
    Executa uma consulta SQL de leitura (SELECT)
    e retorna os resultados em um DataFrame do Pandas.
    """

    conn = get_connection()

    try:
        with conn.cursor() as cursor:
            cursor.execute(query, params)

            columns = [description[0] for description in cursor.description]
            rows = cursor.fetchall()

        return pd.DataFrame(rows, columns=columns)

    finally:
        conn.close()
