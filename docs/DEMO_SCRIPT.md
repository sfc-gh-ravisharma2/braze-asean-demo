# Demo Script — The Unified Customer Engine

## 4:15 PM — LIVE DEMO (20 minutes)

---

## STEP 1: Unify (3 min)
**Narrative**: "Braze engagement data flows into Snowflake via Secure Data Sharing. No ETL, no copies. It merges with your POS, CRM, web, and mobile data — creating a true Customer 360 in real-time."

**Show**:
1. Open Snowsight → BRAZE_ASEAN_DEMO.RAW → show Braze tables
2. "These tables appear automatically via Secure Data Sharing. Zero data movement."
3. Navigate to UNIFIED.CUSTOMER_360 → "This dynamic table auto-refreshes every hour. POS + CRM + Braze + Web + App — one unified record per customer."
4. Query: `SELECT * FROM CUSTOMER_360 WHERE COUNTRY = 'SG' AND LOYALTY_TIER = 'Platinum' LIMIT 10`

**Anchor Question**: "How many of you currently wait days or weeks to get your Braze engagement data into your analytics environment?"

---

## STEP 2: Enrich with Cortex AI (5 min)
**Narrative**: "Now watch this. Cortex AI runs churn models, LTV predictions, and next-best-action — directly on the unified data. Marketing asks questions in plain English."

**Show**:
1. Navigate to ENRICHED.CUSTOMER_SCORES → show CHURN_SCORE, PREDICTED_LTV_12M, CUSTOMER_SEGMENT, NEXT_BEST_ACTION columns
2. Query: `SELECT CUSTOMER_SEGMENT, COUNT(*), AVG(CHURN_SCORE), SUM(PREDICTED_LTV_12M) FROM CUSTOMER_SCORES GROUP BY CUSTOMER_SEGMENT`
3. Show AI_CUSTOMER_INSIGHTS → "Mistral Large 2 generated personalized recommendations for each at-risk customer"
4. **Snowflake Intelligence** (if configured): Ask "How many high-value customers in Singapore are at risk of churning?" → get instant answer

**Anchor Question**: "What does it cost you when your best customers leave because you couldn't act fast enough?"

---

## STEP 3: Activate via CDI (7 min)
**Narrative**: "Here's where it gets real. Snowflake and Braze offer TWO zero-copy activation paths. Let me show you both."

### Part A — CDI Table Sync (data flows to Braze)
**Narrative**: "CDI Sync pushes enriched attributes and trigger events back into Braze. When a score changes, Braze Canvas fires immediately."

**Show**:
1. Navigate to ACTIVATION.CDI_USER_ATTRIBUTES → "This table is formatted exactly how Braze CDI expects it. External ID, churn score, LTV, segment — ready to sync."
2. Show CDI_TRIGGER_EVENTS → "When churn score crosses 0.7 for a Platinum customer, this custom event fires in Braze. Canvas picks it up instantly."
3. Show CDI_CAMPAIGN_AUDIENCES → "Pre-built: High-Value Singapore At-Risk, New Customers for Upsell, Lapsed Coffee Buyers"

### Part B — Connected Sources: Zero-Copy Segmentation (Braze queries Snowflake directly)
**Narrative**: "But here's the real game-changer — Connected Sources. Braze doesn't even need a copy of your data. It queries Snowflake DIRECTLY to build segments. Zero data points consumed. Zero storage in Braze. The intelligence stays in your warehouse."

**Show**:
1. Query: `SELECT * FROM BRAZE_ASEAN_DEMO.ACTIVATION.CDI_CONNECTED_SOURCE_CATALOG` → Show 4 pre-built segment views with live counts
2. "These secure views sit in Snowflake. Braze authenticates via key-pair, runs SQL directly against them, and builds audiences — no data ever leaves this account."
3. Click into one: `SELECT * FROM ACTIVATION.CDI_SEGMENT_HIGH_VALUE_AT_RISK WHERE COUNTRY = 'SG' LIMIT 10` → "731 customers Braze can target RIGHT NOW without ingesting a single attribute."
4. Explain the Braze side: "In Braze, you create a CDI Segment Extension, paste SQL, and the segment auto-refreshes. Zero ETL, zero data points, zero storage cost."

**Key comparison to land**:
| | CDI Table Sync | Connected Sources |
|---|---|---|
| Data copied? | Yes — into Braze | Zero copy |
| Data points? | Consumed | Zero |
| Best for | Personalization, triggered events | Dynamic segmentation |
| Latency | Scheduled sync | On-demand query |

5. **Streamlit**: Open segment builder → filter by churn > 0.5, SG, Platinum → "This audience is ready to push to Braze right now — via either path."

**Anchor Question**: "Which path would YOU use? If you need real-time triggers — CDI Table Sync. If you need dynamic audiences that auto-update from your warehouse — Connected Sources. Most brands use BOTH."

---

## STEP 4: Close the Loop (4 min)
**Narrative**: "Campaign performance flows back to Snowflake. Now we can measure actual revenue impact — not just open rates."

**Show**:
1. Query CAMPAIGN_REVENUE_ATTRIBUTION → show attributed revenue by campaign
2. Show CAMPAIGN_TYPE_COMPARISON → "Real-time triggered campaigns consistently outperform batch sends"
3. "The 'New Year Win-Back' campaign — triggered by Cortex detecting churn risk — drove $X in incremental revenue. The 'Christmas Gift Guide' batch send? Y. Same audience, different timing."

**Anchor Question**: "How do you currently prove that a campaign drove revenue? If the answer is 'open rates' — you're leaving money on the table."

---

## 4:30 PM — Transition to Q&A

**Key takeaway to land**: "This entire stack — from raw data to AI scoring to activation to measurement — runs continuously. No ETL jobs to maintain. No data scientists to build models. No weeks of integration. With ADA, this goes from architecture diagram to production in hours, not weeks."

---

## Backup Queries (if Streamlit has issues)

```sql
-- Quick overview
SELECT CUSTOMER_SEGMENT, COUNT(*) AS CUSTOMERS, 
    ROUND(AVG(CHURN_SCORE),2) AS AVG_CHURN,
    ROUND(SUM(PREDICTED_LTV_12M),0) AS TOTAL_LTV
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES
GROUP BY CUSTOMER_SEGMENT ORDER BY TOTAL_LTV DESC;

-- At-risk high value
SELECT FULL_NAME, COUNTRY, LOYALTY_TIER, CHURN_SCORE, PREDICTED_LTV_12M, NEXT_BEST_ACTION
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES
WHERE CUSTOMER_SEGMENT = 'High-Value-At-Risk' AND COUNTRY = 'SG'
ORDER BY PREDICTED_LTV_12M DESC LIMIT 10;

-- CDI ready count
SELECT * FROM BRAZE_ASEAN_DEMO.ACTIVATION.CDI_SYNC_SUMMARY;

-- Revenue attribution
SELECT CAMPAIGN_NAME, CHANNEL, ATTRIBUTED_REVENUE, CAMPAIGN_TYPE
FROM BRAZE_ASEAN_DEMO.ANALYTICS.CAMPAIGN_REVENUE_ATTRIBUTION
ORDER BY ATTRIBUTED_REVENUE DESC;
```
