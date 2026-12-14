-- =============================================================================
-- 06b_connected_sources.sql — Braze Connected Sources (Zero-Copy Segmentation)
-- Zero-copy alternative: Braze queries Snowflake DIRECTLY to build segments
-- No data leaves your warehouse. No data points consumed.
-- =============================================================================
-- 
-- HOW IT WORKS:
-- 1. You create a dedicated user/role in Snowflake for Braze
-- 2. Braze connects via key-pair auth (RSA public key)
-- 3. In Braze, you write SQL in "CDI Segment Extensions" that runs against YOUR tables
-- 4. Braze executes the query, builds the segment, targets users — zero data copied
--
-- COMPARISON:
-- ┌─────────────────────────────────────────────────────────────────────────────┐
-- │ CDI Table Sync (06_activation_cdi.sql)  │ Connected Sources (this file)     │
-- ├─────────────────────────────────────────────────────────────────────────────┤
-- │ Data copied into Braze                  │ Zero copy — stays in Snowflake    │
-- │ Consumes data points                    │ Zero data points consumed         │
-- │ Good for: user attributes, events       │ Good for: dynamic segmentation    │
-- │ Braze has a copy (faster targeting)     │ Braze queries on-demand           │
-- │ Schedule: periodic sync                 │ Schedule: on segment refresh      │
-- └─────────────────────────────────────────────────────────────────────────────┘
-- =============================================================================

USE DATABASE BRAZE_ASEAN_DEMO;
USE SCHEMA ACTIVATION;

-- =============================================================================
-- STEP 1: Create a dedicated role for Braze Connected Sources
-- =============================================================================
CREATE ROLE IF NOT EXISTS BRAZE_CONNECTED_SOURCE_ROLE
    COMMENT = 'Role for Braze CDI Connected Sources — zero-copy segmentation';

-- Grant access to the database and relevant schemas
GRANT USAGE ON DATABASE BRAZE_ASEAN_DEMO TO ROLE BRAZE_CONNECTED_SOURCE_ROLE;
GRANT USAGE ON SCHEMA BRAZE_ASEAN_DEMO.ENRICHED TO ROLE BRAZE_CONNECTED_SOURCE_ROLE;
GRANT USAGE ON SCHEMA BRAZE_ASEAN_DEMO.UNIFIED TO ROLE BRAZE_CONNECTED_SOURCE_ROLE;
GRANT USAGE ON SCHEMA BRAZE_ASEAN_DEMO.ACTIVATION TO ROLE BRAZE_CONNECTED_SOURCE_ROLE;

-- Grant SELECT on the enrichment tables Braze will query for segmentation
GRANT SELECT ON ALL TABLES IN SCHEMA BRAZE_ASEAN_DEMO.ENRICHED TO ROLE BRAZE_CONNECTED_SOURCE_ROLE;
GRANT SELECT ON FUTURE TABLES IN SCHEMA BRAZE_ASEAN_DEMO.ENRICHED TO ROLE BRAZE_CONNECTED_SOURCE_ROLE;
GRANT SELECT ON ALL TABLES IN SCHEMA BRAZE_ASEAN_DEMO.UNIFIED TO ROLE BRAZE_CONNECTED_SOURCE_ROLE;
GRANT SELECT ON ALL VIEWS IN SCHEMA BRAZE_ASEAN_DEMO.UNIFIED TO ROLE BRAZE_CONNECTED_SOURCE_ROLE;

-- Braze needs CREATE TABLE to store temporary segment results
GRANT CREATE TABLE ON SCHEMA BRAZE_ASEAN_DEMO.ACTIVATION TO ROLE BRAZE_CONNECTED_SOURCE_ROLE;

-- =============================================================================
-- STEP 2: Create a warehouse for Braze queries (cost isolation)
-- =============================================================================
CREATE WAREHOUSE IF NOT EXISTS BRAZE_CONNECTED_WH
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    COMMENT = 'Dedicated warehouse for Braze Connected Source queries — cost isolation';

GRANT USAGE ON WAREHOUSE BRAZE_CONNECTED_WH TO ROLE BRAZE_CONNECTED_SOURCE_ROLE;

-- =============================================================================
-- STEP 3: Create a service user for Braze (key-pair auth)
-- =============================================================================
CREATE USER IF NOT EXISTS BRAZE_CDI_USER
    DEFAULT_ROLE = BRAZE_CONNECTED_SOURCE_ROLE
    DEFAULT_WAREHOUSE = BRAZE_CONNECTED_WH
    COMMENT = 'Service account for Braze Cloud Data Ingestion Connected Sources';

GRANT ROLE BRAZE_CONNECTED_SOURCE_ROLE TO USER BRAZE_CDI_USER;

-- NOTE: After creating the Connected Source in Braze Dashboard,
-- Braze will provide an RSA public key. You then run:
-- ALTER USER BRAZE_CDI_USER SET RSA_PUBLIC_KEY = '<key_from_braze_dashboard>';

-- =============================================================================
-- STEP 4: Create views optimized for Braze CDI Segment Extensions
-- These are the "source tables" Braze will see when building segments
-- =============================================================================

-- View 1: High-value at-risk customers (churn intervention segment)
CREATE OR REPLACE SECURE VIEW ACTIVATION.CDI_SEGMENT_HIGH_VALUE_AT_RISK AS
SELECT
    cs.CUSTOMER_ID AS EXTERNAL_ID,
    cs.CHURN_SCORE,
    cs.PREDICTED_LTV_12M,
    cs.CUSTOMER_SEGMENT,
    cs.DAYS_SINCE_LAST_PURCHASE,
    cs.COUNTRY
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES cs
WHERE cs.CHURN_SCORE > 0.4
  AND cs.PREDICTED_LTV_12M > 30000;

