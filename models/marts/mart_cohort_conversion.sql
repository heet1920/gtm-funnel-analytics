-- Monthly lead cohorts: how many leads from each month eventually closed,
-- and how many closed within 30 and 90 days (fair comparison across months).
select
    contact_month,
    count(*)                                                                 as leads,
    count(*) filter (where is_won)                                           as deals_won,
    round(100.0 * count(*) filter (where is_won) / count(*), 2)              as conversion_pct,
    round(100.0 * count(*) filter (where days_to_close <= 30) / count(*), 2) as conv_within_30d_pct,
    round(100.0 * count(*) filter (where days_to_close <= 90) / count(*), 2) as conv_within_90d_pct
from {{ ref('fct_leads') }}
group by contact_month
order by contact_month
