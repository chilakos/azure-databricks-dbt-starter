{{ config(schema='bronze', materialized='incremental', on_schema_change='ignore') }}

-- COPY INTO pattern to load raw files into Delta table
-- Uses the target table of bronze_usgs as sink

{% set raw_path = 'abfss://lake@<storage>.dfs.core.windows.net/raw/usgs/' %}

{% if is_incremental() %}
  COPY INTO {{ this }}
  FROM '{{ raw_path }}'
  FILEFORMAT = PARQUET;
{% else %}
  COPY INTO {{ ref('bronze_usgs') }}
  FROM '{{ raw_path }}'
  FILEFORMAT = PARQUET;
  select * from {{ ref('bronze_usgs') }} limit 0
{% endif %}
