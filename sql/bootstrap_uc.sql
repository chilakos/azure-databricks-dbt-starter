-- Run in a Databricks SQL editor (adjust names as needed)

-- Create catalog & schemas (if not already created via UI)
CREATE CATALOG IF NOT EXISTS main;
USE CATALOG main;
CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;

-- Example external location & storage credential (create via UI/CLI preferred)
-- CREATE STORAGE CREDENTIAL my_sc USING AZURE_MANAGED_IDENTITY;
-- CREATE EXTERNAL LOCATION lake_external URL 'abfss://lake@<storage>.dfs.core.windows.net/' WITH (STORAGE CREDENTIAL my_sc);
-- GRANT USAGE ON EXTERNAL LOCATION lake_external TO `account users`;
