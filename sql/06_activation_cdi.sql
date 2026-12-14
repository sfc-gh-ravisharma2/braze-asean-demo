-- =============================================================================
-- 06_activation_cdi.sql — CDI Activation Tables
-- STEP 3 of Live Demo: "Activate — CDI sync pushes enriched segments back to Braze"
-- Tables formatted for Braze Cloud Data Ingestion
-- =============================================================================

USE DATABASE BRAZE_ASEAN_DEMO;
USE SCHEMA ACTIVATION;

-- CDI User Attributes: Push enriched scores back to Braze user profiles
CREATE OR REPLACE TABLE CDI_USER_ATTRIBUTES AS
SELECT
    cs.CUSTOMER_ID AS EXTERNAL_ID,
    cs.CHURN_SCORE AS churn_score,
    cs.PREDICTED_LTV_12M AS predicted_ltv,
    cs.PURCHASE_PROPENSITY AS purchase_propensity,
    cs.CUSTOMER_SEGMENT AS ai_segment,
    cs.NEXT_BEST_ACTION AS next_best_action,
    cs.FAVORITE_CATEGORY AS top_category,
    cs.DAYS_SINCE_LAST_PURCHASE AS days_inactive,
    cs.TOTAL_LIFETIME_SPEND AS lifetime_spend,
    cs.TOTAL_ORDERS AS order_count,
    CURRENT_TIMESTAMP() AS UPDATED_AT
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES cs
WHERE cs.EMAIL_SUBSCRIBE = 'opted_in' OR cs.PUSH_ENABLED = TRUE;

-- CDI Trigger Events: Fire custom events in Braze when scores cross thresholds
CREATE OR REPLACE TABLE CDI_TRIGGER_EVENTS AS
SELECT
    cs.CUSTOMER_ID AS EXTERNAL_ID,
    'high_churn_alert' AS EVENT_NAME,
    OBJECT_CONSTRUCT(
        'churn_score', cs.CHURN_SCORE,
        'segment', cs.CUSTOMER_SEGMENT,
        'ltv_at_risk', cs.PREDICTED_LTV_12M,
        'recommended_action', cs.NEXT_BEST_ACTION,
        'days_inactive', cs.DAYS_SINCE_LAST_PURCHASE
    ) AS EVENT_PROPERTIES,
    CURRENT_TIMESTAMP() AS TRIGGERED_AT
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES cs
WHERE cs.CHURN_SCORE >= 0.7 AND cs.LOYALTY_TIER IN ('Platinum', 'Gold')

UNION ALL

SELECT
    cs.CUSTOMER_ID AS EXTERNAL_ID,
    'purchase_propensity_high' AS EVENT_NAME,
    OBJECT_CONSTRUCT(
        'propensity_score', cs.PURCHASE_PROPENSITY,
        'favorite_category', cs.FAVORITE_CATEGORY,
        'recommended_action', 'Trigger real-time offer via Canvas'
    ) AS EVENT_PROPERTIES,
    CURRENT_TIMESTAMP() AS TRIGGERED_AT
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES cs
WHERE cs.PURCHASE_PROPENSITY >= 0.6

UNION ALL

SELECT
    cs.CUSTOMER_ID AS EXTERNAL_ID,
    'segment_change' AS EVENT_NAME,
    OBJECT_CONSTRUCT(
        'new_segment', cs.CUSTOMER_SEGMENT,
        'churn_score', cs.CHURN_SCORE,
        'action', CASE 
            WHEN cs.CUSTOMER_SEGMENT = 'Lapsed' THEN 'Enter Win-Back Canvas'
            WHEN cs.CUSTOMER_SEGMENT = 'High-Value-At-Risk' THEN 'Enter VIP Retention Canvas'
            WHEN cs.CUSTOMER_SEGMENT = 'Growing' THEN 'Enter Upsell Canvas'
            ELSE 'Update profile attributes'
        END
    ) AS EVENT_PROPERTIES,
    CURRENT_TIMESTAMP() AS TRIGGERED_AT
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES cs
WHERE cs.CUSTOMER_SEGMENT IN ('High-Value-At-Risk', 'Lapsed', 'Growing');

-- Pre-built Campaign Audiences (ready for CDI sync)
CREATE OR REPLACE TABLE CDI_CAMPAIGN_AUDIENCES AS
SELECT
    cs.CUSTOMER_ID AS EXTERNAL_ID,
    'High-Value Singapore At-Risk' AS AUDIENCE_NAME,
    'Platinum and Gold customers in SG with churn score > 0.5' AS AUDIENCE_DESCRIPTION,
    cs.CHURN_SCORE,
    cs.PREDICTED_LTV_12M,
    cs.NEXT_BEST_ACTION
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES cs
WHERE cs.COUNTRY = 'SG' AND cs.LOYALTY_TIER IN ('Platinum', 'Gold') AND cs.CHURN_SCORE >= 0.5

UNION ALL

SELECT
    cs.CUSTOMER_ID,
    'New Customers Ready for Upsell',
    'Customers in first 6 months with 2+ orders and high propensity',
    cs.CHURN_SCORE,
    cs.PREDICTED_LTV_12M,
    cs.NEXT_BEST_ACTION
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES cs
WHERE cs.TENURE_MONTHS < 6 AND cs.TOTAL_ORDERS >= 2 AND cs.PURCHASE_PROPENSITY >= 0.4

UNION ALL

SELECT
    cs.CUSTOMER_ID,
    'Lapsed Premium Coffee Buyers - Win Back',
    'Coffee & Tea customers inactive 60+ days',
    cs.CHURN_SCORE,
    cs.PREDICTED_LTV_12M,
    cs.NEXT_BEST_ACTION
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES cs
WHERE cs.FAVORITE_CATEGORY = 'Coffee & Tea' AND cs.DAYS_SINCE_LAST_PURCHASE > 60;

-- Summary view for demo
CREATE OR REPLACE VIEW CDI_SYNC_SUMMARY AS
SELECT 
    'User Attributes' AS SYNC_TYPE, 
    COUNT(*) AS RECORDS_READY,
    'Push churn scores, LTV, segments to Braze profiles' AS DESCRIPTION
FROM CDI_USER_ATTRIBUTES
UNION ALL
SELECT 'Trigger Events', COUNT(*), 'Fire custom events when scores cross thresholds'
FROM CDI_TRIGGER_EVENTS
UNION ALL
SELECT 'Campaign Audiences', COUNT(*), 'Pre-built segments for immediate activation'
FROM CDI_CAMPAIGN_AUDIENCES;
