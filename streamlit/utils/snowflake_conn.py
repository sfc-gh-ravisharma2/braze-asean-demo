import os
import streamlit as st
import pandas as pd

_sis_session = None

def _get_sis_session():
    global _sis_session
    if _sis_session is None:
        from snowflake.snowpark.context import get_active_session
        _sis_session = get_active_session()
    return _sis_session

def _is_running_in_sis():
    try:
        _get_sis_session()
        return True
    except Exception:
        return False

@st.cache_resource
def get_connection():
    if _is_running_in_sis():
        return _get_sis_session()
    else:
        import snowflake.connector
        conn = snowflake.connector.connect(
            connection_name=os.getenv("SNOWFLAKE_CONNECTION_NAME") or "RSHARMA_AWS1",
            database="BRAZE_ASEAN_DEMO",
            warehouse="COMPUTE_WH"
        )
        return conn

def run_query(query):
    if _is_running_in_sis():
        session = _get_sis_session()
        return session.sql(query).to_pandas()
    else:
        conn = get_connection()
        cur = conn.cursor()
        cur.execute(query)
        columns = [desc[0] for desc in cur.description]
        data = cur.fetchall()
        return pd.DataFrame(data, columns=columns)
