import streamlit as st
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
from utils.snowflake_conn import run_query

st.set_page_config(page_title="Revenue Impact", layout="wide")

st.markdown("## Step 4: Close the Loop — Revenue Attribution")
st.caption("Measure actual revenue impact, not just open rates")

rev_df = run_query("""
    SELECT * FROM BRAZE_ASEAN_DEMO.ANALYTICS.CAMPAIGN_REVENUE_ATTRIBUTION
    ORDER BY ATTRIBUTED_REVENUE DESC
""")

if not rev_df.empty:
    total_revenue = rev_df['ATTRIBUTED_REVENUE'].sum()
    total_conversions = rev_df['CONVERSIONS'].sum()
    avg_open_rate = rev_df['OPEN_RATE'].mean()
    top_campaign = rev_df.iloc[0]['CAMPAIGN_NAME']

    c1, c2, c3, c4 = st.columns(4)
    c1.metric("Total Attributed Revenue", f"${total_revenue:,.0f}")
    c2.metric("Total Conversions", f"{int(total_conversions):,}")
    c3.metric("Avg Open Rate", f"{avg_open_rate:.1%}")
    c4.metric("Revenue / Conversion", f"${total_revenue/max(total_conversions,1):,.0f}")

    st.markdown("---")
    st.markdown("#### Campaign Performance")
    st.dataframe(
        rev_df[['CAMPAIGN_NAME', 'CHANNEL', 'TOTAL_SENDS', 'TOTAL_CLICKS',
                'CONVERSIONS', 'ATTRIBUTED_REVENUE', 'CAMPAIGN_TYPE']],
        use_container_width=True,
        height=350
    )

    st.markdown("---")
    st.markdown("#### Real-Time Triggered vs. Batch Campaigns")

    type_df = run_query("SELECT * FROM BRAZE_ASEAN_DEMO.ANALYTICS.CAMPAIGN_TYPE_COMPARISON")

    if not type_df.empty:
        col1, col2 = st.columns(2)
        with col1:
            st.dataframe(type_df, use_container_width=True)
        with col2:
            st.bar_chart(type_df.set_index('CAMPAIGN_TYPE')['TOTAL_REVENUE'])

    st.markdown("---")
    st.success(f"""
    **Key Insight:** Real-time propensity-triggered campaigns consistently outperform batch sends.

    Top performer: **{top_campaign}** — ${rev_df.iloc[0]['ATTRIBUTED_REVENUE']:,.0f} attributed revenue.

    When Snowflake ML detects a churn score change, CDI pushes that signal to Braze in real-time.
    Canvas fires immediately. The result: **higher conversion, lower unsubscribe, measurable revenue lift.**
    """)
