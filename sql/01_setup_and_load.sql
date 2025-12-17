-- ==========================================
-- 1. DATABASE & SCHEMA SETUP
-- ==========================================
CREATE OR REPLACE DATABASE PROJECT_3_DB;
USE SCHEMA PROJECT_3_DB.RAW_DATA;

-- ==========================================
-- 2. AWS STORAGE INTEGRATION (S3)
-- ==========================================
-- REPLACE 'arn:aws:iam::...' with your actual AWS Role ARN
CREATE OR REPLACE STORAGE INTEGRATION s3_integration_project3
  TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = 'S3'
  ENABLED = TRUE
  STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::123456789:role/Snowflake_S3_Integration_Role' 
  STORAGE_ALLOWED_LOCATIONS = ('s3://project03-scd2/customers-data/', 's3://project03-scd2/orders-data/');

-- ==========================================
-- 3. CREATE STAGES
-- ==========================================
CREATE OR REPLACE STAGE stage_customers
  STORAGE_INTEGRATION = s3_integration_project3
  URL = 's3://project03-scd2/customers-data/'
  FILE_FORMAT = (TYPE = 'CSV', FIELD_OPTIONALLY_ENCLOSED_BY = '"', SKIP_HEADER = 1);

CREATE OR REPLACE STAGE stage_orders
  STORAGE_INTEGRATION = s3_integration_project3
  URL = 's3://project03-scd2/orders-data/'
  FILE_FORMAT = (TYPE = 'CSV', FIELD_OPTIONALLY_ENCLOSED_BY = '"', SKIP_HEADER = 1);

-- ==========================================
-- 4. RAW TABLES (LANDING ZONE)
-- ==========================================
CREATE OR REPLACE TABLE RAW_CUSTOMERS (
    customer_id VARCHAR,
    name VARCHAR,
    email VARCHAR,
    city VARCHAR,
    state VARCHAR,
    updated_at TIMESTAMP_NTZ
);

CREATE OR REPLACE TABLE RAW_ORDERS (
    order_id VARCHAR,
    customer_id VARCHAR,
    order_amount NUMBER(10,2),
    order_status VARCHAR,
    order_date DATE,
    updated_at TIMESTAMP_NTZ
);

-- ==========================================
-- 5. INITIAL LOAD
-- ==========================================
COPY INTO RAW_CUSTOMERS FROM @stage_customers;
COPY INTO RAW_ORDERS FROM @stage_orders;