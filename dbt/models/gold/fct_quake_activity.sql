{{ config(schema='gold', materialized='table') }}

with binned as (
  select
    date_trunc('day', event_ts) as day,
    case
      when mag is null then 'unknown'
      when mag < 2    then '<2'
      when mag < 4    then '2-3.9'
      when mag < 6    then '4-5.9'
      else '>=6'
    end as mag_bin
  from {{ ref('stg_usgs') }}
)
select day, mag_bin, count(*) as quake_count
from binned
group by 1,2
order by 1,2
