-- =============================================================================
-- 02_raw_first_party.sql — First-Party Data (POS, CRM, Web, App, Catalog)
-- Represents internal data that merges with Braze engagement data
-- =============================================================================

USE DATABASE BRAZE_ASEAN_DEMO;
USE SCHEMA RAW;

-- Product Catalog (200 SKUs across 5 categories)
CREATE OR REPLACE TABLE PRODUCT_CATALOG (
    PRODUCT_ID VARCHAR(20) PRIMARY KEY,
    PRODUCT_NAME VARCHAR(200),
    CATEGORY VARCHAR(50),
    BRAND VARCHAR(100),
    PRICE NUMBER(10,2),
    PRICE_TIER VARCHAR(20),
    IS_ACTIVE BOOLEAN
);

INSERT INTO PRODUCT_CATALOG
SELECT
    'SKU_' || LPAD(SEQ4()::VARCHAR, 4, '0') AS PRODUCT_ID,
    CASE MOD(SEQ4(), 5)
        WHEN 0 THEN CASE MOD(SEQ4(), 8) WHEN 0 THEN 'Rolex Submariner' WHEN 1 THEN 'Omega Seamaster' WHEN 2 THEN 'TAG Heuer Carrera' WHEN 3 THEN 'Cartier Santos' WHEN 4 THEN 'IWC Portugieser' WHEN 5 THEN 'Patek Philippe Nautilus' WHEN 6 THEN 'AP Royal Oak' ELSE 'Tudor Black Bay' END
        WHEN 1 THEN CASE MOD(SEQ4(), 8) WHEN 0 THEN 'Secretlab TITAN Evo' WHEN 1 THEN 'Herman Miller Aeron' WHEN 2 THEN 'Secretlab Magnus Desk' WHEN 3 THEN 'Steelcase Gesture' WHEN 4 THEN 'Secretlab NEUE Chair' WHEN 5 THEN 'L-Shape Gaming Desk' WHEN 6 THEN 'Monitor Arm Pro' ELSE 'Ergonomic Footrest' END
        WHEN 2 THEN CASE MOD(SEQ4(), 8) WHEN 0 THEN 'Single Origin Ethiopia' WHEN 1 THEN 'Premium Matcha Set' WHEN 2 THEN 'Cold Brew Subscription' WHEN 3 THEN 'Oolong Tea Collection' WHEN 4 THEN 'Espresso Machine Pro' WHEN 5 THEN 'Pour Over Kit' WHEN 6 THEN 'Tea Ceremony Set' ELSE 'Coffee Bean Gift Box' END
        WHEN 3 THEN CASE MOD(SEQ4(), 8) WHEN 0 THEN 'MacBook Pro 16' WHEN 1 THEN 'Sony WH-1000XM5' WHEN 2 THEN 'iPad Pro 13' WHEN 3 THEN 'Samsung 4K Monitor' WHEN 4 THEN 'Dyson V15 Detect' WHEN 5 THEN 'AirPods Pro Max' WHEN 6 THEN 'PS5 Pro Bundle' ELSE 'Nintendo Switch OLED' END
        ELSE CASE MOD(SEQ4(), 8) WHEN 0 THEN 'Dyson Purifier Cool' WHEN 1 THEN 'SharkNinja Air Fryer' WHEN 2 THEN 'Vitamix A3500' WHEN 3 THEN 'Breville Oracle Espresso' WHEN 4 THEN 'Philips Hue Starter' WHEN 5 THEN 'iRobot Roomba j9+' WHEN 6 THEN 'Dyson Airwrap' ELSE 'SharkNinja Blender Pro' END
    END || ' ' || CASE WHEN MOD(SEQ4(), 3) = 0 THEN '(Limited Ed.)' ELSE '' END AS PRODUCT_NAME,
    CASE MOD(SEQ4(), 5) WHEN 0 THEN 'Watches' WHEN 1 THEN 'Gaming Furniture' WHEN 2 THEN 'Coffee & Tea' WHEN 3 THEN 'Electronics' ELSE 'Home Appliances' END AS CATEGORY,
    CASE MOD(SEQ4(), 5)
        WHEN 0 THEN CASE MOD(SEQ4(), 4) WHEN 0 THEN 'Rolex' WHEN 1 THEN 'Omega' WHEN 2 THEN 'TAG Heuer' ELSE 'Cartier' END
        WHEN 1 THEN CASE MOD(SEQ4(), 3) WHEN 0 THEN 'Secretlab' WHEN 1 THEN 'Herman Miller' ELSE 'Steelcase' END
        WHEN 2 THEN CASE MOD(SEQ4(), 3) WHEN 0 THEN 'Coffee Bean' WHEN 1 THEN 'TWG Tea' ELSE 'Nespresso' END
        WHEN 3 THEN CASE MOD(SEQ4(), 4) WHEN 0 THEN 'Apple' WHEN 1 THEN 'Sony' WHEN 2 THEN 'Samsung' ELSE 'Dyson' END
        ELSE CASE MOD(SEQ4(), 3) WHEN 0 THEN 'Dyson' WHEN 1 THEN 'SharkNinja' ELSE 'Breville' END
    END AS BRAND,
    CASE MOD(SEQ4(), 5)
        WHEN 0 THEN UNIFORM(3000, 50000, RANDOM())::NUMBER(10,2)
        WHEN 1 THEN UNIFORM(500, 3000, RANDOM())::NUMBER(10,2)
        WHEN 2 THEN UNIFORM(20, 500, RANDOM())::NUMBER(10,2)
        WHEN 3 THEN UNIFORM(200, 5000, RANDOM())::NUMBER(10,2)
        ELSE UNIFORM(100, 2000, RANDOM())::NUMBER(10,2)
    END AS PRICE,
    CASE 
        WHEN PRICE > 5000 THEN 'Ultra Premium'
        WHEN PRICE > 2000 THEN 'Premium'
        WHEN PRICE > 500 THEN 'Mid-Range'
        ELSE 'Accessible'
    END AS PRICE_TIER,
    TRUE AS IS_ACTIVE
