# Azure Databricks SQL Serverless + dbt Starter

This repo boots a minimal lakehouse pipeline using **Azure Databricks SQL Serverless**, **Delta Lake**, **Unity Catalog**, **dbt (dbt-databricks)**, **GitHub Actions** CI/CD, and an **Azure Function** to ingest public USGS earthquake data.

## What you get
- **Unity Catalog** layout: `main.bronze`, `main.silver`, `main.gold`
- **Ingestion**: Azure Function (Python) writes raw files to ADLS (`abfss://lake/raw/usgs/...`)
- **Bronze**: dbt `COPY INTO` pattern to create/refresh a Delta table from raw
- **Silver**: staging model + **SCD2 snapshot** (dbt snapshots) on Delta
- **Gold**: simple star-style model
- **CI/CD**: GitHub Actions (PR build with ephemeral schema suffix; scheduled pipeline)
- **Power BI**: connect to the Databricks **SQL Warehouse**

> Assumes you already have an **Azure Databricks workspace** with **Unity Catalog** and a **Serverless SQL Warehouse**. Replace placeholders before running.

---

## Quick Start

### 0) Prereqs
- Azure Databricks workspace with **Unity Catalog** enabled
- A **SQL Warehouse (Serverless)**; note `http_path` and workspace hostname
- An **ADLS Gen2** account with container `lake` (or update paths)
- Create UC **catalog** `main` and **schemas**: `bronze`, `silver`, `gold`
- Create an **external location** in UC that points at `abfss://lake@<acct>.dfs.core.windows.net/` and grant write perms to your workspace principals

### 1) Ingestion Function (optional to run from GH actions instead)
- Deploy `functions/usgs` as an Azure Function (Python) with **Managed Identity**
- App settings:
  - `ADLS_ACCOUNT=<your_storage_account>`
  - `ADLS_CONTAINER=lake`
- Grant the Function identity **Storage Blob Data Contributor** on the storage account

It writes raw files to: `abfss://lake@<acct>.dfs.core.windows.net/raw/usgs/...`

### 2) dbt local sanity check
- `pip install dbt-databricks`
- Copy `dbt/profiles_template.yml` to `~/.dbt/profiles.yml` (fill `host`, `http_path`, `token`, `catalog` if different)
- `cd dbt && dbt deps && dbt debug && dbt build`

### 3) GitHub Actions
- Add repo secrets:
  - `DATABRICKS_HOST` (e.g., `adb-xxxx.xx.azuredatabricks.net` without protocol)
  - `DATABRICKS_HTTP_PATH` (your SQL Warehouse http path)
  - `DATABRICKS_TOKEN` (or set up OIDC/AAD and use Azure auth)
  - Optional for HTTP-triggered ingestion:
    - `USGS_FUNCTION_URL`, `USGS_FUNCTION_KEY`
- Push and open a PR → CI compiles/builds in an ephemeral schema
- Scheduled workflow runs every 15 minutes: `COPY INTO` → snapshots → silver+gold → tests

### 4) Power BI
- Use the **Azure Databricks** connector (SQL Warehouse)
- Build the dataset over `main.gold.*`

---

## Medallion mapping
- **Raw (files)**: `abfss://lake/raw/usgs/...` (from Function)
- **Bronze (Delta)**: `main.bronze.usgs_earthquakes`
- **Silver**: staging view + **SCD2 snapshot** table
- **Gold**: fact/dim tables for BI

Security/governance via **Unity Catalog**.
