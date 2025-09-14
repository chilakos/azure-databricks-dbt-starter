{{ config(schema='gold', materialized='view') }}

select
  id, event_ts, updated_ts, mag, place, status, tsunami, sig, lat, lng, depth_km,
  dbt_valid_from as effective_from,
  dbt_valid_to   as effective_to,
  case when dbt_valid_to is null then true else false end as is_current
from {{ ref('dim_quake_scd2') }}
