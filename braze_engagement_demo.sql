-- =============================================================================
-- Braze Email Engagement Analytics with Cortex AI - Complete Demo Script
-- Based on: https://github.com/Snowflake-Labs/sfquickstarts/blob/master/site/sfguides/src/braze-email-engagement-analytics-cortex/braze-email-engagement-analytics-cortex.md
-- =============================================================================

-- =============================================================================
-- STEP 1: Environment Setup
-- =============================================================================

ALTER ACCOUNT SET CORTEX_ENABLED_CROSS_REGION = 'ANY_REGION';

CREATE OR REPLACE DATABASE BRAZE_ENGAGEMENT;

CREATE SCHEMA BRAZE_ENGAGEMENT.EMAIL_DATA;

USE DATABASE BRAZE_ENGAGEMENT;
USE SCHEMA EMAIL_DATA;

CREATE OR REPLACE STAGE EMAIL_STAGE DIRECTORY = (ENABLE = TRUE);

-- =============================================================================
-- STEP 2: Create Tables
-- =============================================================================

CREATE OR REPLACE TABLE CAMPAIGN_CHANGELOGS (
    ID VARCHAR(16777216),
    TIME NUMBER(38,0),
    APP_GROUP_ID VARCHAR(16777216),
    API_ID VARCHAR(16777216) PRIMARY KEY,
    NAME VARCHAR(16777216),
    CONVERSION_BEHAVIORS ARRAY,
    ACTIONS ARRAY
);

CREATE OR REPLACE TABLE EMAIL_SENDS (
    ID VARCHAR(16777216) PRIMARY KEY,
    USER_ID VARCHAR(16777216),
    EXTERNAL_USER_ID VARCHAR(16777216),
    DEVICE_ID VARCHAR(16777216),
    APP_GROUP_ID VARCHAR(16777216),
    APP_GROUP_API_ID VARCHAR(16777216),
    TIME TIMESTAMP_LTZ(9),
    DISPATCH_ID VARCHAR(16777216),
    SEND_ID VARCHAR(16777216),
    CAMPAIGN_ID VARCHAR(16777216),
    CAMPAIGN_API_ID VARCHAR(16777216),
    MESSAGE_VARIATION_API_ID VARCHAR(16777216),
    CANVAS_ID VARCHAR(16777216),
    CANVAS_API_ID VARCHAR(16777216),
    CANVAS_VARIATION_API_ID VARCHAR(16777216),
    CANVAS_STEP_API_ID VARCHAR(16777216),
    CANVAS_STEP_MESSAGE_VARIATION_API_ID VARCHAR(16777216),
    GENDER VARCHAR(16777216),
    COUNTRY VARCHAR(16777216),
    TIMEZONE VARCHAR(16777216),
    LANGUAGE VARCHAR(16777216),
    EMAIL_ADDRESS VARCHAR(16777216),
    IP_POOL VARCHAR(16777216),
    MESSAGE_EXTRAS VARCHAR(16777216),
    ESP VARCHAR(16777216),
    FROM_DOMAIN VARCHAR(16777216),
    SF_CREATED_AT TIMESTAMP_LTZ(9)
);

CREATE OR REPLACE TABLE EMAIL_OPENS (
    ID VARCHAR(16777216),
    USER_ID VARCHAR(16777216),
    EXTERNAL_USER_ID VARCHAR(16777216),
    DEVICE_ID VARCHAR(16777216),
    APP_GROUP_ID VARCHAR(16777216),
    APP_GROUP_API_ID VARCHAR(16777216),
    TIME TIMESTAMP_LTZ(9),
    DISPATCH_ID VARCHAR(16777216),
    SEND_ID VARCHAR(16777216),
    CAMPAIGN_ID VARCHAR(16777216),
    CAMPAIGN_API_ID VARCHAR(16777216),
    MESSAGE_VARIATION_API_ID VARCHAR(16777216),
    CANVAS_ID VARCHAR(16777216),
    CANVAS_API_ID VARCHAR(16777216),
    CANVAS_VARIATION_API_ID VARCHAR(16777216),
    CANVAS_STEP_API_ID VARCHAR(16777216),
    CANVAS_STEP_MESSAGE_VARIATION_API_ID VARCHAR(16777216),
    GENDER VARCHAR(16777216),
    COUNTRY VARCHAR(16777216),
    TIMEZONE VARCHAR(16777216),
    LANGUAGE VARCHAR(16777216),
    EMAIL_ADDRESS VARCHAR(16777216),
    USER_AGENT VARCHAR(16777216),
    IP_POOL VARCHAR(16777216),
    MACHINE_OPEN VARCHAR(16777216),
    ESP VARCHAR(16777216),
    FROM_DOMAIN VARCHAR(16777216),
    IS_AMP BOOLEAN,
    SF_CREATED_AT TIMESTAMP_LTZ(9),
    PRIMARY KEY (DISPATCH_ID, EXTERNAL_USER_ID)
);

CREATE OR REPLACE TABLE EMAIL_CLICKS (
    ID VARCHAR(16777216),
    USER_ID VARCHAR(16777216),
    EXTERNAL_USER_ID VARCHAR(16777216),
    DEVICE_ID VARCHAR(16777216),
    APP_GROUP_ID VARCHAR(16777216),
    APP_GROUP_API_ID VARCHAR(16777216),
    TIME TIMESTAMP_LTZ(9),
    DISPATCH_ID VARCHAR(16777216),
    SEND_ID VARCHAR(16777216),
    CAMPAIGN_ID VARCHAR(16777216),
    CAMPAIGN_API_ID VARCHAR(16777216),
    MESSAGE_VARIATION_API_ID VARCHAR(16777216),
    CANVAS_ID VARCHAR(16777216),
    CANVAS_API_ID VARCHAR(16777216),
    CANVAS_VARIATION_API_ID VARCHAR(16777216),
    CANVAS_STEP_API_ID VARCHAR(16777216),
    CANVAS_STEP_MESSAGE_VARIATION_API_ID VARCHAR(16777216),
    GENDER VARCHAR(16777216),
    COUNTRY VARCHAR(16777216),
    TIMEZONE VARCHAR(16777216),
    LANGUAGE VARCHAR(16777216),
    EMAIL_ADDRESS VARCHAR(16777216),
    URL VARCHAR(16777216),
    USER_AGENT VARCHAR(16777216),
    IP_POOL VARCHAR(16777216),
    LINK_ID VARCHAR(16777216),
    LINK_ALIAS VARCHAR(16777216),
    MACHINE_OPEN VARCHAR(16777216),
    ESP VARCHAR(16777216),
    FROM_DOMAIN VARCHAR(16777216),
    IS_AMP BOOLEAN,
    SF_CREATED_AT TIMESTAMP_LTZ(9),
    PRIMARY KEY (DISPATCH_ID, EXTERNAL_USER_ID)
);

