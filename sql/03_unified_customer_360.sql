-- =============================================================================
-- 03_unified_customer_360.sql — Customer 360 Dynamic Table
-- STEP 1 of Live Demo: "Unify — no ETL, no copies"
-- Merges Braze engagement + POS + CRM + Web + App into one profile
-- =============================================================================

USE DATABASE BRAZE_ASEAN_DEMO;
USE SCHEMA UNIFIED;

CREATE OR REPLACE DYNAMIC TABLE CUSTOMER_360
    TARGET_LAG = '1 hour'
    WAREHOUSE = COMPUTE_WH
AS
WITH email_engagement AS (
    SELECT 
        EXTERNAL_USER_ID,
        COUNT(CASE WHEN EVENT_TYPE = 'send' THEN 1 END) AS total_email_sends,
        COUNT(CASE WHEN EVENT_TYPE = 'open' THEN 1 END) AS total_email_opens,
        COUNT(CASE WHEN EVENT_TYPE = 'click' THEN 1 END) AS total_email_clicks,
        COUNT(CASE WHEN EVENT_TYPE = 'bounce' THEN 1 END) AS total_email_bounces,
        MAX(CASE WHEN EVENT_TYPE = 'open' THEN EVENT_TIME END) AS last_email_open,
        MAX(CASE WHEN EVENT_TYPE = 'click' THEN EVENT_TIME END) AS last_email_click
    FROM BRAZE_ASEAN_DEMO.RAW.BRAZE_EMAIL_EVENTS
    GROUP BY EXTERNAL_USER_ID
),
push_engagement AS (
    SELECT 
        EXTERNAL_USER_ID,
        COUNT(CASE WHEN EVENT_TYPE = 'send' THEN 1 END) AS total_push_sends,
        COUNT(CASE WHEN EVENT_TYPE = 'open' THEN 1 END) AS total_push_opens,
        COUNT(CASE WHEN EVENT_TYPE = 'conversion' THEN 1 END) AS total_push_conversions
    FROM BRAZE_ASEAN_DEMO.RAW.BRAZE_PUSH_EVENTS
    GROUP BY EXTERNAL_USER_ID
),
purchase_metrics AS (
    SELECT
        CUSTOMER_ID,
        COUNT(*) AS total_orders,
        SUM(TOTAL_AMOUNT) AS total_spend,
        AVG(TOTAL_AMOUNT) AS avg_order_value,
        MAX(TRANSACTION_DATE) AS last_purchase_date,
        MIN(TRANSACTION_DATE) AS first_purchase_date,
        DATEDIFF('day', MAX(TRANSACTION_DATE), CURRENT_TIMESTAMP()) AS days_since_last_purchase,
        COUNT(DISTINCT STORE_LOCATION) AS stores_visited,
        MODE(CHANNEL) AS preferred_purchase_channel
    FROM BRAZE_ASEAN_DEMO.RAW.POS_TRANSACTIONS
    GROUP BY CUSTOMER_ID
),
web_activity AS (
    SELECT
        CUSTOMER_ID,
        COUNT(*) AS total_web_events,
        COUNT(DISTINCT SESSION_ID) AS total_web_sessions,
        COUNT(CASE WHEN EVENT_TYPE = 'add_to_cart' THEN 1 END) AS cart_adds,
        COUNT(CASE WHEN EVENT_TYPE = 'product_view' THEN 1 END) AS product_views,
        COUNT(CASE WHEN EVENT_TIME > DATEADD('day', -30, CURRENT_TIMESTAMP()) THEN 1 END) AS web_events_30d,
        COUNT(DISTINCT CASE WHEN EVENT_TIME > DATEADD('day', -30, CURRENT_TIMESTAMP()) THEN SESSION_ID END) AS web_sessions_30d
    FROM BRAZE_ASEAN_DEMO.RAW.WEB_CLICKSTREAM
    GROUP BY CUSTOMER_ID
),
app_activity AS (
    SELECT
        CUSTOMER_ID,
        COUNT(*) AS total_app_events,
        COUNT(DISTINCT SESSION_ID) AS total_app_sessions,
        COUNT(CASE WHEN EVENT_TIME > DATEADD('day', -30, CURRENT_TIMESTAMP()) THEN 1 END) AS app_events_30d,
        COUNT(DISTINCT CASE WHEN EVENT_TIME > DATEADD('day', -30, CURRENT_TIMESTAMP()) THEN SESSION_ID END) AS app_sessions_30d,
        MAX(EVENT_TIME) AS last_app_activity
    FROM BRAZE_ASEAN_DEMO.RAW.APP_EVENTS
    GROUP BY CUSTOMER_ID
),
last_campaign AS (
    SELECT DISTINCT
        e.EXTERNAL_USER_ID,
        FIRST_VALUE(c.CAMPAIGN_NAME) OVER (PARTITION BY e.EXTERNAL_USER_ID ORDER BY e.EVENT_TIME DESC) AS last_campaign_engaged
    FROM BRAZE_ASEAN_DEMO.RAW.BRAZE_EMAIL_EVENTS e
    JOIN BRAZE_ASEAN_DEMO.RAW.BRAZE_CAMPAIGN_METADATA c ON e.CAMPAIGN_ID = c.CAMPAIGN_ID
    WHERE e.EVENT_TYPE IN ('open', 'click')
),
favorite_category AS (
    SELECT
        t.CUSTOMER_ID,
        FIRST_VALUE(p.CATEGORY) OVER (PARTITION BY t.CUSTOMER_ID ORDER BY COUNT(*) DESC) AS favorite_category
    FROM BRAZE_ASEAN_DEMO.RAW.POS_TRANSACTIONS t
    JOIN BRAZE_ASEAN_DEMO.RAW.PRODUCT_CATALOG p ON t.PRODUCT_ID = p.PRODUCT_ID
    GROUP BY t.CUSTOMER_ID, p.CATEGORY
)

