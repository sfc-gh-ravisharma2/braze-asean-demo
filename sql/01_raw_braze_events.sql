-- =============================================================================
-- 01_raw_braze_events.sql — Simulated Braze Data Share (Currents/Data Sharing)
-- Represents what flows FROM Braze INTO Snowflake via Secure Data Sharing
-- =============================================================================

USE DATABASE BRAZE_ASEAN_DEMO;
USE SCHEMA RAW;

-- Braze Campaign Metadata
CREATE OR REPLACE TABLE BRAZE_CAMPAIGN_METADATA (
    CAMPAIGN_ID VARCHAR(50) PRIMARY KEY,
    CAMPAIGN_NAME VARCHAR(200),
    CHANNEL VARCHAR(50),
    TAGS ARRAY,
    CREATED_AT TIMESTAMP_LTZ,
    UPDATED_AT TIMESTAMP_LTZ,
    IS_ACTIVE BOOLEAN
);

INSERT INTO BRAZE_CAMPAIGN_METADATA
SELECT 'camp_001', 'Lunar New Year VIP Watch Collection', 'email', ARRAY_CONSTRUCT('luxury','watches','CNY','VIP'), '2025-01-15 08:00:00'::TIMESTAMP_LTZ, '2025-01-20 08:00:00'::TIMESTAMP_LTZ, TRUE
UNION ALL SELECT 'camp_002', 'Mid-Year Gaming Chair Sale', 'push', ARRAY_CONSTRUCT('gaming','furniture','sale','mid-year'), '2025-06-01 08:00:00'::TIMESTAMP_LTZ, '2025-06-15 08:00:00'::TIMESTAMP_LTZ, TRUE
UNION ALL SELECT 'camp_003', 'Premium Coffee Loyalty Rewards', 'email', ARRAY_CONSTRUCT('coffee','loyalty','rewards'), '2025-03-01 08:00:00'::TIMESTAMP_LTZ, '2025-03-10 08:00:00'::TIMESTAMP_LTZ, TRUE
UNION ALL SELECT 'camp_004', 'Back-to-School Electronics', 'push', ARRAY_CONSTRUCT('electronics','school','promotion'), '2025-08-01 08:00:00'::TIMESTAMP_LTZ, '2025-08-20 08:00:00'::TIMESTAMP_LTZ, TRUE
UNION ALL SELECT 'camp_005', 'Singapore GP Exclusive Offers', 'email', ARRAY_CONSTRUCT('SGP','exclusive','luxury','event'), '2025-09-15 08:00:00'::TIMESTAMP_LTZ, '2025-10-01 08:00:00'::TIMESTAMP_LTZ, TRUE
UNION ALL SELECT 'camp_006', '11.11 Double Day Flash Sale', 'push', ARRAY_CONSTRUCT('flash-sale','11.11','all-categories'), '2025-11-01 08:00:00'::TIMESTAMP_LTZ, '2025-11-12 08:00:00'::TIMESTAMP_LTZ, TRUE
UNION ALL SELECT 'camp_007', 'Christmas Gift Guide - Luxury Edition', 'email', ARRAY_CONSTRUCT('christmas','gifting','luxury','seasonal'), '2025-12-01 08:00:00'::TIMESTAMP_LTZ, '2025-12-25 08:00:00'::TIMESTAMP_LTZ, TRUE
UNION ALL SELECT 'camp_008', 'New Year Win-Back Campaign', 'email', ARRAY_CONSTRUCT('win-back','lapsed','new-year'), '2026-01-02 08:00:00'::TIMESTAMP_LTZ, '2026-01-15 08:00:00'::TIMESTAMP_LTZ, TRUE
UNION ALL SELECT 'camp_009', 'Valentines Day Premium Gifting', 'push', ARRAY_CONSTRUCT('valentines','gifting','premium'), '2026-02-01 08:00:00'::TIMESTAMP_LTZ, '2026-02-14 08:00:00'::TIMESTAMP_LTZ, TRUE
UNION ALL SELECT 'camp_010', 'Mothers Day Appreciation', 'email', ARRAY_CONSTRUCT('mothers-day','appreciation','luxury'), '2026-04-20 08:00:00'::TIMESTAMP_LTZ, '2026-05-10 08:00:00'::TIMESTAMP_LTZ, TRUE;

-- Braze Users (5000 users across ASEAN)
CREATE OR REPLACE TABLE BRAZE_USERS (
    EXTERNAL_USER_ID VARCHAR(50) PRIMARY KEY,
    EMAIL VARCHAR(200),
    FIRST_NAME VARCHAR(100),
    LAST_NAME VARCHAR(100),
    COUNTRY VARCHAR(5),
    CITY VARCHAR(100),
    PHONE VARCHAR(20),
    LANGUAGE VARCHAR(10),
    TIMEZONE VARCHAR(50),
    PUSH_ENABLED BOOLEAN,
    EMAIL_SUBSCRIBE VARCHAR(20),
    CREATED_AT TIMESTAMP_LTZ,
    LAST_ACTIVE_AT TIMESTAMP_LTZ,
    CUSTOM_ATTRIBUTES VARIANT
);