CREATE OR REPLACE TABLE EMAIL_UNSUBSCRIBES (
    ID VARCHAR(16777216),
    USER_ID VARCHAR(16777216),
    EXTERNAL_USER_ID VARCHAR(16777216),
    DEVICE_ID VARCHAR(16777216),
    APP_GROUP_ID VARCHAR(16777216),
    APP_GROUP_API_ID VARCHAR(16777216),
    TIME TIMESTAMP_LTZ(9),
    DISPATCH_ID VARCHAR(16777216),
    SEND_ID VARCHAR(16777216),
    CAMPAIGN_ID VARCHAR(16777216),
    CAMPAIGN_API_ID VARCHAR(16777216),
    MESSAGE_VARIATION_API_ID VARCHAR(16777216),
    CANVAS_ID VARCHAR(16777216),
    CANVAS_API_ID VARCHAR(16777216),
    CANVAS_VARIATION_API_ID VARCHAR(16777216),
    CANVAS_STEP_API_ID VARCHAR(16777216),
    CANVAS_STEP_MESSAGE_VARIATION_API_ID VARCHAR(16777216),
    GENDER VARCHAR(16777216),
    COUNTRY VARCHAR(16777216),
    TIMEZONE VARCHAR(16777216),
    LANGUAGE VARCHAR(16777216),
    EMAIL_ADDRESS VARCHAR(16777216),
    IP_POOL VARCHAR(16777216),
    SF_CREATED_AT TIMESTAMP_LTZ(9),
    PRIMARY KEY (DISPATCH_ID, EXTERNAL_USER_ID)
);

CREATE OR REPLACE TABLE PRODUCT_REVIEWS (
    REVIEW_ID VARCHAR(50) PRIMARY KEY,
    USER_ID VARCHAR(50),
    RATING NUMBER(1,0),
    REVIEW_TEXT VARCHAR(16777216),
    PRODUCT_SENTIMENT VARCHAR(20),
    REVIEW_DATE DATE,
    PURCHASE_LOCATION VARCHAR(50),
    PRODUCT_CATEGORY VARCHAR(100),
    ITEM_NAME VARCHAR(200)
);

-- =============================================================================
-- STEP 3: Load Data
-- Note: The original quickstart uses COPY INTO from CSV files on Google Drive.
--       This script uses INSERT statements with synthetic sample data instead.
-- =============================================================================

-- Campaign Changelogs (5 campaigns)
INSERT INTO CAMPAIGN_CHANGELOGS
SELECT 'chg001', 1700000000, 'app_grp_001', 'camp_api_001', 'Spring Sale 2024', PARSE_JSON('["purchase","email_open"]'), PARSE_JSON('["send_email","update_profile"]')
UNION ALL SELECT 'chg002', 1700100000, 'app_grp_001', 'camp_api_002', 'Summer Collection Launch', PARSE_JSON('["purchase","click"]'), PARSE_JSON('["send_email","add_tag"]')
UNION ALL SELECT 'chg003', 1700200000, 'app_grp_001', 'camp_api_003', 'Back to School Promo', PARSE_JSON('["purchase","email_open"]'), PARSE_JSON('["send_email","update_profile"]')
UNION ALL SELECT 'chg004', 1700300000, 'app_grp_001', 'camp_api_004', 'Holiday Gift Guide', PARSE_JSON('["purchase","click","email_open"]'), PARSE_JSON('["send_email","send_push"]')
UNION ALL SELECT 'chg005', 1700400000, 'app_grp_001', 'camp_api_005', 'New Year Clearance', PARSE_JSON('["purchase"]'), PARSE_JSON('["send_email"]');

-- Email Sends (30 rows across 5 campaigns, spanning Mar 2024 - Jun 2025)
INSERT INTO EMAIL_SENDS
(ID, USER_ID, EXTERNAL_USER_ID, DEVICE_ID, APP_GROUP_ID, APP_GROUP_API_ID, TIME, DISPATCH_ID, SEND_ID, CAMPAIGN_ID, CAMPAIGN_API_ID, MESSAGE_VARIATION_API_ID, CANVAS_ID, CANVAS_API_ID, CANVAS_VARIATION_API_ID, CANVAS_STEP_API_ID, CANVAS_STEP_MESSAGE_VARIATION_API_ID, GENDER, COUNTRY, TIMEZONE, LANGUAGE, EMAIL_ADDRESS, IP_POOL, MESSAGE_EXTRAS, ESP, FROM_DOMAIN, SF_CREATED_AT)
SELECT 'send_001','usr_001','06Y1ResADlZutwm','dev_001','app_grp_001','app_api_001','2024-03-15 10:00:00'::TIMESTAMP_LTZ,'disp_001','snd_001','cmp_001','camp_api_001','msg_var_001',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user1@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-03-15 10:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_002','usr_002','0MJWsStTQuYWYq7','dev_002','app_grp_001','app_api_001','2024-03-15 10:05:00'::TIMESTAMP_LTZ,'disp_002','snd_001','cmp_001','camp_api_001','msg_var_001',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user2@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-03-15 10:05:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_003','usr_003','1NQHFvWpLpo5LkC','dev_003','app_grp_001','app_api_001','2024-03-15 10:10:00'::TIMESTAMP_LTZ,'disp_003','snd_001','cmp_001','camp_api_001','msg_var_002',NULL,NULL,NULL,NULL,NULL,'F','CA','America/Toronto','en','user3@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-03-15 10:10:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_004','usr_004','1N6R4EtkRuKEjFP','dev_004','app_grp_001','app_api_001','2024-03-16 09:00:00'::TIMESTAMP_LTZ,'disp_004','snd_002','cmp_001','camp_api_001','msg_var_001',NULL,NULL,NULL,NULL,NULL,'M','UK','Europe/London','en','user4@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-03-16 09:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_005','usr_005','1OEy7FFzL9n5FTl','dev_005','app_grp_001','app_api_001','2024-03-16 09:05:00'::TIMESTAMP_LTZ,'disp_005','snd_002','cmp_001','camp_api_001','msg_var_002',NULL,NULL,NULL,NULL,NULL,'F','US','America/Los_Angeles','en','user5@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-03-16 09:05:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_006','usr_006','09cW2jhmIPQ6CZ8','dev_006','app_grp_001','app_api_001','2024-06-01 08:00:00'::TIMESTAMP_LTZ,'disp_006','snd_003','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user6@example.com','pool_2',NULL,'Sendgrid','brand.com','2024-06-01 08:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_007','usr_007','0PCkfnjde7Pz7Ya','dev_007','app_grp_001','app_api_001','2024-06-01 08:05:00'::TIMESTAMP_LTZ,'disp_007','snd_003','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user7@example.com','pool_2',NULL,'Sendgrid','brand.com','2024-06-01 08:05:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_008','usr_008','1kQ6yr6aL53RiIi','dev_008','app_grp_001','app_api_001','2024-06-02 12:00:00'::TIMESTAMP_LTZ,'disp_008','snd_003','cmp_002','camp_api_002','msg_var_004',NULL,NULL,NULL,NULL,NULL,'M','CA','America/Toronto','en','user8@example.com','pool_2',NULL,'Sendgrid','brand.com','2024-06-02 12:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_009','usr_009','1rBWPEkCfELrJvN','dev_009','app_grp_001','app_api_001','2024-06-02 12:05:00'::TIMESTAMP_LTZ,'disp_009','snd_003','cmp_002','camp_api_002','msg_var_004',NULL,NULL,NULL,NULL,NULL,'F','UK','Europe/London','en','user9@example.com','pool_2',NULL,'Sendgrid','brand.com','2024-06-02 12:05:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_010','usr_010','1CiXHH9esPaVbPD','dev_010','app_grp_001','app_api_001','2024-06-03 14:00:00'::TIMESTAMP_LTZ,'disp_010','snd_003','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'M','US','America/Denver','en','user10@example.com','pool_2',NULL,'Sendgrid','brand.com','2024-06-03 14:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_011','usr_001','06Y1ResADlZutwm','dev_001','app_grp_001','app_api_001','2024-08-20 09:00:00'::TIMESTAMP_LTZ,'disp_011','snd_004','cmp_003','camp_api_003','msg_var_005',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user1@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-08-20 09:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_012','usr_002','0MJWsStTQuYWYq7','dev_002','app_grp_001','app_api_001','2024-08-20 09:05:00'::TIMESTAMP_LTZ,'disp_012','snd_004','cmp_003','camp_api_003','msg_var_005',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user2@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-08-20 09:05:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_013','usr_003','1NQHFvWpLpo5LkC','dev_003','app_grp_001','app_api_001','2024-08-21 10:00:00'::TIMESTAMP_LTZ,'disp_013','snd_004','cmp_003','camp_api_003','msg_var_006',NULL,NULL,NULL,NULL,NULL,'F','CA','America/Toronto','en','user3@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-08-21 10:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_014','usr_004','1N6R4EtkRuKEjFP','dev_004','app_grp_001','app_api_001','2024-08-21 10:05:00'::TIMESTAMP_LTZ,'disp_014','snd_004','cmp_003','camp_api_003','msg_var_006',NULL,NULL,NULL,NULL,NULL,'M','UK','Europe/London','en','user4@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-08-21 10:05:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_015','usr_005','1OEy7FFzL9n5FTl','dev_005','app_grp_001','app_api_001','2024-08-22 11:00:00'::TIMESTAMP_LTZ,'disp_015','snd_004','cmp_003','camp_api_003','msg_var_005',NULL,NULL,NULL,NULL,NULL,'F','US','America/Los_Angeles','en','user5@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-08-22 11:00:01'::TIMESTAMP_LTZ;

