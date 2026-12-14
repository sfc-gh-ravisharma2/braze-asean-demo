-- =============================================================================
-- 04_cortex_ai_enrichment.sql — Cortex AI + ML Scoring
-- STEP 2 of Live Demo: "Enrich with Cortex AI — ML churn model, LTV classification, LLM recommendations"
-- Uses SNOWFLAKE.ML.CLASSIFICATION for churn + LTV, AI_COMPLETE for recommendations, SENTIMENT for reviews
-- =============================================================================

USE DATABASE BRAZE_ASEAN_DEMO;
USE SCHEMA ENRICHED;

-- =============================================================================
-- PART A: Train ML Models (one SQL command each — no Python, no notebooks)
-- =============================================================================

-- Churn training view: binary label from behavioral signals
CREATE OR REPLACE VIEW CHURN_TRAINING_DATA AS
SELECT
    DAYS_SINCE_LAST_PURCHASE,
    EMAIL_OPEN_RATE,
    EMAIL_CLICK_RATE,
    WEB_SESSIONS_30D,
    APP_SESSIONS_30D,
    TOTAL_ORDERS,
    TENURE_MONTHS,
    TOTAL_LIFETIME_SPEND,
    LOYALTY_TIER,
    TOTAL_PRODUCT_VIEWS,
    TOTAL_CART_ADDS,
    CASE
        WHEN DAYS_SINCE_LAST_PURCHASE > 60
             AND (EMAIL_OPEN_RATE < 0.15 OR (WEB_SESSIONS_30D + APP_SESSIONS_30D) < 2)
        THEN TRUE
        ELSE FALSE
    END AS CHURNED
FROM BRAZE_ASEAN_DEMO.UNIFIED.CUSTOMER_360;

-- Train churn classification model (gradient boosting under the hood)
CREATE OR REPLACE SNOWFLAKE.ML.CLASSIFICATION CHURN_MODEL(
    INPUT_DATA => SYSTEM$REFERENCE('VIEW', 'CHURN_TRAINING_DATA'),
    TARGET_COLNAME => 'CHURNED'
);

-- LTV tier training view: multi-class (High/Medium/Low)
CREATE OR REPLACE VIEW LTV_TRAINING_DATA AS
SELECT
    TOTAL_ORDERS,
    AVG_ORDER_VALUE,
    DAYS_SINCE_LAST_PURCHASE,
    EMAIL_OPEN_RATE,
    EMAIL_CLICK_RATE,
    WEB_SESSIONS_30D,
    APP_SESSIONS_30D,
    TENURE_MONTHS,
    LOYALTY_TIER,
    TOTAL_PRODUCT_VIEWS,
    TOTAL_CART_ADDS,
    CASE
        WHEN TOTAL_LIFETIME_SPEND >= 100000 THEN 'High'
        WHEN TOTAL_LIFETIME_SPEND >= 30000 THEN 'Medium'
        ELSE 'Low'
    END AS LTV_TIER
FROM BRAZE_ASEAN_DEMO.UNIFIED.CUSTOMER_360;

-- Train LTV tier classification model
CREATE OR REPLACE SNOWFLAKE.ML.CLASSIFICATION LTV_MODEL(
    INPUT_DATA => SYSTEM$REFERENCE('VIEW', 'LTV_TRAINING_DATA'),
    TARGET_COLNAME => 'LTV_TIER'
);

-- View model evaluation (run after training)
-- CALL CHURN_MODEL!SHOW_GLOBAL_EVALUATION_METRICS();
-- CALL CHURN_MODEL!SHOW_FEATURE_IMPORTANCE();
-- CALL CHURN_MODEL!SHOW_CONFUSION_MATRIX();
-- CALL LTV_MODEL!SHOW_GLOBAL_EVALUATION_METRICS();

-- =============================================================================
-- PART B: Score all customers using ML models
-- =============================================================================