INSERT INTO BRAZE_USERS
SELECT
    'cust_' || LPAD(SEQ4()::VARCHAR, 5, '0') AS EXTERNAL_USER_ID,
    'user' || SEQ4() || '@' || 
        CASE MOD(SEQ4(), 5) WHEN 0 THEN 'gmail.com' WHEN 1 THEN 'yahoo.com' WHEN 2 THEN 'hotmail.com' WHEN 3 THEN 'outlook.sg' ELSE 'live.com' END AS EMAIL,
    CASE MOD(SEQ4(), 20)
        WHEN 0 THEN 'Wei Ming' WHEN 1 THEN 'Siti' WHEN 2 THEN 'Raj' WHEN 3 THEN 'Aiko'
        WHEN 4 THEN 'Muhammad' WHEN 5 THEN 'Li Hua' WHEN 6 THEN 'Priya' WHEN 7 THEN 'Tanaka'
        WHEN 8 THEN 'Nurul' WHEN 9 THEN 'Chen' WHEN 10 THEN 'Dewi' WHEN 11 THEN 'Kim'
        WHEN 12 THEN 'Arjun' WHEN 13 THEN 'Mei Lin' WHEN 14 THEN 'Ahmad' WHEN 15 THEN 'Sakura'
        WHEN 16 THEN 'Putri' WHEN 17 THEN 'James' WHEN 18 THEN 'Sarah' ELSE 'David'
    END AS FIRST_NAME,
    CASE MOD(SEQ4(), 15)
        WHEN 0 THEN 'Tan' WHEN 1 THEN 'Lee' WHEN 2 THEN 'Wong' WHEN 3 THEN 'Lim'
        WHEN 4 THEN 'Ng' WHEN 5 THEN 'Kumar' WHEN 6 THEN 'Sato' WHEN 7 THEN 'Abdullah'
        WHEN 8 THEN 'Patel' WHEN 9 THEN 'Suzuki' WHEN 10 THEN 'Nguyen' WHEN 11 THEN 'Park'
        WHEN 12 THEN 'Chen' WHEN 13 THEN 'Ong' ELSE 'Teo'
    END AS LAST_NAME,
    CASE 
        WHEN MOD(SEQ4(), 100) < 40 THEN 'SG'
        WHEN MOD(SEQ4(), 100) < 60 THEN 'MY'
        WHEN MOD(SEQ4(), 100) < 75 THEN 'TH'
        WHEN MOD(SEQ4(), 100) < 88 THEN 'ID'
        ELSE 'PH'
    END AS COUNTRY,
    CASE 
        WHEN MOD(SEQ4(), 100) < 40 THEN 
            CASE MOD(SEQ4(), 4) WHEN 0 THEN 'Singapore' WHEN 1 THEN 'Singapore' WHEN 2 THEN 'Singapore' ELSE 'Singapore' END
        WHEN MOD(SEQ4(), 100) < 60 THEN 
            CASE MOD(SEQ4(), 3) WHEN 0 THEN 'Kuala Lumpur' WHEN 1 THEN 'Penang' ELSE 'Johor Bahru' END
        WHEN MOD(SEQ4(), 100) < 75 THEN 
            CASE MOD(SEQ4(), 2) WHEN 0 THEN 'Bangkok' ELSE 'Chiang Mai' END
        WHEN MOD(SEQ4(), 100) < 88 THEN 
            CASE MOD(SEQ4(), 2) WHEN 0 THEN 'Jakarta' ELSE 'Bali' END
        ELSE 
            CASE MOD(SEQ4(), 2) WHEN 0 THEN 'Manila' ELSE 'Cebu' END
    END AS CITY,
    '+65' || LPAD((UNIFORM(80000000, 99999999, RANDOM()))::VARCHAR, 8, '0') AS PHONE,
    CASE 
        WHEN MOD(SEQ4(), 100) < 40 THEN 'en'
        WHEN MOD(SEQ4(), 100) < 60 THEN 'ms'
        WHEN MOD(SEQ4(), 100) < 75 THEN 'th'
        WHEN MOD(SEQ4(), 100) < 88 THEN 'id'
        ELSE 'en'
    END AS LANGUAGE,
    CASE 
        WHEN MOD(SEQ4(), 100) < 40 THEN 'Asia/Singapore'
        WHEN MOD(SEQ4(), 100) < 60 THEN 'Asia/Kuala_Lumpur'
        WHEN MOD(SEQ4(), 100) < 75 THEN 'Asia/Bangkok'
        WHEN MOD(SEQ4(), 100) < 88 THEN 'Asia/Jakarta'
        ELSE 'Asia/Manila'
    END AS TIMEZONE,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 75 THEN TRUE ELSE FALSE END AS PUSH_ENABLED,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 85 THEN 'opted_in' ELSE 'unsubscribed' END AS EMAIL_SUBSCRIBE,
    DATEADD('day', -UNIFORM(90, 730, RANDOM()), CURRENT_TIMESTAMP()) AS CREATED_AT,
    DATEADD('day', -UNIFORM(0, 60, RANDOM()), CURRENT_TIMESTAMP()) AS LAST_ACTIVE_AT,
    OBJECT_CONSTRUCT(
        'loyalty_tier', CASE MOD(SEQ4(), 10) WHEN 0 THEN 'Platinum' WHEN 1 THEN 'Platinum' WHEN 2 THEN 'Gold' WHEN 3 THEN 'Gold' WHEN 4 THEN 'Gold' ELSE 'Silver' END,
        'preferred_category', CASE MOD(SEQ4(), 5) WHEN 0 THEN 'Watches' WHEN 1 THEN 'Gaming Furniture' WHEN 2 THEN 'Coffee & Tea' WHEN 3 THEN 'Electronics' ELSE 'Home Appliances' END,
        'app_installed', CASE WHEN UNIFORM(0, 100, RANDOM()) < 65 THEN TRUE ELSE FALSE END
    ) AS CUSTOM_ATTRIBUTES