-- View 2: Purchase-ready customers (high propensity, low recent activity)
CREATE OR REPLACE SECURE VIEW ACTIVATION.CDI_SEGMENT_PURCHASE_READY AS
SELECT
    cs.CUSTOMER_ID AS EXTERNAL_ID,
    cs.PURCHASE_PROPENSITY,
    cs.FAVORITE_CATEGORY,
    cs.DAYS_SINCE_LAST_PURCHASE,
    cs.COUNTRY,
    cs.LOYALTY_TIER
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES cs
WHERE cs.PURCHASE_PROPENSITY > 0.6
  AND cs.DAYS_SINCE_LAST_PURCHASE BETWEEN 14 AND 60;

-- View 3: Loyalty program candidates (high spend, not yet top tier)
CREATE OR REPLACE SECURE VIEW ACTIVATION.CDI_SEGMENT_LOYALTY_UPGRADE AS
SELECT
    cs.CUSTOMER_ID AS EXTERNAL_ID,
    cs.TOTAL_LIFETIME_SPEND,
    cs.TOTAL_ORDERS,
    cs.LOYALTY_TIER,
    cs.PREDICTED_LTV_12M,
    cs.COUNTRY
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES cs
WHERE cs.LOYALTY_TIER IN ('Silver', 'Gold')
  AND cs.TOTAL_LIFETIME_SPEND > 50000
  AND cs.PREDICTED_LTV_12M > 40000;

-- View 4: Win-back dormant segment
CREATE OR REPLACE SECURE VIEW ACTIVATION.CDI_SEGMENT_WINBACK AS
SELECT
    cs.CUSTOMER_ID AS EXTERNAL_ID,
    cs.DAYS_SINCE_LAST_PURCHASE,
    cs.TOTAL_LIFETIME_SPEND,
    cs.FAVORITE_CATEGORY,
    cs.COUNTRY
FROM BRAZE_ASEAN_DEMO.ENRICHED.CUSTOMER_SCORES cs
WHERE cs.CUSTOMER_SEGMENT IN ('Dormant', 'Lapsed')
  AND cs.TOTAL_LIFETIME_SPEND > 20000;

-- Grant access to segment views
GRANT SELECT ON ALL VIEWS IN SCHEMA BRAZE_ASEAN_DEMO.ACTIVATION TO ROLE BRAZE_CONNECTED_SOURCE_ROLE;
GRANT SELECT ON FUTURE VIEWS IN SCHEMA BRAZE_ASEAN_DEMO.ACTIVATION TO ROLE BRAZE_CONNECTED_SOURCE_ROLE;

-- =============================================================================
-- STEP 5: Summary view showing what Connected Sources can query
-- =============================================================================
CREATE OR REPLACE VIEW ACTIVATION.CDI_CONNECTED_SOURCE_CATALOG AS
SELECT
    'CDI_SEGMENT_HIGH_VALUE_AT_RISK' AS SEGMENT_VIEW,
    'High-value customers with churn score > 0.4' AS DESCRIPTION,
    (SELECT COUNT(*) FROM ACTIVATION.CDI_SEGMENT_HIGH_VALUE_AT_RISK) AS CURRENT_SIZE,
    'Churn intervention campaign' AS USE_CASE
UNION ALL
SELECT
    'CDI_SEGMENT_PURCHASE_READY',
    'High purchase propensity, 14-60 days inactive',
    (SELECT COUNT(*) FROM ACTIVATION.CDI_SEGMENT_PURCHASE_READY),
    'Nudge campaign with personalized offers'
UNION ALL
SELECT
    'CDI_SEGMENT_LOYALTY_UPGRADE',
    'Silver/Gold tier with high spend and LTV potential',
    (SELECT COUNT(*) FROM ACTIVATION.CDI_SEGMENT_LOYALTY_UPGRADE),
    'Loyalty tier upgrade promotion'
UNION ALL
SELECT
    'CDI_SEGMENT_WINBACK',
    'Dormant/Lapsed customers with >$20K lifetime spend',
    (SELECT COUNT(*) FROM ACTIVATION.CDI_SEGMENT_WINBACK),
    'Win-back re-engagement flow';

-- =============================================================================
-- EXAMPLE: What Braze would write in a CDI Segment Extension
-- (This SQL runs inside Braze's CDI Segment Extension UI)
-- =============================================================================
/*
-- Example CDI Segment Extension SQL (written in Braze Dashboard):

SELECT
    EXTERNAL_ID,
    COUNTRY AS country,
    PREDICTED_LTV_12M AS predicted_ltv
FROM CDI_SEGMENT_HIGH_VALUE_AT_RISK
WHERE COUNTRY = 'SG'
  AND CHURN_SCORE > 0.5;

-- This returns a list of EXTERNAL_IDs that Braze uses to build a segment.
-- Zero data copied. Braze queries YOUR Snowflake, builds the audience,
-- and targets them in campaigns — all without ingesting attributes.
*/

-- =============================================================================
-- VERIFICATION: Show the segment catalog
-- =============================================================================
SELECT * FROM ACTIVATION.CDI_CONNECTED_SOURCE_CATALOG;
