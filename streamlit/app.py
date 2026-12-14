import streamlit as st

st.set_page_config(
    page_title="Snowflake + Braze: Unified Customer Engine",
    page_icon="❄️",
    layout="wide",
    initial_sidebar_state="expanded"
)

st.markdown("""
<style>
    .main-header {
        background: linear-gradient(135deg, #29B5E8 0%, #0D47A1 100%);
        padding: 2rem 2.5rem;
        border-radius: 12px;
        color: white;
        margin-bottom: 1.5rem;
    }
    .main-header h1 { color: white; margin: 0; font-size: 2.2rem; }
    .main-header p { color: #E3F2FD; margin: 0.5rem 0 0 0; font-size: 1.1rem; }
    .kpi-card {
        background: #FFFFFF;
        border: 1px solid #E0E0E0;
        border-radius: 10px;
        padding: 1.2rem;
        text-align: center;
        box-shadow: 0 2px 8px rgba(0,0,0,0.06);
    }
    .kpi-card .kpi-value { font-size: 2rem; font-weight: 700; color: #0D47A1; }
    .kpi-card .kpi-label { font-size: 0.85rem; color: #666; margin-top: 0.3rem; }
    .step-card {
        background: #FAFAFA;
        border-left: 4px solid #29B5E8;
        border-radius: 0 8px 8px 0;
        padding: 1rem 1.2rem;
        margin-bottom: 0.8rem;
    }
    .step-card .step-num { color: #29B5E8; font-weight: 700; font-size: 0.9rem; }
    .step-card .step-title { font-weight: 600; font-size: 1rem; margin: 0.2rem 0; }
    .step-card .step-desc { color: #555; font-size: 0.88rem; }
    .ai-badge {
        display: inline-block;
        background: #E8F5E9;
        color: #2E7D32;
        padding: 0.15rem 0.5rem;
        border-radius: 4px;
        font-size: 0.75rem;
        font-weight: 600;
    }
    .ml-badge {
        display: inline-block;
        background: #FFF3E0;
        color: #E65100;
        padding: 0.15rem 0.5rem;
        border-radius: 4px;
        font-size: 0.75rem;
        font-weight: 600;
    }
</style>
""", unsafe_allow_html=True)

st.markdown("""
<div class="main-header">
    <h1>❄️ The Unified Customer Engine</h1>
    <p>Snowflake + Braze + ADA — ASEAN Luxury Retail Demo</p>
</div>
""", unsafe_allow_html=True)

col1, col2, col3, col4, col5 = st.columns(5)
with col1:
    st.markdown('<div class="kpi-card"><div class="kpi-value">5,000</div><div class="kpi-label">Unified Customers</div></div>', unsafe_allow_html=True)
with col2:
    st.markdown('<div class="kpi-card"><div class="kpi-value">8</div><div class="kpi-label">Data Sources</div></div>', unsafe_allow_html=True)
with col3:
    st.markdown('<div class="kpi-card"><div class="kpi-value">2</div><div class="kpi-label"><span class="ml-badge">ML Models</span> Trained</div></div>', unsafe_allow_html=True)
with col4:
    st.markdown('<div class="kpi-card"><div class="kpi-value">50</div><div class="kpi-label"><span class="ai-badge">LLM</span> AI Recommendations</div></div>', unsafe_allow_html=True)
with col5:
    st.markdown('<div class="kpi-card"><div class="kpi-value">4,795</div><div class="kpi-label">CDI Records Ready</div></div>', unsafe_allow_html=True)

st.markdown("")

st.markdown("### Demo Flow")

steps = [
    ("Step 1", "Unify", "Braze data flows in via **Secure Data Sharing**; merges with POS, CRM, Web, App into a **Dynamic Table** — true Customer 360, zero ETL", "Secure Data Sharing • Dynamic Tables"),
    ("Step 2", "Enrich with AI", "**Snowflake ML Classification** predicts churn & LTV tier. **Cortex AI** generates personalized recommendations. **Semantic View** enables plain-English queries.", "ML Classification • AI_COMPLETE • SENTIMENT • Cortex Analyst"),
    ("Step 3", "Activate", "Two zero-copy paths back to Braze: **CDI Table Sync** for triggers & attributes + **Connected Sources** for dynamic segmentation directly from Snowflake.", "CDI Sync • Connected Sources • Zero-Copy"),
    ("Step 4", "Close the Loop", "Campaign revenue flows back. Measure **actual dollars**, not open rates. Real-time triggered campaigns consistently outperform batch.", "Revenue Attribution • Campaign Analytics"),
]

for num, title, desc, tech in steps:
    st.markdown(f"""
    <div class="step-card">
        <span class="step-num">{num}</span>
        <div class="step-title">{title}</div>
        <div class="step-desc">{desc}</div>
        <div style="margin-top: 0.4rem; font-size: 0.78rem; color: #999;">{tech}</div>
    </div>
    """, unsafe_allow_html=True)

st.markdown("---")
col_l, col_r = st.columns(2)
with col_l:
    st.markdown("##### Snowflake Capabilities Showcased")
    st.markdown("""
    - Secure Data Sharing (Braze → Snowflake)
    - Dynamic Tables (auto-refresh Customer 360)
    - **ML Classification** (churn + LTV models)
    - Cortex AI Functions (SENTIMENT, AI_COMPLETE)
    - Cortex Analyst (Semantic View, NL-to-SQL)
    - Cortex Search (product review search)
    - CDI + Connected Sources (bidirectional)
    """)
with col_r:
    st.markdown("##### ASEAN Brands Represented")
    st.markdown("""
    - 🇸🇬 The Hour Glass — Luxury Watches
    - 🇸🇬 Secretlab — Gaming Furniture
    - 🇲🇾 Coffee Bean — F&B Chain
    - 🇸🇬 SharkNinja — Home Appliances
    - 🇸🇬 JCDecaux — OOH Advertising
    - 🇸🇬 Flo Energy — Utilities
    """)

st.sidebar.markdown("### The New Retail Standard")
st.sidebar.markdown("**May 20, 2026** | 3:00 - 5:30 PM")
st.sidebar.markdown("Snowflake Office, Sentosa")
st.sidebar.markdown("---")
st.sidebar.markdown("**Partners:** Snowflake + Braze + ADA")