INSERT INTO EMAIL_SENDS
(ID, USER_ID, EXTERNAL_USER_ID, DEVICE_ID, APP_GROUP_ID, APP_GROUP_API_ID, TIME, DISPATCH_ID, SEND_ID, CAMPAIGN_ID, CAMPAIGN_API_ID, MESSAGE_VARIATION_API_ID, CANVAS_ID, CANVAS_API_ID, CANVAS_VARIATION_API_ID, CANVAS_STEP_API_ID, CANVAS_STEP_MESSAGE_VARIATION_API_ID, GENDER, COUNTRY, TIMEZONE, LANGUAGE, EMAIL_ADDRESS, IP_POOL, MESSAGE_EXTRAS, ESP, FROM_DOMAIN, SF_CREATED_AT)
SELECT 'send_016','usr_006','09cW2jhmIPQ6CZ8','dev_006','app_grp_001','app_api_001','2024-11-25 08:00:00'::TIMESTAMP_LTZ,'disp_016','snd_005','cmp_004','camp_api_004','msg_var_007',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user6@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-11-25 08:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_017','usr_007','0PCkfnjde7Pz7Ya','dev_007','app_grp_001','app_api_001','2024-11-25 08:05:00'::TIMESTAMP_LTZ,'disp_017','snd_005','cmp_004','camp_api_004','msg_var_007',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user7@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-11-25 08:05:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_018','usr_008','1kQ6yr6aL53RiIi','dev_008','app_grp_001','app_api_001','2024-11-26 09:00:00'::TIMESTAMP_LTZ,'disp_018','snd_005','cmp_004','camp_api_004','msg_var_008',NULL,NULL,NULL,NULL,NULL,'M','CA','America/Toronto','en','user8@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-11-26 09:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_019','usr_009','1rBWPEkCfELrJvN','dev_009','app_grp_001','app_api_001','2024-11-26 09:05:00'::TIMESTAMP_LTZ,'disp_019','snd_005','cmp_004','camp_api_004','msg_var_008',NULL,NULL,NULL,NULL,NULL,'F','UK','Europe/London','en','user9@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-11-26 09:05:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_020','usr_010','1CiXHH9esPaVbPD','dev_010','app_grp_001','app_api_001','2024-11-27 10:00:00'::TIMESTAMP_LTZ,'disp_020','snd_005','cmp_004','camp_api_004','msg_var_007',NULL,NULL,NULL,NULL,NULL,'M','US','America/Denver','en','user10@example.com','pool_1',NULL,'Sendgrid','brand.com','2024-11-27 10:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_021','usr_001','06Y1ResADlZutwm','dev_001','app_grp_001','app_api_001','2025-01-10 09:00:00'::TIMESTAMP_LTZ,'disp_021','snd_006','cmp_005','camp_api_005','msg_var_009',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user1@example.com','pool_2',NULL,'Sendgrid','brand.com','2025-01-10 09:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_022','usr_002','0MJWsStTQuYWYq7','dev_002','app_grp_001','app_api_001','2025-01-10 09:05:00'::TIMESTAMP_LTZ,'disp_022','snd_006','cmp_005','camp_api_005','msg_var_009',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user2@example.com','pool_2',NULL,'Sendgrid','brand.com','2025-01-10 09:05:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_023','usr_003','1NQHFvWpLpo5LkC','dev_003','app_grp_001','app_api_001','2025-01-11 10:00:00'::TIMESTAMP_LTZ,'disp_023','snd_006','cmp_005','camp_api_005','msg_var_010',NULL,NULL,NULL,NULL,NULL,'F','CA','America/Toronto','en','user3@example.com','pool_2',NULL,'Sendgrid','brand.com','2025-01-11 10:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_024','usr_004','1N6R4EtkRuKEjFP','dev_004','app_grp_001','app_api_001','2025-01-11 10:05:00'::TIMESTAMP_LTZ,'disp_024','snd_006','cmp_005','camp_api_005','msg_var_010',NULL,NULL,NULL,NULL,NULL,'M','UK','Europe/London','en','user4@example.com','pool_2',NULL,'Sendgrid','brand.com','2025-01-11 10:05:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_025','usr_005','1OEy7FFzL9n5FTl','dev_005','app_grp_001','app_api_001','2025-01-12 11:00:00'::TIMESTAMP_LTZ,'disp_025','snd_006','cmp_005','camp_api_005','msg_var_009',NULL,NULL,NULL,NULL,NULL,'F','US','America/Los_Angeles','en','user5@example.com','pool_2',NULL,'Sendgrid','brand.com','2025-01-12 11:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_026','usr_006','09cW2jhmIPQ6CZ8','dev_006','app_grp_001','app_api_001','2025-06-01 08:00:00'::TIMESTAMP_LTZ,'disp_026','snd_007','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user6@example.com','pool_2',NULL,'Sendgrid','brand.com','2025-06-01 08:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_027','usr_007','0PCkfnjde7Pz7Ya','dev_007','app_grp_001','app_api_001','2025-06-01 08:05:00'::TIMESTAMP_LTZ,'disp_027','snd_007','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user7@example.com','pool_2',NULL,'Sendgrid','brand.com','2025-06-01 08:05:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_028','usr_008','1kQ6yr6aL53RiIi','dev_008','app_grp_001','app_api_001','2025-06-02 12:00:00'::TIMESTAMP_LTZ,'disp_028','snd_007','cmp_002','camp_api_002','msg_var_004',NULL,NULL,NULL,NULL,NULL,'M','CA','America/Toronto','en','user8@example.com','pool_2',NULL,'Sendgrid','brand.com','2025-06-02 12:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_029','usr_009','1rBWPEkCfELrJvN','dev_009','app_grp_001','app_api_001','2025-06-02 12:05:00'::TIMESTAMP_LTZ,'disp_029','snd_007','cmp_002','camp_api_002','msg_var_004',NULL,NULL,NULL,NULL,NULL,'F','UK','Europe/London','en','user9@example.com','pool_2',NULL,'Sendgrid','brand.com','2025-06-02 12:05:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'send_030','usr_010','1CiXHH9esPaVbPD','dev_010','app_grp_001','app_api_001','2025-06-03 14:00:00'::TIMESTAMP_LTZ,'disp_030','snd_007','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'M','US','America/Denver','en','user10@example.com','pool_2',NULL,'Sendgrid','brand.com','2025-06-03 14:00:01'::TIMESTAMP_LTZ;