FROM TABLE(GENERATOR(ROWCOUNT => 200));

-- CRM Profiles (5000 customers matching Braze users)
CREATE OR REPLACE TABLE CRM_PROFILES (
    CUSTOMER_ID VARCHAR(50) PRIMARY KEY,
    FULL_NAME VARCHAR(200),
    DATE_OF_BIRTH DATE,
    GENDER VARCHAR(10),
    LOYALTY_TIER VARCHAR(20),
    LOYALTY_POINTS NUMBER(10,0),
    SIGNUP_DATE DATE,
    PREFERRED_STORE VARCHAR(100),
    LIFETIME_VALUE NUMBER(12,2),
    REFERRAL_SOURCE VARCHAR(50)
);

INSERT INTO CRM_PROFILES
SELECT
    'cust_' || LPAD(SEQ4()::VARCHAR, 5, '0') AS CUSTOMER_ID,
    u.FIRST_NAME || ' ' || u.LAST_NAME AS FULL_NAME,
    DATEADD('year', -UNIFORM(22, 65, RANDOM()), CURRENT_DATE()) AS DATE_OF_BIRTH,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 48 THEN 'Male' WHEN UNIFORM(0, 100, RANDOM()) < 96 THEN 'Female' ELSE 'Other' END AS GENDER,
    CASE 
        WHEN MOD(SEQ4(), 10) < 2 THEN 'Platinum'
        WHEN MOD(SEQ4(), 10) < 5 THEN 'Gold'
        WHEN MOD(SEQ4(), 10) < 8 THEN 'Silver'
        ELSE 'Bronze'
    END AS LOYALTY_TIER,
    CASE 
        WHEN MOD(SEQ4(), 10) < 2 THEN UNIFORM(50000, 200000, RANDOM())
        WHEN MOD(SEQ4(), 10) < 5 THEN UNIFORM(15000, 50000, RANDOM())
        WHEN MOD(SEQ4(), 10) < 8 THEN UNIFORM(3000, 15000, RANDOM())
        ELSE UNIFORM(500, 3000, RANDOM())
    END AS LOYALTY_POINTS,
    DATEADD('day', -UNIFORM(90, 1095, RANDOM()), CURRENT_DATE()) AS SIGNUP_DATE,
    CASE MOD(SEQ4(), 5) WHEN 0 THEN 'ION Orchard' WHEN 1 THEN 'Marina Bay Sands' WHEN 2 THEN 'Jewel Changi' WHEN 3 THEN 'VivoCity' ELSE 'Paragon' END AS PREFERRED_STORE,
    CASE 
        WHEN MOD(SEQ4(), 10) < 2 THEN UNIFORM(20000, 150000, RANDOM())::NUMBER(12,2)
        WHEN MOD(SEQ4(), 10) < 5 THEN UNIFORM(5000, 20000, RANDOM())::NUMBER(12,2)
        WHEN MOD(SEQ4(), 10) < 8 THEN UNIFORM(1000, 5000, RANDOM())::NUMBER(12,2)
        ELSE UNIFORM(100, 1000, RANDOM())::NUMBER(12,2)
    END AS LIFETIME_VALUE,
    CASE MOD(SEQ4(), 6) WHEN 0 THEN 'Organic' WHEN 1 THEN 'Social Media' WHEN 2 THEN 'Referral' WHEN 3 THEN 'In-Store' WHEN 4 THEN 'Google Ads' ELSE 'Partner' END AS REFERRAL_SOURCE
