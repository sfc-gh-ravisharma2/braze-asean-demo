-- =============================================================================
-- 05_semantic_view.sql — Semantic View + Cortex Search
-- Enables "marketing asks questions in plain English — no SQL required"
-- =============================================================================

USE DATABASE BRAZE_ASEAN_DEMO;
USE SCHEMA ANALYTICS;

-- Cortex Search Service on Product Reviews
CREATE OR REPLACE CORTEX SEARCH SERVICE BRAZE_ASEAN_DEMO.ANALYTICS.REVIEW_SEARCH
    ON REVIEW_TEXT
    ATTRIBUTES CATEGORY, RATING, SENTIMENT_SCORE, PRODUCT_NAME
    WAREHOUSE = COMPUTE_WH
    TARGET_LAG = '1 hour'
AS (
    SELECT
        REVIEW_ID,
        CUSTOMER_ID,
        PRODUCT_ID,
        PRODUCT_NAME,
        CATEGORY,
        RATING,
        REVIEW_TEXT,
        SENTIMENT_SCORE,
        REVIEW_DATE
    FROM BRAZE_ASEAN_DEMO.ENRICHED.REVIEW_SENTIMENT
);

-- Semantic View for Cortex Analyst / Snowflake Intelligence
CREATE OR REPLACE SEMANTIC VIEW BRAZE_ASEAN_DEMO.ANALYTICS.MARKETING_INTELLIGENCE_VIEW
    TABLES (
        customers AS BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES
            PRIMARY KEY (CUSTOMER_ID)
            COMMENT = 'Customer profiles with AI-generated churn scores, LTV predictions, segments, and next-best-actions',

        campaigns AS BRAZE_ASEAN_DEMO.RAW.BRAZE_CAMPAIGN_METADATA
            PRIMARY KEY (CAMPAIGN_ID)
            COMMENT = 'Campaign metadata including name, channel, and tags'
    )

    RELATIONSHIPS (
    )

    DIMENSIONS (
        customers.customer_id AS customers.CUSTOMER_ID
            COMMENT = 'Unique customer identifier',
        customers.full_name AS customers.FULL_NAME
            COMMENT = 'Customer full name',
        customers.country AS customers.COUNTRY
            COMMENT = 'Customer country code (SG, MY, TH, ID, PH)',
        customers.city AS customers.CITY
            COMMENT = 'Customer city',
        customers.loyalty_tier AS customers.LOYALTY_TIER
            COMMENT = 'Loyalty program tier: Platinum, Gold, Silver, or Bronze',
        customers.customer_segment AS customers.CUSTOMER_SEGMENT
            COMMENT = 'AI-assigned segment: High-Value-At-Risk, High-Value-Loyal, Active-Engaged, Growing, New, Lapsed, Dormant, or Moderate',
        customers.favorite_category AS customers.FAVORITE_CATEGORY
            COMMENT = 'Preferred product category: Watches, Gaming Furniture, Coffee and Tea, Electronics, or Home Appliances',
        customers.next_best_action AS customers.NEXT_BEST_ACTION
            COMMENT = 'AI-recommended next marketing action for this customer',
        customers.push_enabled AS customers.PUSH_ENABLED
            COMMENT = 'Whether push notifications are enabled for the customer',
        customers.email_subscribe AS customers.EMAIL_SUBSCRIBE
            COMMENT = 'Email subscription status: opted_in or unsubscribed',

        campaigns.campaign_id AS campaigns.CAMPAIGN_ID
            COMMENT = 'Unique campaign identifier',
        campaigns.campaign_name AS campaigns.CAMPAIGN_NAME
            COMMENT = 'Human-readable campaign name',
        campaigns.channel AS campaigns.CHANNEL
            COMMENT = 'Campaign channel: email or push'
    )

    METRICS (
        customers.total_customers AS COUNT(customers.CUSTOMER_ID)
            COMMENT = 'Total number of customers',
        customers.avg_churn_score AS AVG(customers.CHURN_SCORE)
            COMMENT = 'Average churn probability across customers (0=no risk, 1=certain churn)',
        customers.high_risk_count AS COUNT_IF(customers.CHURN_SCORE >= 0.5)
            COMMENT = 'Number of customers with churn score >= 0.5',
        customers.avg_ltv AS AVG(customers.PREDICTED_LTV_12M)
            COMMENT = 'Average predicted lifetime value over next 12 months in dollars',
        customers.total_ltv AS SUM(customers.PREDICTED_LTV_12M)
            COMMENT = 'Total predicted lifetime value across all customers',
        customers.avg_spend AS AVG(customers.TOTAL_LIFETIME_SPEND)
            COMMENT = 'Average lifetime spend per customer in dollars',
        customers.total_spend AS SUM(customers.TOTAL_LIFETIME_SPEND)
            COMMENT = 'Total lifetime spend across all customers',
        customers.avg_orders AS AVG(customers.TOTAL_ORDERS)
            COMMENT = 'Average number of orders per customer',
        customers.avg_email_open_rate AS AVG(customers.EMAIL_OPEN_RATE)
            COMMENT = 'Average email open rate across customers',
        customers.avg_purchase_propensity AS AVG(customers.PURCHASE_PROPENSITY)
            COMMENT = 'Average purchase propensity score (0-1)'
    )

    COMMENT = 'Marketing Intelligence semantic view for ASEAN luxury retail. Contains customer scores, segments, and campaign data for natural language querying.'

    AI_SQL_GENERATION '
- This data represents an ASEAN luxury retail brand operating in Singapore, Malaysia, Thailand, Indonesia, and Philippines
- Country codes are: SG (Singapore), MY (Malaysia), TH (Thailand), ID (Indonesia), PH (Philippines)
- Loyalty tiers from highest to lowest: Platinum > Gold > Silver > Bronze
- Customer segments: High-Value-At-Risk (urgent action needed), High-Value-Loyal (retain), Active-Engaged, Growing, New, Lapsed (90+ days), Dormant (60-90 days), Moderate
- "At risk" or "at-risk" means CHURN_SCORE >= 0.5
- "High value" means Platinum or Gold loyalty tier
- Product categories: Watches, Gaming Furniture, Coffee & Tea, Electronics, Home Appliances
- When asked about revenue or value, use PREDICTED_LTV_12M for forward-looking or TOTAL_LIFETIME_SPEND for historical
- Churn score ranges: Low risk (0-0.3), Medium risk (0.3-0.5), High risk (0.5-0.7), Critical (0.7-1.0)
';