-- Email Opens (20 rows)
INSERT INTO EMAIL_OPENS
(ID, USER_ID, EXTERNAL_USER_ID, DEVICE_ID, APP_GROUP_ID, APP_GROUP_API_ID, TIME, DISPATCH_ID, SEND_ID, CAMPAIGN_ID, CAMPAIGN_API_ID, MESSAGE_VARIATION_API_ID, CANVAS_ID, CANVAS_API_ID, CANVAS_VARIATION_API_ID, CANVAS_STEP_API_ID, CANVAS_STEP_MESSAGE_VARIATION_API_ID, GENDER, COUNTRY, TIMEZONE, LANGUAGE, EMAIL_ADDRESS, USER_AGENT, IP_POOL, MACHINE_OPEN, ESP, FROM_DOMAIN, IS_AMP, SF_CREATED_AT)
SELECT 'open_001','usr_001','06Y1ResADlZutwm','dev_001','app_grp_001','app_api_001','2024-03-15 11:30:00'::TIMESTAMP_LTZ,'disp_001','snd_001','cmp_001','camp_api_001','msg_var_001',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user1@example.com','Mozilla/5.0','pool_1','false','Sendgrid','brand.com',FALSE,'2024-03-15 11:30:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_002','usr_002','0MJWsStTQuYWYq7','dev_002','app_grp_001','app_api_001','2024-03-15 12:00:00'::TIMESTAMP_LTZ,'disp_002','snd_001','cmp_001','camp_api_001','msg_var_001',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user2@example.com','Mozilla/5.0','pool_1','false','Sendgrid','brand.com',FALSE,'2024-03-15 12:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_003','usr_003','1NQHFvWpLpo5LkC','dev_003','app_grp_001','app_api_001','2024-03-15 14:00:00'::TIMESTAMP_LTZ,'disp_003','snd_001','cmp_001','camp_api_001','msg_var_002',NULL,NULL,NULL,NULL,NULL,'F','CA','America/Toronto','en','user3@example.com','AppleMail/1234','pool_1','true','Sendgrid','brand.com',FALSE,'2024-03-15 14:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_004','usr_005','1OEy7FFzL9n5FTl','dev_005','app_grp_001','app_api_001','2024-03-16 10:00:00'::TIMESTAMP_LTZ,'disp_005','snd_002','cmp_001','camp_api_001','msg_var_002',NULL,NULL,NULL,NULL,NULL,'F','US','America/Los_Angeles','en','user5@example.com','Gmail/2.0','pool_1','false','Sendgrid','brand.com',FALSE,'2024-03-16 10:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_005','usr_006','09cW2jhmIPQ6CZ8','dev_006','app_grp_001','app_api_001','2024-06-01 09:30:00'::TIMESTAMP_LTZ,'disp_006','snd_003','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user6@example.com','Mozilla/5.0','pool_2','false','Sendgrid','brand.com',FALSE,'2024-06-01 09:30:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_006','usr_007','0PCkfnjde7Pz7Ya','dev_007','app_grp_001','app_api_001','2024-06-01 10:00:00'::TIMESTAMP_LTZ,'disp_007','snd_003','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user7@example.com','AppleMail/1234','pool_2','true','Sendgrid','brand.com',FALSE,'2024-06-01 10:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_007','usr_008','1kQ6yr6aL53RiIi','dev_008','app_grp_001','app_api_001','2024-06-02 13:00:00'::TIMESTAMP_LTZ,'disp_008','snd_003','cmp_002','camp_api_002','msg_var_004',NULL,NULL,NULL,NULL,NULL,'M','CA','America/Toronto','en','user8@example.com','Outlook/16.0','pool_2','false','Sendgrid','brand.com',FALSE,'2024-06-02 13:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_008','usr_010','1CiXHH9esPaVbPD','dev_010','app_grp_001','app_api_001','2024-06-03 15:00:00'::TIMESTAMP_LTZ,'disp_010','snd_003','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'M','US','America/Denver','en','user10@example.com','Mozilla/5.0','pool_2','false','Sendgrid','brand.com',FALSE,'2024-06-03 15:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_009','usr_001','06Y1ResADlZutwm','dev_001','app_grp_001','app_api_001','2024-08-20 10:30:00'::TIMESTAMP_LTZ,'disp_011','snd_004','cmp_003','camp_api_003','msg_var_005',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user1@example.com','Mozilla/5.0','pool_1','false','Sendgrid','brand.com',FALSE,'2024-08-20 10:30:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_010','usr_003','1NQHFvWpLpo5LkC','dev_003','app_grp_001','app_api_001','2024-08-21 11:00:00'::TIMESTAMP_LTZ,'disp_013','snd_004','cmp_003','camp_api_003','msg_var_006',NULL,NULL,NULL,NULL,NULL,'F','CA','America/Toronto','en','user3@example.com','AppleMail/1234','pool_1','true','Sendgrid','brand.com',FALSE,'2024-08-21 11:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_011','usr_004','1N6R4EtkRuKEjFP','dev_004','app_grp_001','app_api_001','2024-08-21 12:00:00'::TIMESTAMP_LTZ,'disp_014','snd_004','cmp_003','camp_api_003','msg_var_006',NULL,NULL,NULL,NULL,NULL,'M','UK','Europe/London','en','user4@example.com','Outlook/16.0','pool_1','false','Sendgrid','brand.com',FALSE,'2024-08-21 12:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_012','usr_006','09cW2jhmIPQ6CZ8','dev_006','app_grp_001','app_api_001','2024-11-25 09:30:00'::TIMESTAMP_LTZ,'disp_016','snd_005','cmp_004','camp_api_004','msg_var_007',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user6@example.com','Mozilla/5.0','pool_1','false','Sendgrid','brand.com',FALSE,'2024-11-25 09:30:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_013','usr_007','0PCkfnjde7Pz7Ya','dev_007','app_grp_001','app_api_001','2024-11-25 10:00:00'::TIMESTAMP_LTZ,'disp_017','snd_005','cmp_004','camp_api_004','msg_var_007',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user7@example.com','Gmail/2.0','pool_1','false','Sendgrid','brand.com',FALSE,'2024-11-25 10:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_014','usr_009','1rBWPEkCfELrJvN','dev_009','app_grp_001','app_api_001','2024-11-26 10:30:00'::TIMESTAMP_LTZ,'disp_019','snd_005','cmp_004','camp_api_004','msg_var_008',NULL,NULL,NULL,NULL,NULL,'F','UK','Europe/London','en','user9@example.com','AppleMail/1234','pool_1','true','Sendgrid','brand.com',FALSE,'2024-11-26 10:30:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_015','usr_001','06Y1ResADlZutwm','dev_001','app_grp_001','app_api_001','2025-01-10 10:30:00'::TIMESTAMP_LTZ,'disp_021','snd_006','cmp_005','camp_api_005','msg_var_009',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user1@example.com','Mozilla/5.0','pool_2','false','Sendgrid','brand.com',FALSE,'2025-01-10 10:30:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_016','usr_002','0MJWsStTQuYWYq7','dev_002','app_grp_001','app_api_001','2025-01-10 11:00:00'::TIMESTAMP_LTZ,'disp_022','snd_006','cmp_005','camp_api_005','msg_var_009',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user2@example.com','Gmail/2.0','pool_2','false','Sendgrid','brand.com',FALSE,'2025-01-10 11:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_017','usr_005','1OEy7FFzL9n5FTl','dev_005','app_grp_001','app_api_001','2025-01-12 12:30:00'::TIMESTAMP_LTZ,'disp_025','snd_006','cmp_005','camp_api_005','msg_var_009',NULL,NULL,NULL,NULL,NULL,'F','US','America/Los_Angeles','en','user5@example.com','AppleMail/1234','pool_2','true','Sendgrid','brand.com',FALSE,'2025-01-12 12:30:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_018','usr_006','09cW2jhmIPQ6CZ8','dev_006','app_grp_001','app_api_001','2025-06-01 09:00:00'::TIMESTAMP_LTZ,'disp_026','snd_007','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user6@example.com','Mozilla/5.0','pool_2','false','Sendgrid','brand.com',FALSE,'2025-06-01 09:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_019','usr_008','1kQ6yr6aL53RiIi','dev_008','app_grp_001','app_api_001','2025-06-02 13:30:00'::TIMESTAMP_LTZ,'disp_028','snd_007','cmp_002','camp_api_002','msg_var_004',NULL,NULL,NULL,NULL,NULL,'M','CA','America/Toronto','en','user8@example.com','Outlook/16.0','pool_2','false','Sendgrid','brand.com',FALSE,'2025-06-02 13:30:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'open_020','usr_010','1CiXHH9esPaVbPD','dev_010','app_grp_001','app_api_001','2025-06-03 15:00:00'::TIMESTAMP_LTZ,'disp_030','snd_007','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'M','US','America/Denver','en','user10@example.com','Mozilla/5.0','pool_2','false','Sendgrid','brand.com',FALSE,'2025-06-03 15:00:01'::TIMESTAMP_LTZ;