FROM TABLE(GENERATOR(ROWCOUNT => 5000)) g
JOIN BRAZE_ASEAN_DEMO.RAW.BRAZE_USERS u 
    ON u.EXTERNAL_USER_ID = 'cust_' || LPAD(g.SEQ4()::VARCHAR, 5, '0');

-- POS Transactions (50K in-store + online purchases)
CREATE OR REPLACE TABLE POS_TRANSACTIONS (
    TRANSACTION_ID VARCHAR(50) PRIMARY KEY,
    CUSTOMER_ID VARCHAR(50),
    PRODUCT_ID VARCHAR(20),
    STORE_LOCATION VARCHAR(100),
    CHANNEL VARCHAR(20),
    QUANTITY NUMBER(5,0),
    UNIT_PRICE NUMBER(10,2),
    TOTAL_AMOUNT NUMBER(12,2),
    DISCOUNT_PERCENT NUMBER(5,2),
    PAYMENT_METHOD VARCHAR(30),
    TRANSACTION_DATE TIMESTAMP_LTZ
);

INSERT INTO POS_TRANSACTIONS
SELECT
    'txn_' || LPAD(SEQ4()::VARCHAR, 6, '0') AS TRANSACTION_ID,
    'cust_' || LPAD(UNIFORM(1, 5000, RANDOM())::VARCHAR, 5, '0') AS CUSTOMER_ID,
    'SKU_' || LPAD(UNIFORM(1, 200, RANDOM())::VARCHAR, 4, '0') AS PRODUCT_ID,
    CASE MOD(UNIFORM(0, 100, RANDOM()), 7) 
        WHEN 0 THEN 'ION Orchard' WHEN 1 THEN 'Marina Bay Sands' WHEN 2 THEN 'Jewel Changi' 
        WHEN 3 THEN 'VivoCity' WHEN 4 THEN 'Paragon' WHEN 5 THEN 'Takashimaya' ELSE 'Online' 
    END AS STORE_LOCATION,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 35 THEN 'online' WHEN UNIFORM(0, 100, RANDOM()) < 55 THEN 'in-store' ELSE 'app' END AS CHANNEL,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 85 THEN 1 WHEN UNIFORM(0, 100, RANDOM()) < 97 THEN 2 ELSE 3 END AS QUANTITY,
    UNIFORM(20, 15000, RANDOM())::NUMBER(10,2) AS UNIT_PRICE,
    QUANTITY * UNIT_PRICE AS TOTAL_AMOUNT,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 30 THEN UNIFORM(5, 25, RANDOM())::NUMBER(5,2) ELSE 0 END AS DISCOUNT_PERCENT,
    CASE MOD(UNIFORM(0, 100, RANDOM()), 5) WHEN 0 THEN 'Credit Card' WHEN 1 THEN 'PayNow' WHEN 2 THEN 'GrabPay' WHEN 3 THEN 'Apple Pay' ELSE 'Loyalty Points' END AS PAYMENT_METHOD,
    DATEADD('minute', -UNIFORM(0, 750000, RANDOM()), CURRENT_TIMESTAMP()) AS TRANSACTION_DATE
