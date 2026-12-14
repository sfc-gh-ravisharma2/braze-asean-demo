-- =============================================================================
-- 00_setup.sql — Database, Schemas, Warehouse Configuration
-- Demo: The New Retail Standard — Snowflake + Braze + ADA
-- Event: May 20, 2026 | Snowflake Office, Sentosa
-- =============================================================================

ALTER ACCOUNT SET CORTEX_ENABLED_CROSS_REGION = 'ANY_REGION';

CREATE OR REPLACE DATABASE BRAZE_ASEAN_DEMO;

CREATE SCHEMA BRAZE_ASEAN_DEMO.RAW;
CREATE SCHEMA BRAZE_ASEAN_DEMO.UNIFIED;
CREATE SCHEMA BRAZE_ASEAN_DEMO.ENRICHED;
CREATE SCHEMA BRAZE_ASEAN_DEMO.ACTIVATION;
CREATE SCHEMA BRAZE_ASEAN_DEMO.ANALYTICS;

USE DATABASE BRAZE_ASEAN_DEMO;
USE SCHEMA RAW;