CREATE OR REPLACE TABLE CUSTOMER_SCORES AS
WITH ml_predictions AS (
    SELECT
        c.*,
        CHURN_MODEL!PREDICT(INPUT_DATA => {
            'DAYS_SINCE_LAST_PURCHASE': c.DAYS_SINCE_LAST_PURCHASE,
            'EMAIL_OPEN_RATE': c.EMAIL_OPEN_RATE,
            'EMAIL_CLICK_RATE': c.EMAIL_CLICK_RATE,
            'WEB_SESSIONS_30D': c.WEB_SESSIONS_30D,
            'APP_SESSIONS_30D': c.APP_SESSIONS_30D,
            'TOTAL_ORDERS': c.TOTAL_ORDERS,
            'TENURE_MONTHS': c.TENURE_MONTHS,
            'TOTAL_LIFETIME_SPEND': c.TOTAL_LIFETIME_SPEND,
            'LOYALTY_TIER': c.LOYALTY_TIER,
            'TOTAL_PRODUCT_VIEWS': c.TOTAL_PRODUCT_VIEWS,
            'TOTAL_CART_ADDS': c.TOTAL_CART_ADDS
        }) AS CHURN_PREDICTION,
        LTV_MODEL!PREDICT(INPUT_DATA => {
            'TOTAL_ORDERS': c.TOTAL_ORDERS,
            'AVG_ORDER_VALUE': c.AVG_ORDER_VALUE,
            'DAYS_SINCE_LAST_PURCHASE': c.DAYS_SINCE_LAST_PURCHASE,
            'EMAIL_OPEN_RATE': c.EMAIL_OPEN_RATE,
            'EMAIL_CLICK_RATE': c.EMAIL_CLICK_RATE,
            'WEB_SESSIONS_30D': c.WEB_SESSIONS_30D,
            'APP_SESSIONS_30D': c.APP_SESSIONS_30D,
            'TENURE_MONTHS': c.TENURE_MONTHS,
            'LOYALTY_TIER': c.LOYALTY_TIER,
            'TOTAL_PRODUCT_VIEWS': c.TOTAL_PRODUCT_VIEWS,
            'TOTAL_CART_ADDS': c.TOTAL_CART_ADDS
        }) AS LTV_PREDICTION
    FROM BRAZE_ASEAN_DEMO.UNIFIED.CUSTOMER_360 c
)
SELECT
    CUSTOMER_ID, FULL_NAME, COUNTRY, CITY, LOYALTY_TIER,
    TOTAL_LIFETIME_SPEND, AVG_ORDER_VALUE, DAYS_SINCE_LAST_PURCHASE,
    TOTAL_ORDERS, EMAIL_OPEN_RATE, EMAIL_CLICK_RATE,
    WEB_SESSIONS_30D, APP_SESSIONS_30D, FAVORITE_CATEGORY,
    PUSH_ENABLED, EMAIL_SUBSCRIBE, TENURE_MONTHS,
    TOTAL_PRODUCT_VIEWS, TOTAL_CART_ADDS,

    -- ML Churn Score (probability of churning)
    ROUND(CHURN_PREDICTION:probability:True::FLOAT, 4) AS CHURN_SCORE,

    -- ML LTV Tier and probabilities
    LTV_PREDICTION:class::VARCHAR AS LTV_TIER,
    ROUND(LTV_PREDICTION:probability:High::FLOAT, 4) AS LTV_PROB_HIGH,
    ROUND(LTV_PREDICTION:probability:Medium::FLOAT, 4) AS LTV_PROB_MEDIUM,
    ROUND(LTV_PREDICTION:probability:Low::FLOAT, 4) AS LTV_PROB_LOW,

    -- Predicted LTV dollar amount (derived from ML tier + AOV)
    ROUND(
        CASE LTV_PREDICTION:class::VARCHAR
            WHEN 'High' THEN AVG_ORDER_VALUE * UNIFORM(8, 15, RANDOM()) * (1 - CHURN_PREDICTION:probability:True::FLOAT * 0.5)
            WHEN 'Medium' THEN AVG_ORDER_VALUE * UNIFORM(4, 8, RANDOM()) * (1 - CHURN_PREDICTION:probability:True::FLOAT * 0.4)
            ELSE AVG_ORDER_VALUE * UNIFORM(1, 4, RANDOM()) * (1 - CHURN_PREDICTION:probability:True::FLOAT * 0.3)
        END, 2
    ) AS PREDICTED_LTV_12M,

    -- Customer Segment
    CASE
        WHEN LOYALTY_TIER IN ('Platinum', 'Gold') AND CHURN_PREDICTION:probability:True::FLOAT >= 0.5 THEN 'High-Value-At-Risk'
        WHEN LOYALTY_TIER IN ('Platinum', 'Gold') AND CHURN_PREDICTION:probability:True::FLOAT < 0.3 THEN 'High-Value-Loyal'
        WHEN TOTAL_ORDERS >= 3 AND DAYS_SINCE_LAST_PURCHASE < 30 THEN 'Active-Engaged'
        WHEN TENURE_MONTHS < 6 AND TOTAL_ORDERS >= 2 THEN 'Growing'
        WHEN DAYS_SINCE_LAST_PURCHASE > 90 THEN 'Lapsed'
        WHEN DAYS_SINCE_LAST_PURCHASE > 60 THEN 'Dormant'
        ELSE 'Moderate'
    END AS CUSTOMER_SEGMENT,

    -- Next Best Action
    CASE
        WHEN CHURN_PREDICTION:probability:True::FLOAT >= 0.7 AND LOYALTY_TIER IN ('Platinum', 'Gold')
            THEN 'URGENT: Send exclusive VIP win-back offer via preferred channel with 25% loyalty bonus'
        WHEN CHURN_PREDICTION:probability:True::FLOAT >= 0.5 AND FAVORITE_CATEGORY = 'Watches'
            THEN 'Send personalized watch recommendation email with 15% off next luxury timepiece'
        WHEN CHURN_PREDICTION:probability:True::FLOAT >= 0.5
            THEN 'Deploy re-engagement campaign with personalized product picks based on browse history'
        WHEN DAYS_SINCE_LAST_PURCHASE < 14 AND TOTAL_ORDERS > 5
            THEN 'Send post-purchase upsell with complementary items from ' || COALESCE(FAVORITE_CATEGORY, 'top sellers')
        WHEN WEB_SESSIONS_30D > 5 AND TOTAL_ORDERS < 2
            THEN 'Trigger abandoned browse push with 10% first-purchase incentive'
        WHEN LOYALTY_TIER = 'Silver' AND TOTAL_LIFETIME_SPEND > 3000
            THEN 'Invite to Gold tier upgrade event at ' || COALESCE(CITY, 'Singapore') || ' flagship store'
        WHEN APP_SESSIONS_30D = 0 AND PUSH_ENABLED
            THEN 'Re-engage via push: Highlight app-exclusive deals and loyalty point multiplier'
        ELSE 'Standard nurture: Monthly curated collection email aligned to ' || COALESCE(FAVORITE_CATEGORY, 'trending items')
    END AS NEXT_BEST_ACTION,

    -- Purchase Propensity
    ROUND(LEAST(1.0, GREATEST(0.0,
        (CASE WHEN WEB_SESSIONS_30D > 5 THEN 0.3 WHEN WEB_SESSIONS_30D > 2 THEN 0.15 ELSE 0.0 END) +
        (CASE WHEN TOTAL_CART_ADDS > 3 THEN 0.25 WHEN TOTAL_CART_ADDS > 0 THEN 0.1 ELSE 0.0 END) +
        (CASE WHEN EMAIL_CLICK_RATE > 0.3 THEN 0.2 WHEN EMAIL_CLICK_RATE > 0.1 THEN 0.1 ELSE 0.0 END) +
        (CASE WHEN DAYS_SINCE_LAST_PURCHASE < 14 THEN 0.15 ELSE 0.0 END) +
        (UNIFORM(0, 10, RANDOM()) / 100.0)
    )), 2) AS PURCHASE_PROPENSITY,

    CURRENT_TIMESTAMP() AS SCORED_AT