FROM TABLE(GENERATOR(ROWCOUNT => 50000));

-- Web Clickstream (100K page views)
CREATE OR REPLACE TABLE WEB_CLICKSTREAM (
    EVENT_ID VARCHAR(50),
    CUSTOMER_ID VARCHAR(50),
    SESSION_ID VARCHAR(50),
    PAGE_TYPE VARCHAR(50),
    PAGE_URL VARCHAR(500),
    PRODUCT_ID VARCHAR(20),
    EVENT_TYPE VARCHAR(30),
    DEVICE_TYPE VARCHAR(20),
    EVENT_TIME TIMESTAMP_LTZ
);

INSERT INTO WEB_CLICKSTREAM
SELECT
    'web_' || SEQ4() AS EVENT_ID,
    'cust_' || LPAD(UNIFORM(1, 5000, RANDOM())::VARCHAR, 5, '0') AS CUSTOMER_ID,
    'sess_' || UNIFORM(1, 50000, RANDOM())::VARCHAR AS SESSION_ID,
    CASE MOD(UNIFORM(0, 100, RANDOM()), 7)
        WHEN 0 THEN 'homepage' WHEN 1 THEN 'category' WHEN 2 THEN 'product_detail' 
        WHEN 3 THEN 'search_results' WHEN 4 THEN 'cart' WHEN 5 THEN 'checkout' ELSE 'account'
    END AS PAGE_TYPE,
    'https://shop.luxuryasean.com/' || PAGE_TYPE || '/' || UNIFORM(1, 500, RANDOM())::VARCHAR AS PAGE_URL,
    CASE WHEN PAGE_TYPE IN ('product_detail', 'cart') THEN 'SKU_' || LPAD(UNIFORM(1, 200, RANDOM())::VARCHAR, 4, '0') ELSE NULL END AS PRODUCT_ID,
    CASE MOD(UNIFORM(0, 100, RANDOM()), 6)
        WHEN 0 THEN 'page_view' WHEN 1 THEN 'product_view' WHEN 2 THEN 'add_to_cart'
        WHEN 3 THEN 'search' WHEN 4 THEN 'wishlist_add' ELSE 'page_view'
    END AS EVENT_TYPE,
    CASE MOD(UNIFORM(0, 100, RANDOM()), 3) WHEN 0 THEN 'mobile' WHEN 1 THEN 'desktop' ELSE 'tablet' END AS DEVICE_TYPE,
    DATEADD('minute', -UNIFORM(0, 200000, RANDOM()), CURRENT_TIMESTAMP()) AS EVENT_TIME
FROM TABLE(GENERATOR(ROWCOUNT => 100000));

-- App Events (40K mobile app interactions)
CREATE OR REPLACE TABLE APP_EVENTS (
    EVENT_ID VARCHAR(50),
    CUSTOMER_ID VARCHAR(50),
    SESSION_ID VARCHAR(50),
    EVENT_NAME VARCHAR(100),
    SCREEN_NAME VARCHAR(100),
    PRODUCT_ID VARCHAR(20),
    PLATFORM VARCHAR(20),
    APP_VERSION VARCHAR(20),
    EVENT_TIME TIMESTAMP_LTZ
);

