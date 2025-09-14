{{ config(schema='silver', materialized='view') }}

select
  id,
  to_timestamp(time_ms/1000)    as event_ts,
  to_timestamp(updated_ms/1000) as updated_ts,
  mag, place, type, status, tsunami, sig, lat, lng, depth_km
from {{ ref('bronze_usgs') }}