-- Email Clicks (12 rows)
INSERT INTO EMAIL_CLICKS
(ID, USER_ID, EXTERNAL_USER_ID, DEVICE_ID, APP_GROUP_ID, APP_GROUP_API_ID, TIME, DISPATCH_ID, SEND_ID, CAMPAIGN_ID, CAMPAIGN_API_ID, MESSAGE_VARIATION_API_ID, CANVAS_ID, CANVAS_API_ID, CANVAS_VARIATION_API_ID, CANVAS_STEP_API_ID, CANVAS_STEP_MESSAGE_VARIATION_API_ID, GENDER, COUNTRY, TIMEZONE, LANGUAGE, EMAIL_ADDRESS, URL, USER_AGENT, IP_POOL, LINK_ID, LINK_ALIAS, MACHINE_OPEN, ESP, FROM_DOMAIN, IS_AMP, SF_CREATED_AT)
SELECT 'click_001','usr_001','06Y1ResADlZutwm','dev_001','app_grp_001','app_api_001','2024-03-15 11:35:00'::TIMESTAMP_LTZ,'disp_001','snd_001','cmp_001','camp_api_001','msg_var_001',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user1@example.com','https://brand.com/spring-sale','Mozilla/5.0','pool_1','link_001','shop_now','false','Sendgrid','brand.com',FALSE,'2024-03-15 11:35:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'click_002','usr_002','0MJWsStTQuYWYq7','dev_002','app_grp_001','app_api_001','2024-03-15 12:10:00'::TIMESTAMP_LTZ,'disp_002','snd_001','cmp_001','camp_api_001','msg_var_001',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user2@example.com','https://brand.com/spring-sale','Mozilla/5.0','pool_1','link_001','shop_now','false','Sendgrid','brand.com',FALSE,'2024-03-15 12:10:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'click_003','usr_006','09cW2jhmIPQ6CZ8','dev_006','app_grp_001','app_api_001','2024-06-01 09:45:00'::TIMESTAMP_LTZ,'disp_006','snd_003','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user6@example.com','https://brand.com/summer-collection','Mozilla/5.0','pool_2','link_002','browse_collection','false','Sendgrid','brand.com',FALSE,'2024-06-01 09:45:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'click_004','usr_007','0PCkfnjde7Pz7Ya','dev_007','app_grp_001','app_api_001','2024-06-01 10:15:00'::TIMESTAMP_LTZ,'disp_007','snd_003','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user7@example.com','https://brand.com/summer-collection','AppleMail/1234','pool_2','link_002','browse_collection','false','Sendgrid','brand.com',FALSE,'2024-06-01 10:15:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'click_005','usr_008','1kQ6yr6aL53RiIi','dev_008','app_grp_001','app_api_001','2024-06-02 13:15:00'::TIMESTAMP_LTZ,'disp_008','snd_003','cmp_002','camp_api_002','msg_var_004',NULL,NULL,NULL,NULL,NULL,'M','CA','America/Toronto','en','user8@example.com','https://brand.com/summer-deals','Outlook/16.0','pool_2','link_003','get_deal','false','Sendgrid','brand.com',FALSE,'2024-06-02 13:15:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'click_006','usr_001','06Y1ResADlZutwm','dev_001','app_grp_001','app_api_001','2024-08-20 10:45:00'::TIMESTAMP_LTZ,'disp_011','snd_004','cmp_003','camp_api_003','msg_var_005',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user1@example.com','https://brand.com/back-to-school','Mozilla/5.0','pool_1','link_004','shop_supplies','false','Sendgrid','brand.com',FALSE,'2024-08-20 10:45:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'click_007','usr_004','1N6R4EtkRuKEjFP','dev_004','app_grp_001','app_api_001','2024-08-21 12:15:00'::TIMESTAMP_LTZ,'disp_014','snd_004','cmp_003','camp_api_003','msg_var_006',NULL,NULL,NULL,NULL,NULL,'M','UK','Europe/London','en','user4@example.com','https://brand.com/back-to-school','Outlook/16.0','pool_1','link_004','shop_supplies','false','Sendgrid','brand.com',FALSE,'2024-08-21 12:15:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'click_008','usr_006','09cW2jhmIPQ6CZ8','dev_006','app_grp_001','app_api_001','2024-11-25 09:45:00'::TIMESTAMP_LTZ,'disp_016','snd_005','cmp_004','camp_api_004','msg_var_007',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user6@example.com','https://brand.com/gift-guide','Mozilla/5.0','pool_1','link_005','view_gifts','false','Sendgrid','brand.com',FALSE,'2024-11-25 09:45:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'click_009','usr_007','0PCkfnjde7Pz7Ya','dev_007','app_grp_001','app_api_001','2024-11-25 10:15:00'::TIMESTAMP_LTZ,'disp_017','snd_005','cmp_004','camp_api_004','msg_var_007',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user7@example.com','https://brand.com/gift-guide','Gmail/2.0','pool_1','link_005','view_gifts','false','Sendgrid','brand.com',FALSE,'2024-11-25 10:15:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'click_010','usr_001','06Y1ResADlZutwm','dev_001','app_grp_001','app_api_001','2025-01-10 10:45:00'::TIMESTAMP_LTZ,'disp_021','snd_006','cmp_005','camp_api_005','msg_var_009',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user1@example.com','https://brand.com/clearance','Mozilla/5.0','pool_2','link_006','shop_clearance','false','Sendgrid','brand.com',FALSE,'2025-01-10 10:45:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'click_011','usr_002','0MJWsStTQuYWYq7','dev_002','app_grp_001','app_api_001','2025-01-10 11:15:00'::TIMESTAMP_LTZ,'disp_022','snd_006','cmp_005','camp_api_005','msg_var_009',NULL,NULL,NULL,NULL,NULL,'F','US','America/Chicago','en','user2@example.com','https://brand.com/clearance','Gmail/2.0','pool_2','link_006','shop_clearance','false','Sendgrid','brand.com',FALSE,'2025-01-10 11:15:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'click_012','usr_006','09cW2jhmIPQ6CZ8','dev_006','app_grp_001','app_api_001','2025-06-01 09:15:00'::TIMESTAMP_LTZ,'disp_026','snd_007','cmp_002','camp_api_002','msg_var_003',NULL,NULL,NULL,NULL,NULL,'M','US','America/New_York','en','user6@example.com','https://brand.com/summer-collection-2025','Mozilla/5.0','pool_2','link_007','new_arrivals','false','Sendgrid','brand.com',FALSE,'2025-06-01 09:15:01'::TIMESTAMP_LTZ;