INSERT INTO APP_EVENTS
SELECT
    'app_' || SEQ4() AS EVENT_ID,
    'cust_' || LPAD(UNIFORM(1, 5000, RANDOM())::VARCHAR, 5, '0') AS CUSTOMER_ID,
    'app_sess_' || UNIFORM(1, 30000, RANDOM())::VARCHAR AS SESSION_ID,
    CASE MOD(UNIFORM(0, 100, RANDOM()), 8)
        WHEN 0 THEN 'app_open' WHEN 1 THEN 'product_viewed' WHEN 2 THEN 'wishlist_added'
        WHEN 3 THEN 'cart_updated' WHEN 4 THEN 'purchase_completed' WHEN 5 THEN 'loyalty_checked'
        WHEN 6 THEN 'store_locator_used' ELSE 'notification_opened'
    END AS EVENT_NAME,
    CASE MOD(UNIFORM(0, 100, RANDOM()), 6)
        WHEN 0 THEN 'Home' WHEN 1 THEN 'Shop' WHEN 2 THEN 'Wishlist'
        WHEN 3 THEN 'Cart' WHEN 4 THEN 'Account' ELSE 'Loyalty'
    END AS SCREEN_NAME,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 40 THEN 'SKU_' || LPAD(UNIFORM(1, 200, RANDOM())::VARCHAR, 4, '0') ELSE NULL END AS PRODUCT_ID,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 55 THEN 'ios' ELSE 'android' END AS PLATFORM,
    CASE MOD(UNIFORM(0, 100, RANDOM()), 3) WHEN 0 THEN '4.2.1' WHEN 1 THEN '4.1.0' ELSE '4.0.5' END AS APP_VERSION,
    DATEADD('minute', -UNIFORM(0, 200000, RANDOM()), CURRENT_TIMESTAMP()) AS EVENT_TIME
FROM TABLE(GENERATOR(ROWCOUNT => 40000));

-- Product Reviews (500 reviews for Cortex Search + Sentiment)
CREATE OR REPLACE TABLE PRODUCT_REVIEWS (
    REVIEW_ID VARCHAR(50) PRIMARY KEY,
    CUSTOMER_ID VARCHAR(50),
    PRODUCT_ID VARCHAR(20),
    RATING NUMBER(1,0),
    REVIEW_TEXT VARCHAR(2000),
    REVIEW_DATE DATE,
    VERIFIED_PURCHASE BOOLEAN
);

