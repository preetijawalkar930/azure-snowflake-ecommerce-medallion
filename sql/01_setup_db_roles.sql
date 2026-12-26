-- ============================================================================
-- 01_setup_db_roles.sql
-- Purpose: Create ECOMMERCE_DW database, Medallion schemas, and COMPUTE_WH
-- ============================================================================

-- Use ACCOUNTADMIN (or SYSADMIN) to create top-level objects
USE ROLE ACCOUNTADMIN;

-- 1. Create Virtual Warehouse (cost-optimized for portfolio project)
CREATE WAREHOUSE IF NOT EXISTS COMPUTE_WH
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'Compute warehouse for Azure-to-Snowflake e-commerce pipeline';

-- 2. Create Database
CREATE DATABASE IF NOT EXISTS ECOMMERCE_DW
  COMMENT = 'E-Commerce Medallion Architecture Data Warehouse';

-- 3. Create Medallion & Utility Schemas
CREATE SCHEMA IF NOT EXISTS ECOMMERCE_DW.BRONZE
  COMMENT = 'Raw ingested JSON payloads from ADLS Gen2 via Snowpipe';

CREATE SCHEMA IF NOT EXISTS ECOMMERCE_DW.SILVER
  COMMENT = 'Cleaned, flattened, and deduplicated order line items';

CREATE SCHEMA IF NOT EXISTS ECOMMERCE_DW.GOLD
  COMMENT = 'Business-ready aggregated analytics marts (Dynamic Tables)';

CREATE SCHEMA IF NOT EXISTS ECOMMERCE_DW.UTIL
  COMMENT = 'File formats, stages, and utility/audit objects';

-- 4. Verify created objects
SHOW WAREHOUSES LIKE 'COMPUTE_WH';
SHOW SCHEMAS IN DATABASE ECOMMERCE_DW;
