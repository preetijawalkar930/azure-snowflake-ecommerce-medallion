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


-- ============================================================================
-- S08: Role-Based Access Control (RBAC) Setup
-- Principle: Least-Privilege Access
-- ============================================================================

USE ROLE SECURITYADMIN;

-- 1. Create custom roles
CREATE ROLE IF NOT EXISTS DATA_ENGINEER_ROLE
  COMMENT = 'Read/write access across all Medallion layers (Bronze, Silver, Gold, Util)';

CREATE ROLE IF NOT EXISTS ANALYST_ROLE
  COMMENT = 'Read-only access to the GOLD analytics layer';

-- 2. Grant role hierarchy to SYSADMIN (Snowflake best practice)
GRANT ROLE DATA_ENGINEER_ROLE TO ROLE SYSADMIN;
GRANT ROLE ANALYST_ROLE TO ROLE SYSADMIN;

-- 3. Grant Warehouse usage to both roles
GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE DATA_ENGINEER_ROLE;
GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE ANALYST_ROLE;

-- 4. Grant Database usage to both roles
GRANT USAGE ON DATABASE ECOMMERCE_DW TO ROLE DATA_ENGINEER_ROLE;
GRANT USAGE ON DATABASE ECOMMERCE_DW TO ROLE ANALYST_ROLE;

-- 5. DATA_ENGINEER_ROLE: Full read/write across ALL schemas (current + future)
GRANT ALL PRIVILEGES ON ALL SCHEMAS IN DATABASE ECOMMERCE_DW TO ROLE DATA_ENGINEER_ROLE;
GRANT ALL PRIVILEGES ON ALL TABLES IN DATABASE ECOMMERCE_DW TO ROLE DATA_ENGINEER_ROLE;
GRANT ALL PRIVILEGES ON FUTURE TABLES IN DATABASE ECOMMERCE_DW TO ROLE DATA_ENGINEER_ROLE;
GRANT ALL PRIVILEGES ON ALL VIEWS IN DATABASE ECOMMERCE_DW TO ROLE DATA_ENGINEER_ROLE;
GRANT ALL PRIVILEGES ON FUTURE VIEWS IN DATABASE ECOMMERCE_DW TO ROLE DATA_ENGINEER_ROLE;
GRANT ALL PRIVILEGES ON FUTURE DYNAMIC TABLES IN DATABASE ECOMMERCE_DW TO ROLE DATA_ENGINEER_ROLE;

-- 6. ANALYST_ROLE: Read-only access ONLY to the GOLD schema (current + future)
GRANT USAGE ON SCHEMA ECOMMERCE_DW.GOLD TO ROLE ANALYST_ROLE;
GRANT SELECT ON ALL TABLES IN SCHEMA ECOMMERCE_DW.GOLD TO ROLE ANALYST_ROLE;
GRANT SELECT ON FUTURE TABLES IN SCHEMA ECOMMERCE_DW.GOLD TO ROLE ANALYST_ROLE;
GRANT SELECT ON ALL VIEWS IN SCHEMA ECOMMERCE_DW.GOLD TO ROLE ANALYST_ROLE;
GRANT SELECT ON FUTURE VIEWS IN SCHEMA ECOMMERCE_DW.GOLD TO ROLE ANALYST_ROLE;
GRANT SELECT ON FUTURE DYNAMIC TABLES IN SCHEMA ECOMMERCE_DW.GOLD TO ROLE ANALYST_ROLE;

-- 7. Assign both roles to your current user so you can switch and test them
SET my_user = CURRENT_USER();
GRANT ROLE DATA_ENGINEER_ROLE TO USER IDENTIFIER($my_user);
GRANT ROLE ANALYST_ROLE TO USER IDENTIFIER($my_user);

SHOW SCHEMAS IN DATABASE ECOMMERCE_DW;



----------------------------------------------------------------------------------------------------
-- Check what DATA_ENGINEER_ROLE can access
SHOW GRANTS TO ROLE DATA_ENGINEER_ROLE;

-- Check what ANALYST_ROLE can access (should ONLY show COMPUTE_WH, ECOMMERCE_DW, and GOLD)
SHOW GRANTS TO ROLE ANALYST_ROLE;

-- Test switching roles
USE ROLE ANALYST_ROLE;
SHOW SCHEMAS IN DATABASE ECOMMERCE_DW; -- Should only show GOLD (and INFORMATION_SCHEMA)

-- Switch back to ACCOUNTADMIN for the next setup step
USE ROLE ACCOUNTADMIN;
