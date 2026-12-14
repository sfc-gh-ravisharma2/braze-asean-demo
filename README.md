# Braze ASEAN Event Demo — The Unified Customer Engine

## Event Details
- **Title**: The New Retail Standard: From AI Intelligence to AI Activation
- **Date**: May 20, 2026 | 3:00 PM – 5:30 PM
- **Location**: Snowflake Office, Sentosa
- **Partners**: Snowflake + Braze + ADA

## Quick Start (Reproduce the Demo)

### Prerequisites
- Snowflake account with Cortex AI enabled
- Warehouse: COMPUTE_WH (or adjust in scripts)

### Setup (run in order)
```sql
-- Execute each file in sequence in a Snowflake worksheet
-- File 00: Database & schemas
-- File 01: Braze simulated data
-- File 02: First-party data (POS, CRM, Web, App)
-- File 03: Customer 360 dynamic table
-- File 04: Cortex AI enrichment
-- File 05: Semantic view + Cortex Search
-- File 06: CDI activation tables
-- File 07: Revenue attribution
```

Or run them all at once using SnowSQL:
```bash
snowsql -f sql/00_setup.sql
snowsql -f sql/01_raw_braze_events.sql
snowsql -f sql/02_raw_first_party.sql
snowsql -f sql/03_unified_customer_360.sql
snowsql -f sql/04_cortex_ai_enrichment.sql
snowsql -f sql/05_semantic_view.sql
snowsql -f sql/06_activation_cdi.sql
snowsql -f sql/07_revenue_attribution.sql
```

### Deploy Streamlit App
1. Upload `streamlit/` folder to Snowflake stage
2. Create Streamlit app in Snowsight pointing to `app.py`
3. Or run locally: `streamlit run streamlit/app.py`

### Snowflake Intelligence Agent (Manual)
See `docs/SI_AGENT_SETUP.md` for step-by-step instructions.

## Database Structure

```
BRAZE_ASEAN_DEMO
├── RAW (simulated Braze data share + first-party)
│   ├── BRAZE_USERS (5,000)
│   ├── BRAZE_EMAIL_EVENTS (50,000)
│   ├── BRAZE_PUSH_EVENTS (30,000)
│   ├── BRAZE_CANVAS_EVENTS (20,000)
│   ├── BRAZE_CAMPAIGN_METADATA (10)
│   ├── POS_TRANSACTIONS (50,000)
│   ├── CRM_PROFILES (5,000)
│   ├── WEB_CLICKSTREAM (100,000)
│   ├── APP_EVENTS (40,000)
│   ├── PRODUCT_CATALOG (200)
│   └── PRODUCT_REVIEWS (500)
├── UNIFIED
│   └── CUSTOMER_360 (Dynamic Table, 5,000)
├── ENRICHED
│   ├── CUSTOMER_SCORES (5,000)
│   ├── AI_CUSTOMER_INSIGHTS (50)
│   └── REVIEW_SENTIMENT (500)
├── ACTIVATION
│   ├── CDI_USER_ATTRIBUTES (~4,800)
│   ├── CDI_TRIGGER_EVENTS (~2,600)
│   └── CDI_CAMPAIGN_AUDIENCES (~640)
└── ANALYTICS
    ├── CAMPAIGN_REVENUE_ATTRIBUTION (10)
    ├── CAMPAIGN_TYPE_COMPARISON (view)
    ├── MARKETING_INTELLIGENCE_VIEW (semantic view)
    └── REVIEW_SEARCH (Cortex Search service)
```

## Cleanup
```sql
DROP DATABASE IF EXISTS BRAZE_ASEAN_DEMO;
```