-- Email Unsubscribes (6 rows)
INSERT INTO EMAIL_UNSUBSCRIBES
(ID, USER_ID, EXTERNAL_USER_ID, DEVICE_ID, APP_GROUP_ID, APP_GROUP_API_ID, TIME, DISPATCH_ID, SEND_ID, CAMPAIGN_ID, CAMPAIGN_API_ID, MESSAGE_VARIATION_API_ID, CANVAS_ID, CANVAS_API_ID, CANVAS_VARIATION_API_ID, CANVAS_STEP_API_ID, CANVAS_STEP_MESSAGE_VARIATION_API_ID, GENDER, COUNTRY, TIMEZONE, LANGUAGE, EMAIL_ADDRESS, IP_POOL, SF_CREATED_AT)
SELECT 'unsub_001','usr_004','1N6R4EtkRuKEjFP','dev_004','app_grp_001','app_api_001','2024-03-16 10:00:00'::TIMESTAMP_LTZ,'disp_004','snd_002','cmp_001','camp_api_001','msg_var_001',NULL,NULL,NULL,NULL,NULL,'M','UK','Europe/London','en','user4@example.com','pool_1','2024-03-16 10:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'unsub_002','usr_009','1rBWPEkCfELrJvN','dev_009','app_grp_001','app_api_001','2024-06-02 13:00:00'::TIMESTAMP_LTZ,'disp_009','snd_003','cmp_002','camp_api_002','msg_var_004',NULL,NULL,NULL,NULL,NULL,'F','UK','Europe/London','en','user9@example.com','pool_2','2024-06-02 13:00:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'unsub_003','usr_005','1OEy7FFzL9n5FTl','dev_005','app_grp_001','app_api_001','2024-08-22 11:30:00'::TIMESTAMP_LTZ,'disp_015','snd_004','cmp_003','camp_api_003','msg_var_005',NULL,NULL,NULL,NULL,NULL,'F','US','America/Los_Angeles','en','user5@example.com','pool_1','2024-08-22 11:30:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'unsub_004','usr_010','1CiXHH9esPaVbPD','dev_010','app_grp_001','app_api_001','2024-11-27 10:30:00'::TIMESTAMP_LTZ,'disp_020','snd_005','cmp_004','camp_api_004','msg_var_007',NULL,NULL,NULL,NULL,NULL,'M','US','America/Denver','en','user10@example.com','pool_1','2024-11-27 10:30:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'unsub_005','usr_003','1NQHFvWpLpo5LkC','dev_003','app_grp_001','app_api_001','2025-01-11 10:30:00'::TIMESTAMP_LTZ,'disp_023','snd_006','cmp_005','camp_api_005','msg_var_010',NULL,NULL,NULL,NULL,NULL,'F','CA','America/Toronto','en','user3@example.com','pool_2','2025-01-11 10:30:01'::TIMESTAMP_LTZ
UNION ALL SELECT 'unsub_006','usr_009','1rBWPEkCfELrJvN','dev_009','app_grp_001','app_api_001','2025-06-02 13:00:00'::TIMESTAMP_LTZ,'disp_029','snd_007','cmp_002','camp_api_002','msg_var_004',NULL,NULL,NULL,NULL,NULL,'F','UK','Europe/London','en','user9@example.com','pool_2','2025-06-02 13:00:01'::TIMESTAMP_LTZ;

-- Product Reviews (20 rows - exact data from the quickstart guide)
INSERT INTO PRODUCT_REVIEWS
    (REVIEW_ID, USER_ID, RATING, REVIEW_TEXT, PRODUCT_SENTIMENT, REVIEW_DATE, PURCHASE_LOCATION, PRODUCT_CATEGORY, ITEM_NAME)