FROM ml_predictions;

-- =============================================================================
-- PART C: LLM-Generated Recommendations for At-Risk Customers
-- =============================================================================

CREATE OR REPLACE TABLE AI_CUSTOMER_INSIGHTS AS
SELECT
    cs.CUSTOMER_ID, cs.FULL_NAME, cs.CUSTOMER_SEGMENT,
    cs.CHURN_SCORE, cs.PREDICTED_LTV_12M, cs.LTV_TIER,
    SNOWFLAKE.CORTEX.COMPLETE(
        'mistral-large2',
        'You are a luxury retail marketing AI for an ASEAN premium brand. Given this customer profile, write a 2-sentence personalized next-best-action recommendation.

Customer: ' || cs.FULL_NAME || ' | Country: ' || cs.COUNTRY ||
' | Tier: ' || cs.LOYALTY_TIER || ' | Category: ' || COALESCE(cs.FAVORITE_CATEGORY, 'Various') ||
' | Spend: $' || cs.TOTAL_LIFETIME_SPEND::VARCHAR ||
' | Days Inactive: ' || cs.DAYS_SINCE_LAST_PURCHASE::VARCHAR ||
' | ML Churn: ' || cs.CHURN_SCORE::VARCHAR || ' | ML LTV Tier: ' || cs.LTV_TIER ||
' | Segment: ' || cs.CUSTOMER_SEGMENT ||
'

Be specific about channel, offer type, and product category.'
    ) AS AI_RECOMMENDATION,
    CURRENT_TIMESTAMP() AS GENERATED_AT
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES cs
WHERE cs.CUSTOMER_SEGMENT = 'High-Value-At-Risk'
ORDER BY cs.PREDICTED_LTV_12M DESC
LIMIT 50;

-- =============================================================================
-- PART D: Review Sentiment (Cortex SENTIMENT function)
-- =============================================================================

CREATE OR REPLACE TABLE REVIEW_SENTIMENT AS
SELECT
    r.REVIEW_ID, r.CUSTOMER_ID, r.PRODUCT_ID,
    p.PRODUCT_NAME, p.CATEGORY, r.RATING, r.REVIEW_TEXT,
    SNOWFLAKE.CORTEX.SENTIMENT(r.REVIEW_TEXT) AS SENTIMENT_SCORE,
    r.REVIEW_DATE
FROM BRAZE_ASEAN_DEMO.RAW.PRODUCT_REVIEWS r
LEFT JOIN BRAZE_ASEAN_DEMO.RAW.PRODUCT_CATALOG p ON r.PRODUCT_ID = p.PRODUCT_ID;
