USE SCHEMA PROJECT_3_DB.RAW_DATA;

-- ==========================================
-- AUTOMATED TASK WITH SNAPSHOT PATTERN
-- ==========================================
-- Schedule: Runs every 1 minute
-- Logic: Handles SCD2 Merges and Inserts using a Temp Table to avoid stream race conditions

CREATE OR REPLACE TASK run_cdc_pipeline
  WAREHOUSE = COMPUTE_WH
  SCHEDULE = '1 MINUTE'
  WHEN SYSTEM$STREAM_HAS_DATA('customer_stream') -- Only run if changes exist
AS
BEGIN
    -- 1. Snapshot the stream into a Temp Table
    -- This ensures the MERGE and INSERT statements see the exact same data set
    CREATE OR REPLACE TEMP TABLE stream_snapshot AS 
    SELECT * FROM customer_stream;

    -- 2. Close out old history (Update existing active records)
    MERGE INTO CUSTOMER_DIM c
    USING stream_snapshot s
    ON c.customer_id = s.customer_id 
       AND c.is_current = TRUE 
       AND s.METADATA$ACTION = 'INSERT' 
       AND s.METADATA$ISUPDATE = TRUE 
    WHEN MATCHED THEN UPDATE SET
       c.end_time = CURRENT_TIMESTAMP,
       c.is_current = FALSE;

    -- 3. Insert new history (Create new active records)
    INSERT INTO CUSTOMER_DIM (customer_id, name, email, city, state, start_time, end_time, is_current)
    SELECT customer_id, name, email, city, state, updated_at, NULL, TRUE
    FROM stream_snapshot
    WHERE METADATA$ACTION = 'INSERT' 
    AND METADATA$ISUPDATE = TRUE;
END;

-- ==========================================
-- ACTIVATE TASK
-- ==========================================
ALTER TASK run_cdc_pipeline RESUME;