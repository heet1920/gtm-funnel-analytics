-- What kinds of sellers closed.
select
    business_segment,
    count(*)                                              as deals_won,
    round(100.0 * count(*) / sum(count(*)) over (), 1)    as share_pct,
    median(days_to_close)                                 as median_days_to_close
from {{ ref('fct_leads') }}
where is_won
group by business_segment
order by deals_won desc
