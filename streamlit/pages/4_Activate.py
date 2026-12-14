import streamlit as st
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
from utils.snowflake_conn import run_query

st.set_page_config(page_title="Activate", layout="wide")

st.markdown("## Step 3: Activate — Snowflake to Braze")
st.caption("Two zero-copy paths: CDI Table Sync for triggers & attributes + Connected Sources for dynamic segmentation")

tab1, tab2, tab3, tab4 = st.tabs(["CDI Table Sync", "Trigger Events", "Connected Sources (Zero-Copy)", "Segment Builder"])

with tab1:
    st.markdown("#### CDI Sync Status")
    st.markdown("Tables formatted for Braze Cloud Data Ingestion — ready to sync")

    summary_df = run_query("SELECT * FROM BRAZE_ASEAN_DEMO.ACTIVATION.CDI_SYNC_SUMMARY")
    if not summary_df.empty:
        cols = st.columns(len(summary_df))
        for i, row in summary_df.iterrows():
            with cols[i]:
                st.metric(row['SYNC_TYPE'], f"{int(row['RECORDS_READY']):,}")
                st.caption(row['DESCRIPTION'])

    st.markdown("---")
    st.markdown("#### CDI User Attributes Preview")
    st.caption("EXTERNAL_ID + enriched ML scores — Braze syncs these as user profile attributes")

    attrs_df = run_query("""
        SELECT EXTERNAL_ID, churn_score, predicted_ltv, purchase_propensity,
            ai_segment, top_category, days_inactive, next_best_action
        FROM BRAZE_ASEAN_DEMO.ACTIVATION.CDI_USER_ATTRIBUTES
        WHERE churn_score >= 0.5
        ORDER BY predicted_ltv DESC LIMIT 20
    """)
    st.dataframe(attrs_df, use_container_width=True)

with tab2:
    st.markdown("#### Real-Time Trigger Events")
    st.caption("Custom events fired in Braze when ML churn scores cross thresholds")

    event_counts = run_query("""
        SELECT EVENT_NAME, COUNT(*) AS EVENT_COUNT
        FROM BRAZE_ASEAN_DEMO.ACTIVATION.CDI_TRIGGER_EVENTS
        GROUP BY EVENT_NAME ORDER BY EVENT_COUNT DESC
    """)
    st.bar_chart(event_counts.set_index('EVENT_NAME')['EVENT_COUNT'])

    events_df = run_query("""
        SELECT EXTERNAL_ID, EVENT_NAME, EVENT_PROPERTIES, TRIGGERED_AT
        FROM BRAZE_ASEAN_DEMO.ACTIVATION.CDI_TRIGGER_EVENTS
        ORDER BY TRIGGERED_AT DESC LIMIT 15
    """)
    st.dataframe(events_df, use_container_width=True)

with tab3:
    st.markdown("#### Connected Sources — Zero-Copy Segmentation")
    st.markdown("""
    > **Braze queries Snowflake directly to build segments. Zero data copied. Zero data points consumed.**
    >
    > In Braze, you write SQL in a CDI Segment Extension. It runs against YOUR warehouse, builds the audience, and targets them.
    """)

    catalog_df = run_query("SELECT * FROM BRAZE_ASEAN_DEMO.ACTIVATION.CDI_CONNECTED_SOURCE_CATALOG")
    if not catalog_df.empty:
        for _, row in catalog_df.iterrows():
            col_l, col_r = st.columns([3, 1])
            with col_l:
                st.markdown(f"**{row['SEGMENT_VIEW']}**")
                st.caption(f"{row['DESCRIPTION']} — *{row['USE_CASE']}*")
            with col_r:
                st.metric("Audience Size", f"{int(row['CURRENT_SIZE']):,}")
            st.markdown("---")

    st.markdown("#### CDI Table Sync vs Connected Sources")
    st.markdown("""
    | | **CDI Table Sync** | **Connected Sources** |
    |---|---|---|
    | Data copied? | Yes — into Braze | **Zero copy** |
    | Data points? | Consumed | **Zero** |
    | Best for | Personalization, triggered events | Dynamic segmentation |
    | Latency | Scheduled sync | On-demand query |
    | Storage cost | Braze storage | **None** |
    """)

with tab4:
    st.markdown("#### Segment Builder")
    st.caption("Build a target audience and preview before pushing to Braze")

    churn_threshold = st.slider("Minimum ML Churn Score", 0.0, 1.0, 0.5, 0.05)
    country_sel = st.multiselect("Countries", ["SG", "MY", "TH", "ID", "PH"], default=["SG"])
    tier_sel = st.multiselect("Loyalty Tiers", ["Platinum", "Gold", "Silver", "Bronze"], default=["Platinum", "Gold"])

    if country_sel and tier_sel:
        countries_str = "','".join(country_sel)
        tiers_str = "','".join(tier_sel)

        preview = run_query(f"""
            SELECT COUNT(*) AS SEGMENT_SIZE, ROUND(SUM(PREDICTED_LTV_12M), 0) AS TOTAL_LTV
            FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES
            WHERE CHURN_SCORE >= {churn_threshold}
            AND COUNTRY IN ('{countries_str}')
            AND LOYALTY_TIER IN ('{tiers_str}')
        """)

        if not preview.empty and preview.iloc[0]['SEGMENT_SIZE'] > 0:
            st.success(f"Segment: **{int(preview.iloc[0]['SEGMENT_SIZE']):,}** customers | LTV at stake: **${int(preview.iloc[0]['TOTAL_LTV']):,}**")
            col_a, col_b = st.columns(2)
            with col_a:
                st.button("Push via CDI Table Sync", type="primary")
            with col_b:
                st.button("Create Connected Source View", type="secondary")
        else:
            st.warning("No customers match the current filters.")
    else:
        st.warning("Select at least one country and one tier.")
