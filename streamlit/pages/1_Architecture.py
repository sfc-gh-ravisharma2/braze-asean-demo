import streamlit as st
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
from utils.snowflake_conn import run_query

st.set_page_config(page_title="Architecture", layout="wide")
st.title("Bidirectional Data Loop Architecture")

st.markdown("""
### The Problem Today
Most B2C brands operate with:
- **Batch campaigns** refreshed weekly — stale data, missed moments
- **ETL pipelines** moving data between systems — latency, data drift
- **Siloed insights** — marketing can't see purchase data, analytics can't see engagement

### The Snowflake + Braze Solution
""")

col1, col2 = st.columns(2)

with col1:
    st.markdown("""
    #### Data Flow (Real-Time, No ETL)
    ```
    ┌─────────────┐     Secure Data     ┌──────────────┐
    │   BRAZE     │ ──── Sharing ──────► │  SNOWFLAKE   │
    │  (Engage)   │                      │  (Unify +    │
    │             │ ◄─── CDI Sync ────── │   Enrich)    │
    └─────────────┘                      └──────────────┘
         │                                      │
         │  Campaigns,                          │  Customer 360
         │  Canvas,                             │  Cortex AI Scores
         │  Opens, Clicks                       │  Segments, LTV
         ▼                                      ▼
    ┌─────────────┐                      ┌──────────────┐
    │  CUSTOMER   │                      │  REVENUE     │
    │  EXPERIENCE │                      │  ATTRIBUTION │
    └─────────────┘                      └──────────────┘
    ```
    """)

with col2:
    st.markdown("""
    #### Key Components
    
    | Layer | Technology | Purpose |
    |-------|-----------|---------|
    | Intelligence | Snowflake | Unified Customer 360, no ETL |
    | AI/ML | Cortex AI | Churn, LTV, Next-Best-Action |
    | Activation | Braze CDI | Real-time segment sync |
    | Integration | ADA | Architecture to production in hours |
    | Measurement | Snowflake | Revenue attribution, closed loop |
    
    #### Zero Copy Architecture
    - Braze shares engagement data directly into Snowflake
    - No data movement, no ETL jobs, no stale copies
    - Changes appear in seconds, not hours
    """)

st.markdown("---")
st.markdown("### Data Sources Unified in This Demo")

import pandas as pd
sources = pd.DataFrame({
    "Source": ["Braze Currents", "POS System", "CRM", "Web Analytics", "Mobile App", "Product Catalog", "Reviews"],
    "Data Type": ["Email/Push events", "Transactions", "Profiles + Loyalty", "Clickstream", "App events", "SKUs + Pricing", "Customer feedback"],
    "Volume": ["80K events", "50K transactions", "5K profiles", "100K page views", "40K events", "200 SKUs", "500 reviews"],
    "Integration": ["Secure Data Share", "Snowpipe", "Batch Load", "Streaming", "Streaming", "Reference", "Append"]
})
st.dataframe(sources, use_container_width=True)