VALUES
    ('R-1001', '06Y1ResADlZutwm', 5, 'The denim jeans fit perfectly and the quality is exceptional for the price. I wish I had bought two pairs!', 'Positive', '2026-03-01', 'Retail Store', 'Apparel', 'Denim Jeans'),
    ('R-1002', '0MJWsStTQuYWYq7', 1, 'My coffee maker stopped working after the first week. Customer service was unhelpful and the return process is lengthy.', 'Negative', '2026-03-02', 'Online', 'Home Goods', 'Coffee Maker'),
    ('R-1003', '1NQHFvWpLpo5LkC', 4, 'Love these wireless earbuds! Great sound for the price, though the charging case feels a little cheap.', 'Positive', '2026-03-03', 'App', 'Electronics', 'Wireless Earbuds'),
    ('R-1004', '1N6R4EtkRuKEjFP', 3, 'The travel guide was adequate, but definitely focused on tourist traps. Could have found better information online.', 'Neutral', '2026-03-04', 'Retail Store', 'Books', 'Travel Guide'),
    ('R-1005', '1OEy7FFzL9n5FTl', 5, 'Gorgeous leather belt. High quality leather and the buckle looks very classy. Fast shipping too!', 'Positive', '2026-03-05', 'Online', 'Accessories', 'Leather Belt'),
    ('R-1006', '09cW2jhmIPQ6CZ8', 2, 'The Desk Organizer was broken upon arrival. The plastic is very brittle. Disappointed with the packaging.', 'Negative', '2026-03-06', 'Retail Store', 'Office Supplies', 'Desk Organizer'),
    ('R-1007', '0PCkfnjde7Pz7Ya', 5, 'This portable charger is a lifesaver. Holds multiple charges and is surprisingly slim. Five stars!', 'Positive', '2026-03-07', 'App', 'Electronics', 'Portable Charger'),
    ('R-1008', '1kQ6yr6aL53RiIi', 4, 'Great comfy throw pillow, but the colour online was slightly different than in person. Still keeping it.', 'Positive', '2026-03-08', 'Online', 'Home Goods', 'Throw Pillow'),
    ('R-1009', '1rBWPEkCfELrJvN', 1, 'The blouse I ordered was completely mis-sized. Their sizing chart is inaccurate. Painful return.', 'Negative', '2026-03-09', 'Retail Store', 'Apparel', 'Women''s Blouse'),
    ('R-1010', '1CiXHH9esPaVbPD', 5, 'Fantastic graphic novel! Gripping story and beautiful artwork. I finished it in one sitting.', 'Positive', '2026-03-10', 'Online', 'Books', 'Graphic Novel'),
    ('R-1011', '2TJbTSzVuzOLCyV', 3, 'The Ballpoint Pen Set is okay. They write smoothly, but the ink runs out very quickly. Average performance.', 'Neutral', '2026-03-11', 'App', 'Office Supplies', 'Ballpoint Pen Set'),
    ('R-1012', '1nr0Sc7qqc11Yvs', 5, 'The smartwatch is incredible. Battery lasts for days, and the fitness tracking is spot-on.', 'Positive', '2026-03-12', 'Retail Store', 'Electronics', 'Smartwatch'),
    ('R-1013', '1wVK1lM7ubrkm2X', 4, 'Very stylish sunglasses. They feel durable and the lens clarity is excellent.', 'Positive', '2026-03-13', 'Online', 'Accessories', 'Sunglasses'),
    ('R-1014', '0qQjEmXLdgz60m4', 2, 'Received the wrong colour sweater. Tried to exchange it at the store, but they were sold out. Frustrating.', 'Negative', '2026-03-14', 'Retail Store', 'Apparel', 'Wool Sweater'),
    ('R-1015', '1FSTUNOW1Rvxm9x', 5, 'The bestseller novel was a phenomenal read! A true page-turner. Highly recommend this author.', 'Positive', '2026-03-15', 'Online', 'Books', 'Bestseller Novel'),
    ('R-1016', '0aAwdB6llYxSJTf', 3, 'The kettle is functional, but it''s much louder than my previous one. Neutral experience overall.', 'Neutral', '2026-03-16', 'App', 'Home Goods', 'Electric Kettle'),
    ('R-1017', '0y1lStmktDkJe2V', 1, 'The store layout was confusing and the staff seemed more interested in talking amongst themselves.', 'Negative', '2026-03-17', 'Retail Store', 'Accessories', 'Handbag'),
    ('R-1018', '0xzqZ2V5su9JSBj', 5, 'Perfect set of noise-cancelling headphones. Essential for my commute. Worth every cent.', 'Positive', '2026-03-18', 'Online', 'Electronics', 'Noise-Cancelling Headphones'),
    ('R-1019', '2TYPHX063nLHydF', 4, 'The Notebook has high quality paper. Only drawback is the cover scratches easily.', 'Positive', '2026-03-19', 'App', 'Office Supplies', 'Lined Notebook'),
    ('R-1020', '10ltT8M0ESCZD8M', 2, 'The Premium T-Shirt shrank significantly after the first wash, even following the care instructions.', 'Negative', '2026-03-20', 'Retail Store', 'Apparel', 'Premium T-Shirt');

-- =============================================================================
-- STEP 4: Create Semantic View
-- =============================================================================

CREATE OR REPLACE SEMANTIC VIEW BRAZE_ENGAGEMENT.EMAIL_DATA.CAMPAIGN_ANALYTICS_VIEW
  TABLES (
    sends AS BRAZE_ENGAGEMENT.EMAIL_DATA.EMAIL_SENDS
      PRIMARY KEY (ID)
      COMMENT = 'Email send events from Braze campaigns',

    opens AS BRAZE_ENGAGEMENT.EMAIL_DATA.EMAIL_OPENS
      PRIMARY KEY (DISPATCH_ID, EXTERNAL_USER_ID)
      COMMENT = 'Email open events from Braze campaigns',

    clicks AS BRAZE_ENGAGEMENT.EMAIL_DATA.EMAIL_CLICKS
      PRIMARY KEY (DISPATCH_ID, EXTERNAL_USER_ID)
      COMMENT = 'Email click events from Braze campaigns',

    unsubs AS BRAZE_ENGAGEMENT.EMAIL_DATA.EMAIL_UNSUBSCRIBES
      PRIMARY KEY (DISPATCH_ID, EXTERNAL_USER_ID)
      COMMENT = 'Email unsubscribe events from Braze campaigns',

    campaigns AS BRAZE_ENGAGEMENT.EMAIL_DATA.CAMPAIGN_CHANGELOGS
      PRIMARY KEY (API_ID)
      COMMENT = 'Campaign metadata and changelog information'
  )

  RELATIONSHIPS (
    sends(CAMPAIGN_API_ID) REFERENCES campaigns(API_ID),
    opens(CAMPAIGN_API_ID) REFERENCES campaigns(API_ID),
    clicks(CAMPAIGN_API_ID) REFERENCES campaigns(API_ID),
    unsubs(CAMPAIGN_API_ID) REFERENCES campaigns(API_ID)
  )

  DIMENSIONS (
    sends.send_time AS sends.TIME
      COMMENT = 'Timestamp when the email was sent',
    sends.timezone AS sends.TIMEZONE
      COMMENT = 'Timezone of the recipient',
    sends.gender AS sends.GENDER
      COMMENT = 'Gender of the recipient',
    sends.external_user_id AS sends.EXTERNAL_USER_ID
      COMMENT = 'External user identifier',
    sends.dispatch_id AS sends.DISPATCH_ID
      COMMENT = 'Unique dispatch identifier',
    sends.campaign_api_id AS sends.CAMPAIGN_API_ID
      COMMENT = 'Campaign API identifier',
    sends.message_variation_api_id AS sends.MESSAGE_VARIATION_API_ID
      COMMENT = 'Message variation API identifier',

    opens.open_time AS opens.TIME
      COMMENT = 'Timestamp when the email was opened',
    opens.timezone AS opens.TIMEZONE
      COMMENT = 'Timezone of the recipient',
    opens.gender AS opens.GENDER
      COMMENT = 'Gender of the recipient',
    opens.external_user_id AS opens.EXTERNAL_USER_ID
      COMMENT = 'External user identifier',
    opens.dispatch_id AS opens.DISPATCH_ID
      COMMENT = 'Unique dispatch identifier',
    opens.campaign_api_id AS opens.CAMPAIGN_API_ID
      COMMENT = 'Campaign API identifier',

    clicks.click_time AS clicks.TIME
      COMMENT = 'Timestamp when the email link was clicked',
    clicks.timezone AS clicks.TIMEZONE
      COMMENT = 'Timezone of the recipient',
    clicks.gender AS clicks.GENDER
      COMMENT = 'Gender of the recipient',
    clicks.external_user_id AS clicks.EXTERNAL_USER_ID
      COMMENT = 'External user identifier',
    clicks.dispatch_id AS clicks.DISPATCH_ID
      COMMENT = 'Unique dispatch identifier',
    clicks.campaign_api_id AS clicks.CAMPAIGN_API_ID
      COMMENT = 'Campaign API identifier',
    clicks.url AS clicks.URL
      COMMENT = 'URL that was clicked',
    clicks.link_alias AS clicks.LINK_ALIAS
      COMMENT = 'Alias for the clicked link',

    unsubs.unsub_time AS unsubs.TIME
      COMMENT = 'Timestamp when user unsubscribed',
    unsubs.timezone AS unsubs.TIMEZONE
      COMMENT = 'Timezone of the recipient',
    unsubs.gender AS unsubs.GENDER
      COMMENT = 'Gender of the recipient',
    unsubs.external_user_id AS unsubs.EXTERNAL_USER_ID
      COMMENT = 'External user identifier',
    unsubs.dispatch_id AS unsubs.DISPATCH_ID
      COMMENT = 'Unique dispatch identifier',
    unsubs.campaign_api_id AS unsubs.CAMPAIGN_API_ID
      COMMENT = 'Campaign API identifier',

    campaigns.campaign_name AS campaigns.NAME
      COMMENT = 'Name of the campaign',
    campaigns.api_id AS campaigns.API_ID
      COMMENT = 'Unique API identifier for the campaign'
  )

  METRICS (
    sends.total_sends AS COUNT(sends.ID)
      COMMENT = 'Total number of emails sent',
    sends.unique_sends AS COUNT(DISTINCT sends.EXTERNAL_USER_ID)
      COMMENT = 'Number of unique users who received emails',

    opens.total_opens AS COUNT(opens.ID)
      COMMENT = 'Total number of email opens',
    opens.unique_openers AS COUNT(DISTINCT opens.EXTERNAL_USER_ID)
      COMMENT = 'Number of unique users who opened emails',

    clicks.total_clicks AS COUNT(clicks.ID)
      COMMENT = 'Total number of email clicks',
    clicks.unique_clickers AS COUNT(DISTINCT clicks.EXTERNAL_USER_ID)
      COMMENT = 'Number of unique users who clicked',

    unsubs.total_unsubs AS COUNT(unsubs.ID)
      COMMENT = 'Total number of unsubscribes',
    unsubs.unique_unsubs AS COUNT(DISTINCT unsubs.EXTERNAL_USER_ID)
      COMMENT = 'Number of unique users who unsubscribed'
  )

  COMMENT = 'Semantic view for Braze email engagement analytics including sends, opens, clicks, and unsubscribes'

  AI_SQL_GENERATION '