SELECT
    u.EXTERNAL_USER_ID AS CUSTOMER_ID,
    crm.FULL_NAME,
    u.EMAIL,
    u.COUNTRY,
    u.CITY,
    u.PHONE,
    crm.GENDER,
    crm.LOYALTY_TIER,
    crm.LOYALTY_POINTS,
    crm.PREFERRED_STORE,
    DATEDIFF('month', crm.SIGNUP_DATE, CURRENT_DATE()) AS TENURE_MONTHS,
    u.PUSH_ENABLED,
    u.EMAIL_SUBSCRIBE,
    
    COALESCE(pm.total_orders, 0) AS TOTAL_ORDERS,
    COALESCE(pm.total_spend, 0)::NUMBER(12,2) AS TOTAL_LIFETIME_SPEND,
    COALESCE(pm.avg_order_value, 0)::NUMBER(10,2) AS AVG_ORDER_VALUE,
    COALESCE(pm.days_since_last_purchase, 999) AS DAYS_SINCE_LAST_PURCHASE,
    pm.preferred_purchase_channel AS PREFERRED_CHANNEL,
    
    COALESCE(ee.total_email_sends, 0) AS TOTAL_EMAIL_SENDS,
    COALESCE(ee.total_email_opens, 0) AS TOTAL_EMAIL_OPENS,
    COALESCE(ee.total_email_clicks, 0) AS TOTAL_EMAIL_CLICKS,
    CASE WHEN ee.total_email_sends > 0 THEN ROUND(ee.total_email_opens::FLOAT / ee.total_email_sends, 3) ELSE 0 END AS EMAIL_OPEN_RATE,
    CASE WHEN ee.total_email_opens > 0 THEN ROUND(ee.total_email_clicks::FLOAT / ee.total_email_opens, 3) ELSE 0 END AS EMAIL_CLICK_RATE,
    
    COALESCE(pe.total_push_sends, 0) AS TOTAL_PUSH_SENDS,
    COALESCE(pe.total_push_opens, 0) AS TOTAL_PUSH_OPENS,
    COALESCE(pe.total_push_conversions, 0) AS TOTAL_PUSH_CONVERSIONS,
    
    COALESCE(wa.web_sessions_30d, 0) AS WEB_SESSIONS_30D,
    COALESCE(wa.product_views, 0) AS TOTAL_PRODUCT_VIEWS,
    COALESCE(wa.cart_adds, 0) AS TOTAL_CART_ADDS,
    
    COALESCE(aa.app_sessions_30d, 0) AS APP_SESSIONS_30D,
    COALESCE(aa.total_app_sessions, 0) AS TOTAL_APP_SESSIONS,
    
    fc.favorite_category AS FAVORITE_CATEGORY,
    lc.last_campaign_engaged AS LAST_CAMPAIGN_ENGAGED,
    
    u.LAST_ACTIVE_AT,
    u.CUSTOM_ATTRIBUTES:preferred_category::VARCHAR AS BRAZE_PREFERRED_CATEGORY
    
FROM BRAZE_ASEAN_DEMO.RAW.BRAZE_USERS u
LEFT JOIN BRAZE_ASEAN_DEMO.RAW.CRM_PROFILES crm ON u.EXTERNAL_USER_ID = crm.CUSTOMER_ID
LEFT JOIN email_engagement ee ON u.EXTERNAL_USER_ID = ee.EXTERNAL_USER_ID
LEFT JOIN push_engagement pe ON u.EXTERNAL_USER_ID = pe.EXTERNAL_USER_ID
LEFT JOIN purchase_metrics pm ON u.EXTERNAL_USER_ID = pm.CUSTOMER_ID
LEFT JOIN web_activity wa ON u.EXTERNAL_USER_ID = wa.CUSTOMER_ID
LEFT JOIN app_activity aa ON u.EXTERNAL_USER_ID = aa.CUSTOMER_ID
LEFT JOIN (SELECT DISTINCT EXTERNAL_USER_ID, last_campaign_engaged FROM last_campaign) lc ON u.EXTERNAL_USER_ID = lc.EXTERNAL_USER_ID
LEFT JOIN (SELECT DISTINCT CUSTOMER_ID, favorite_category FROM favorite_category) fc ON u.EXTERNAL_USER_ID = fc.CUSTOMER_ID;
