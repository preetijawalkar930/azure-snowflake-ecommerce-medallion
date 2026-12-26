-- ============================================================================
-- 02_azure_integration.sql
-- Purpose: Connect Snowflake securely to Azure ADLS Gen2 & Storage Queue
-- ============================================================================

USE ROLE ACCOUNTADMIN;
USE DATABASE ECOMMERCE_DW;
USE SCHEMA UTIL;

-- 1. Create Storage Integration (for reading files from ADLS Gen2)
CREATE STORAGE INTEGRATION IF NOT EXISTS AZURE_ECOMMERCE_INT
  TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = 'AZURE'
  ENABLED = TRUE
  AZURE_TENANT_ID = '<YOUR_AZURE_TENANT_ID>'
  STORAGE_ALLOWED_LOCATIONS = (
    'azure://saazureecommerce.blob.core.windows.net/ecommerce-raw/orders/',
    'azure://saazureecommerce.blob.core.windows.net/ecommerce-raw/customers/'
  )
  COMMENT = 'Storage integration for ADLS Gen2 e-commerce raw data';

-- 2. Create Notification Integration (for Snowpipe auto-ingest via Storage Queue)
CREATE NOTIFICATION INTEGRATION IF NOT EXISTS AZURE_ECOMMERCE_NOTIFY_INT
  ENABLED = TRUE
  TYPE = QUEUE
  NOTIFICATION_PROVIDER = AZURE_STORAGE_QUEUE
  AZURE_STORAGE_QUEUE_PRIMARY_URI = 'https://saazureecommerce.queue.core.windows.net/snowflake-ingest-queue'
  AZURE_TENANT_ID = '<YOUR_AZURE_TENANT_ID>'
  COMMENT = 'Notification integration for Snowpipe auto-ingest from Event Grid queue';

-- 3. Describe both integrations to get the Consent URLs & App Names (needed for S10)
DESC STORAGE INTEGRATION AZURE_ECOMMERCE_INT;
DESC NOTIFICATION INTEGRATION AZURE_ECOMMERCE_NOTIFY_INT;



-- 4. Grant usage on integrations to DATA_ENGINEER_ROLE
GRANT USAGE ON INTEGRATION AZURE_ECOMMERCE_INT TO ROLE DATA_ENGINEER_ROLE;
GRANT USAGE ON INTEGRATION AZURE_ECOMMERCE_NOTIFY_INT TO ROLE DATA_ENGINEER_ROLE;


----------------------------------------------------------------
---to check  azure-snowflake handshake
USE ROLE ACCOUNTADMIN;
USE DATABASE ECOMMERCE_DW;
USE SCHEMA UTIL;

-- Create a quick External Stage pointing to your orders/ folder
CREATE OR REPLACE STAGE ECOMMERCE_ORDERS_STAGE
  URL = 'azure://saazureecommerce.blob.core.windows.net/ecommerce-raw/orders/'
  STORAGE_INTEGRATION = AZURE_ECOMMERCE_INT;

-- Test the connection!
LIST @ECOMMERCE_ORDERS_STAGE;
