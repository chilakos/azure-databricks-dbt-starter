{{ config(schema='bronze', materialized='table') }}

-- Create an empty Delta table on first run to anchor COPY INTO
select
  cast(null as string) as id,
  cast(null as timestamp) as event_ts,
  cast(null as timestamp) as updated_ts,
  cast(null as double) as mag,
  cast(null as string) as place,
  cast(null as string) as type,
  cast(null as string) as status,
  cast(null as int) as tsunami,
  cast(null as int) as sig,
  cast(null as double) as lat,
  cast(null as double) as lng,
  cast(null as double) as depth_km
where 1=0