FROM TABLE(GENERATOR(ROWCOUNT => 5000));

-- Braze Email Events (sends, opens, clicks — ~50K rows)
CREATE OR REPLACE TABLE BRAZE_EMAIL_EVENTS (
    EVENT_ID VARCHAR(50),
    EXTERNAL_USER_ID VARCHAR(50),
    CAMPAIGN_ID VARCHAR(50),
    EVENT_TYPE VARCHAR(20),
    EVENT_TIME TIMESTAMP_LTZ,
    EMAIL_ADDRESS VARCHAR(200),
    LINK_URL VARCHAR(500),
    USER_AGENT VARCHAR(500),
    MACHINE_OPEN BOOLEAN,
    SF_CREATED_AT TIMESTAMP_LTZ
);

INSERT INTO BRAZE_EMAIL_EVENTS
SELECT
    'email_evt_' || SEQ4() AS EVENT_ID,
    'cust_' || LPAD(UNIFORM(1, 5000, RANDOM())::VARCHAR, 5, '0') AS EXTERNAL_USER_ID,
    'camp_' || LPAD(
        CASE 
            WHEN UNIFORM(0, 100, RANDOM()) < 15 THEN 1
            WHEN UNIFORM(0, 100, RANDOM()) < 30 THEN 3
            WHEN UNIFORM(0, 100, RANDOM()) < 45 THEN 5
            WHEN UNIFORM(0, 100, RANDOM()) < 60 THEN 7
            WHEN UNIFORM(0, 100, RANDOM()) < 75 THEN 8
            ELSE 10
        END::VARCHAR, 3, '0') AS CAMPAIGN_ID,
    CASE 
        WHEN UNIFORM(0, 100, RANDOM()) < 50 THEN 'send'
        WHEN UNIFORM(0, 100, RANDOM()) < 80 THEN 'open'
        WHEN UNIFORM(0, 100, RANDOM()) < 95 THEN 'click'
        ELSE 'bounce'
    END AS EVENT_TYPE,
    DATEADD('minute', -UNIFORM(0, 700000, RANDOM()), CURRENT_TIMESTAMP()) AS EVENT_TIME,
    'user' || UNIFORM(1, 5000, RANDOM()) || '@gmail.com' AS EMAIL_ADDRESS,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 30 THEN 'https://shop.luxuryasean.com/collection/' || UNIFORM(1, 200, RANDOM())::VARCHAR ELSE NULL END AS LINK_URL,
    CASE MOD(UNIFORM(0, 100, RANDOM()), 4) WHEN 0 THEN 'Mozilla/5.0 (iPhone)' WHEN 1 THEN 'Mozilla/5.0 (Android)' WHEN 2 THEN 'AppleMail/3' ELSE 'Gmail/2.0' END AS USER_AGENT,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 15 THEN TRUE ELSE FALSE END AS MACHINE_OPEN,
    CURRENT_TIMESTAMP() AS SF_CREATED_AT
FROM TABLE(GENERATOR(ROWCOUNT => 50000));

