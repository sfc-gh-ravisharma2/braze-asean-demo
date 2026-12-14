import streamlit as st
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
from utils.snowflake_conn import run_query

st.set_page_config(page_title="Customer 360", layout="wide")

st.markdown("""
<style>
    .customer-card {
        background: #FFFFFF;
        border: 1px solid #E0E0E0;
        border-radius: 10px;
        padding: 1.5rem;
        box-shadow: 0 2px 8px rgba(0,0,0,0.06);
    }
    .churn-high { color: #D32F2F; font-weight: 700; }
    .churn-med { color: #F57C00; font-weight: 700; }
    .churn-low { color: #388E3C; font-weight: 700; }
    .tier-badge {
        display: inline-block;
        padding: 0.15rem 0.6rem;
        border-radius: 12px;
        font-size: 0.8rem;
        font-weight: 600;
    }
    .tier-platinum { background: #E8EAF6; color: #283593; }
    .tier-gold { background: #FFF8E1; color: #F57F17; }
    .tier-silver { background: #F5F5F5; color: #616161; }
    .tier-bronze { background: #EFEBE9; color: #795548; }
</style>
""", unsafe_allow_html=True)

st.markdown("## Step 1: Unified Customer 360")
st.caption("Braze + POS + CRM + Web + App merged via Dynamic Table — auto-refreshes every hour, zero ETL")

col_f1, col_f2, col_f3 = st.columns(3)
with col_f1:
    country = st.selectbox("Country", ["All", "SG", "MY", "TH", "ID", "PH"])
with col_f2:
    tier = st.selectbox("Loyalty Tier", ["All", "Platinum", "Gold", "Silver", "Bronze"])
with col_f3:
    segment = st.selectbox("AI Segment", ["All", "High-Value-At-Risk", "High-Value-Loyal", "Active-Engaged", "Lapsed", "Dormant", "Growing", "Moderate"])

where_clauses = []
if country != "All":
    where_clauses.append(f"COUNTRY = '{country}'")
if tier != "All":
    where_clauses.append(f"LOYALTY_TIER = '{tier}'")
if segment != "All":
    where_clauses.append(f"CUSTOMER_SEGMENT = '{segment}'")
where_sql = "WHERE " + " AND ".join(where_clauses) if where_clauses else ""

summary = run_query(f"""
    SELECT COUNT(*) AS TOTAL,
        ROUND(AVG(CHURN_SCORE), 3) AS AVG_CHURN,
        ROUND(AVG(PREDICTED_LTV_12M), 0) AS AVG_LTV,
        ROUND(SUM(TOTAL_LIFETIME_SPEND), 0) AS TOTAL_SPEND
    FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES {where_sql}
""")

if not summary.empty:
    c1, c2, c3, c4 = st.columns(4)
    c1.metric("Customers", f"{int(summary.iloc[0]['TOTAL']):,}")
    c2.metric("Avg Churn Risk", f"{summary.iloc[0]['AVG_CHURN']:.1%}")
    c3.metric("Avg Predicted LTV", f"${int(summary.iloc[0]['AVG_LTV']):,}")
    c4.metric("Total Lifetime Spend", f"${int(summary.iloc[0]['TOTAL_SPEND']):,}")

st.markdown("---")

df = run_query(f"""
    SELECT CUSTOMER_ID, FULL_NAME, COUNTRY, LOYALTY_TIER, CUSTOMER_SEGMENT,
        CHURN_SCORE, PREDICTED_LTV_12M, LTV_TIER, TOTAL_LIFETIME_SPEND,
        DAYS_SINCE_LAST_PURCHASE, TOTAL_ORDERS, FAVORITE_CATEGORY, NEXT_BEST_ACTION
    FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES
    {where_sql}
    ORDER BY PREDICTED_LTV_12M DESC
    LIMIT 100
""")

st.markdown(f"### Showing {len(df)} customers")
st.dataframe(
    df[['FULL_NAME', 'COUNTRY', 'LOYALTY_TIER', 'CUSTOMER_SEGMENT', 'CHURN_SCORE', 'LTV_TIER', 'PREDICTED_LTV_12M', 'TOTAL_LIFETIME_SPEND']],
    use_container_width=True,
    height=350
)

if not df.empty:
    st.markdown("---")
    st.markdown("### Customer Detail")
    selected = st.selectbox("Select a customer", df['FULL_NAME'].tolist())
    row = df[df['FULL_NAME'] == selected].iloc[0]

    churn_val = float(row['CHURN_SCORE'])
    churn_class = "churn-high" if churn_val >= 0.5 else ("churn-med" if churn_val >= 0.2 else "churn-low")
    tier_class = f"tier-{row['LOYALTY_TIER'].lower()}" if row['LOYALTY_TIER'].lower() in ['platinum', 'gold', 'silver', 'bronze'] else "tier-silver"

    col_a, col_b = st.columns([1, 1])
    with col_a:
        st.markdown(f"""
        <div class="customer-card">
            <h3 style="margin:0">{row['FULL_NAME']}</h3>
            <p style="color:#666; margin:0.3rem 0">{row['COUNTRY']} · <span class="tier-badge {tier_class}">{row['LOYALTY_TIER']}</span> · {row['CUSTOMER_SEGMENT']}</p>
            <p>Favorite: <strong>{row['FAVORITE_CATEGORY']}</strong></p>
        </div>
        """, unsafe_allow_html=True)

    with col_b:
        m1, m2, m3 = st.columns(3)
        m1.metric("Churn Risk", f"{churn_val:.0%}")
        m2.metric("LTV Tier", row['LTV_TIER'])
        m3.metric("Predicted LTV", f"${float(row['PREDICTED_LTV_12M']):,.0f}")

        m4, m5, m6 = st.columns(3)
        m4.metric("Lifetime Spend", f"${float(row['TOTAL_LIFETIME_SPEND']):,.0f}")
        m5.metric("Orders", int(row['TOTAL_ORDERS']))
        m6.metric("Days Inactive", int(row['DAYS_SINCE_LAST_PURCHASE']))

    st.info(f"**Next Best Action:** {row['NEXT_BEST_ACTION']}")
