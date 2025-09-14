{% snapshot dim_quake_scd2 %}
{{
  config(
    target_database=var('uc_catalog', 'main'),
    target_schema='silver',
    unique_key='id',
    strategy='check',
    check_cols=['mag','place','status','depth_km','lat','lng'],
    invalidate_hard_deletes=True
  )
}}

select
  id, event_ts, updated_ts, mag, place, status, tsunami, sig, lat, lng, depth_km
from {{ ref('stg_usgs') }}

{% endsnapshot %}
