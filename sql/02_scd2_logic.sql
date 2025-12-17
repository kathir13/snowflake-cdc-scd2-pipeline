USE SCHEMA PROJECT_3_DB.RAW_DATA;

-- ==========================================
-- 1. SETUP STREAMS (CDC SENSORS)
-- ==========================================
CREATE OR REPLACE STREAM customer_stream ON TABLE RAW_CUSTOMERS;

-- ==========================================
-- 2. CREATE SCD TYPE-2 DIMENSION TABLE
-- ==========================================
CREATE OR REPLACE TABLE CUSTOMER_DIM (
    customer_sk NUMBER AUTOINCREMENT START 1 INCREMENT 1, -- Surrogate Key
    customer_id VARCHAR,
    name VARCHAR,
    email VARCHAR,
    city VARCHAR,
    state VARCHAR,
    start_time TIMESTAMP_NTZ,
    end_time TIMESTAMP_NTZ,
    is_current BOOLEAN
);

-- ==========================================
-- 3. CREATE FACT TABLE
-- ==========================================
CREATE OR REPLACE TABLE FACT_ORDERS (
    order_id VARCHAR,
    customer_sk NUMBER, -- Links to specific version of customer
    order_amount NUMBER(10,2),
    order_status VARCHAR,
    order_date DATE,
    inserted_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- 4. HISTORICAL JOIN LOGIC (FOR FACT LOAD)
-- ==========================================
-- This query joins Orders to the correct Customer version based on Date
INSERT INTO FACT_ORDERS (order_id, customer_sk, order_amount, order_status, order_date)
SELECT 
    r.order_id,
    c.customer_sk, 
    r.order_amount,
    r.order_status,
    r.order_date
FROM RAW_ORDERS r
JOIN CUSTOMER_DIM c 
    ON r.customer_id = c.customer_id
    AND r.order_date >= DATE(c.start_time) 
    AND (c.end_time IS NULL OR r.order_date < DATE(c.end_time));