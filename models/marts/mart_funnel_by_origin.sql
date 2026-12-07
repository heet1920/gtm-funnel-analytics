-- Conversion and speed by marketing channel.
select
    origin,
    count(*)                                                     as leads,
    count(*) filter (where is_won)                               as deals_won,
    round(100.0 * count(*) filter (where is_won) / count(*), 2)  as conversion_pct,
    round(100.0 * count(*) / sum(count(*)) over (), 1)           as share_of_leads_pct,
    round(100.0 * count(*) filter (where is_won)
          / sum(count(*) filter (where is_won)) over (), 1)      as share_of_wins_pct,
    median(days_to_close)                                        as median_days_to_close
from {{ ref('fct_leads') }}
group by origin
order by conversion_pct desc