INSERT INTO PRODUCT_REVIEWS
SELECT
    'rev_' || LPAD(SEQ4()::VARCHAR, 4, '0') AS REVIEW_ID,
    'cust_' || LPAD(UNIFORM(1, 5000, RANDOM())::VARCHAR, 5, '0') AS CUSTOMER_ID,
    'SKU_' || LPAD(UNIFORM(1, 200, RANDOM())::VARCHAR, 4, '0') AS PRODUCT_ID,
    CASE 
        WHEN UNIFORM(0, 100, RANDOM()) < 35 THEN 5
        WHEN UNIFORM(0, 100, RANDOM()) < 60 THEN 4
        WHEN UNIFORM(0, 100, RANDOM()) < 80 THEN 3
        WHEN UNIFORM(0, 100, RANDOM()) < 93 THEN 2
        ELSE 1
    END AS RATING,
    CASE MOD(SEQ4(), 25)
        WHEN 0 THEN 'Absolutely love my new Rolex Submariner! The craftsmanship is impeccable and the service at ION Orchard was world-class. Worth every dollar.'
        WHEN 1 THEN 'The Secretlab TITAN chair transformed my home office. Lumbar support is amazing and the build quality is premium. Highly recommend for long gaming sessions.'
        WHEN 2 THEN 'Disappointed with the delivery timing. Product quality is good but waited 3 weeks for a simple coffee machine. Customer service was slow to respond.'
        WHEN 3 THEN 'TWG Tea collection is exquisite. Perfect gift for my mothers birthday. The packaging alone makes it feel ultra premium.'
        WHEN 4 THEN 'MacBook Pro is fantastic but overpriced compared to online retailers. Only bought here for the loyalty points. At least the Jewel store experience is nice.'
        WHEN 5 THEN 'Best purchase of 2025! The Dyson Purifier keeps our Singapore flat fresh despite the haze season. Quiet operation and sleek design.'
        WHEN 6 THEN 'Returned the watch - sizing was completely wrong despite being measured in store. Refund process took forever. Very frustrating experience.'
        WHEN 7 THEN 'The gaming desk setup from Secretlab is incredible. Cable management is thoughtful and the magnetic accessories are genius. Five stars!'
        WHEN 8 THEN 'Average coffee quality for the price. Expected more from a premium brand. The beans tasted stale - perhaps old stock?'
        WHEN 9 THEN 'Sony headphones are life-changing for my MRT commute. Noise cancellation blocks everything. Battery lasts a full week of daily use.'
        WHEN 10 THEN 'SharkNinja air fryer exceeded expectations. Makes crispy food with almost no oil. Family loves the results. Great value for money.'
        WHEN 11 THEN 'Omega Seamaster is a dream watch. The sales consultant was incredibly knowledgeable. Worth the trip to Marina Bay Sands store.'
        WHEN 12 THEN 'Terrible after-sales support. My expensive espresso machine broke after 2 months and the warranty claim process is a nightmare.'
        WHEN 13 THEN 'The loyalty program rewards are excellent. Redeemed points for a TAG Heuer service and it was seamless. Keep earning!'
        WHEN 14 THEN 'Herman Miller Aeron is overrated for the price. Secretlab offers better value. Return policy saved me though - quick and painless.'
        WHEN 15 THEN 'Bought the iPad Pro for my daughter going back to school. Fast delivery and the student discount was appreciated. Will shop again.'
        WHEN 16 THEN 'Premium coffee subscription is hit or miss. Some months are amazing, others are bland. Wish there was more consistency.'
        WHEN 17 THEN 'The Singapore GP exclusive watch strap was gorgeous. Limited edition items like this keep me coming back. True collector experience.'
        WHEN 18 THEN 'Dyson Airwrap is perfect. My wife uses it daily and says its the best beauty tool she owns. Excellent gift choice for Valentines.'
        WHEN 19 THEN 'App crashed during checkout and I lost my cart items. Had to re-add everything. Please fix the mobile app stability issues!'
        WHEN 20 THEN 'Outstanding personal shopping experience. My dedicated stylist recommended the perfect Cartier piece. This is what luxury should feel like.'
        WHEN 21 THEN 'The Samsung monitor is good but has light bleed on the edges. For the price point I expected better QC. Keeping it anyway for productivity.'
        WHEN 22 THEN 'Nespresso machine arrived damaged. Replacement was sent within 24 hours though - great recovery from the team. Coffee quality is superb.'
        WHEN 23 THEN 'Roomba j9+ navigates our HDB flat perfectly. No more manual vacuuming. The auto-empty dock is a game changer for busy families.'
        ELSE 'Good product overall. Delivery was fast and packaging was secure. Would recommend to friends looking for quality items in this price range.'
    END AS REVIEW_TEXT,
    DATEADD('day', -UNIFORM(1, 400, RANDOM()), CURRENT_DATE()) AS REVIEW_DATE,
    CASE WHEN UNIFORM(0, 100, RANDOM()) < 80 THEN TRUE ELSE FALSE END AS VERIFIED_PURCHASE
FROM TABLE(GENERATOR(ROWCOUNT => 500));