-- Braze Push Events (~30K rows)
CREATE OR REPLACE TABLE BRAZE_PUSH_EVENTS (
    EVENT_ID VARCHAR(50),
    EXTERNAL_USER_ID VARCHAR(50),
    CAMPAIGN_ID VARCHAR(50),
    EVENT_TYPE VARCHAR(20),
    EVENT_TIME TIMESTAMP_LTZ,
    PLATFORM VARCHAR(20),
    DEVICE_MODEL VARCHAR(100),
    SF_CREATED_AT TIMESTAMP_LTZ
);

INSERT INTO BRAZE_PUSH_EVENTS
SELECT
    'push_evt_' || SEQ4() AS EVENT_ID,
    'cust_' || LPAD(UNIFORM(1, 5000, RANDOM())::VARCHAR, 5, '0') AS EXTERNAL_USER_ID,
    'camp_' || LPAD(
        CASE 
            WHEN UNIFORM(0, 100, RANDOM()) < 20 THEN 2
            WHEN UNIFORM(0, 100, RANDOM()) < 40 THEN 4
            WHEN UNIFORM(0, 100, RANDOM()) < 60 THEN 6
            WHEN UNIFORM(0, 100, RANDOM()) < 80 THEN 9
            ELSE 6
        END::VARCHAR, 3, '0') AS CAMPAIGN_ID,
    CASE 
        WHEN UNIFORM(0, 100, RANDOM()) < 55 THEN 'send'
        WHEN UNIFORM(0, 100, RANDOM()) < 85 THEN 'open'
        ELSE 'conversion'
    END AS EVENT_TYPE,
    DATEADD('minute', -UNIFORM(0, 700000, RANDOM()), CURRENT_TIMESTAMP()) AS EVENT_TIME,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 55 THEN 'ios' ELSE 'android' END AS PLATFORM,
    CASE MOD(UNIFORM(0, 100, RANDOM()), 5) WHEN 0 THEN 'iPhone 15 Pro' WHEN 1 THEN 'Samsung S24' WHEN 2 THEN 'iPhone 14' WHEN 3 THEN 'Pixel 8' ELSE 'OnePlus 12' END AS DEVICE_MODEL,
    CURRENT_TIMESTAMP() AS SF_CREATED_AT
FROM TABLE(GENERATOR(ROWCOUNT => 30000));

-- Braze Canvas Events (~20K rows)
CREATE OR REPLACE TABLE BRAZE_CANVAS_EVENTS (
    EVENT_ID VARCHAR(50),
    EXTERNAL_USER_ID VARCHAR(50),
    CANVAS_ID VARCHAR(50),
    CANVAS_NAME VARCHAR(200),
    STEP_NAME VARCHAR(200),
    EVENT_TYPE VARCHAR(30),
    EVENT_TIME TIMESTAMP_LTZ,
    CONVERSION_EVENT VARCHAR(100),
    REVENUE_AMOUNT NUMBER(10,2),
    SF_CREATED_AT TIMESTAMP_LTZ
);

INSERT INTO BRAZE_CANVAS_EVENTS
SELECT
    'canvas_evt_' || SEQ4() AS EVENT_ID,
    'cust_' || LPAD(UNIFORM(1, 5000, RANDOM())::VARCHAR, 5, '0') AS EXTERNAL_USER_ID,
    'canvas_' || LPAD(UNIFORM(1, 5, RANDOM())::VARCHAR, 3, '0') AS CANVAS_ID,
    CASE UNIFORM(1, 5, RANDOM())
        WHEN 1 THEN 'Welcome Journey - Luxury Onboarding'
        WHEN 2 THEN 'Churn Prevention - High Value'
        WHEN 3 THEN 'Post-Purchase Upsell'
        WHEN 4 THEN 'Birthday VIP Treatment'
        ELSE 'Re-engagement Win-Back'
    END AS CANVAS_NAME,
    CASE UNIFORM(1, 4, RANDOM())
        WHEN 1 THEN 'Initial Email'
        WHEN 2 THEN 'Follow-up Push'
        WHEN 3 THEN 'SMS Reminder'
        ELSE 'Final Offer'
    END AS STEP_NAME,
    CASE 
        WHEN UNIFORM(0, 100, RANDOM()) < 40 THEN 'entry'
        WHEN UNIFORM(0, 100, RANDOM()) < 70 THEN 'step_advance'
        WHEN UNIFORM(0, 100, RANDOM()) < 90 THEN 'conversion'
        ELSE 'exit'
    END AS EVENT_TYPE,
    DATEADD('minute', -UNIFORM(0, 500000, RANDOM()), CURRENT_TIMESTAMP()) AS EVENT_TIME,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 25 THEN 'purchase' ELSE NULL END AS CONVERSION_EVENT,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 25 THEN UNIFORM(50, 5000, RANDOM())::NUMBER(10,2) ELSE NULL END AS REVENUE_AMOUNT,
    CURRENT_TIMESTAMP() AS SF_CREATED_AT
FROM TABLE(GENERATOR(ROWCOUNT => 20000));