- "Engagement" is defined as opens or clicks
- "Success" is defined as opens or clicks
- This dataset contains email engagement data spanning from June 2023 through June 2025
- When suggesting time-based queries, use specific date ranges like "in 2024", "in 2025", "in June 2025", "in the first half of 2025", or "between January and June 2025"
- Avoid suggesting queries with "last month", "this month", or "recent" timeframes since the data has a fixed range ending in June 2025
- The most recent data available is from June 2025, so queries should reference that timeframe or earlier periods within the dataset range
- When users ask about recent performance, interpret this as referring to the most recent data available (June 2025 or late 2024/early 2025)
';

-- Verify semantic view
SHOW SEMANTIC VIEWS IN SCHEMA BRAZE_ENGAGEMENT.EMAIL_DATA;

-- =============================================================================
-- STEP 5: Create Cortex Search Service
-- =============================================================================

CREATE OR REPLACE CORTEX SEARCH SERVICE BRAZE_ENGAGEMENT.EMAIL_DATA.PRODUCT_REVIEWS_SEARCH
  ON REVIEW_TEXT
  ATTRIBUTES RATING, PRODUCT_SENTIMENT, PURCHASE_LOCATION, PRODUCT_CATEGORY, ITEM_NAME
  WAREHOUSE = COMPUTE_WH
  TARGET_LAG = '1 hour'
  AS (
    SELECT
        REVIEW_ID,
        USER_ID,
        RATING,
        REVIEW_TEXT,
        PRODUCT_SENTIMENT,
        REVIEW_DATE,
        PURCHASE_LOCATION,
        PRODUCT_CATEGORY,
        ITEM_NAME
    FROM BRAZE_ENGAGEMENT.EMAIL_DATA.PRODUCT_REVIEWS
  );

-- Verify search service
SHOW CORTEX SEARCH SERVICES IN SCHEMA BRAZE_ENGAGEMENT.EMAIL_DATA;

-- =============================================================================
-- STEP 6: Verification Queries
-- =============================================================================

SELECT 'CAMPAIGN_CHANGELOGS' AS TABLE_NAME, COUNT(*) AS ROW_COUNT FROM BRAZE_ENGAGEMENT.EMAIL_DATA.CAMPAIGN_CHANGELOGS
UNION ALL SELECT 'EMAIL_SENDS', COUNT(*) FROM BRAZE_ENGAGEMENT.EMAIL_DATA.EMAIL_SENDS
UNION ALL SELECT 'EMAIL_OPENS', COUNT(*) FROM BRAZE_ENGAGEMENT.EMAIL_DATA.EMAIL_OPENS
UNION ALL SELECT 'EMAIL_CLICKS', COUNT(*) FROM BRAZE_ENGAGEMENT.EMAIL_DATA.EMAIL_CLICKS
UNION ALL SELECT 'EMAIL_UNSUBSCRIBES', COUNT(*) FROM BRAZE_ENGAGEMENT.EMAIL_DATA.EMAIL_UNSUBSCRIBES
UNION ALL SELECT 'PRODUCT_REVIEWS', COUNT(*) FROM BRAZE_ENGAGEMENT.EMAIL_DATA.PRODUCT_REVIEWS;

-- Test Cortex Search
SELECT PARSE_JSON(
  SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
      'BRAZE_ENGAGEMENT.EMAIL_DATA.PRODUCT_REVIEWS_SEARCH',
      '{
         "query": "electronics quality",
         "columns": ["REVIEW_TEXT", "ITEM_NAME", "PRODUCT_SENTIMENT"],
         "limit": 3
      }'
  )
)['results'] as results;

-- =============================================================================
-- STEP 7: Snowflake Intelligence Agent (Manual - do this in Snowsight UI)
-- =============================================================================
-- 1. Navigate to AI & ML > Snowflake Intelligence
-- 2. Click + New Agent
-- 3. Name: Marketing Analytics Agent
-- 4. Description: An AI assistant that helps marketers analyze email campaign
--    performance and customer product reviews to optimize marketing strategies.
-- 5. Add Tool 1 (Cortex Analyst):
--    - Semantic View: BRAZE_ENGAGEMENT.EMAIL_DATA.CAMPAIGN_ANALYTICS_VIEW
-- 6. Add Tool 2 (Cortex Search):
--    - Search Service: BRAZE_ENGAGEMENT.EMAIL_DATA.PRODUCT_REVIEWS_SEARCH
--    - Max results: 5
--    - ID column: REVIEW_ID
--    - Title column: REVIEW_TEXT
--    - Filters: PRODUCT_CATEGORY, PRODUCT_SENTIMENT, RATING, PURCHASE_LOCATION
-- 7. Click Save
