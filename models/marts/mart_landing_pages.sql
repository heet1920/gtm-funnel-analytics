-- Landing pages with enough traffic (30+ leads) to compare fairly.
select
    left(landing_page_id, 8)                                    as landing_page,
    count(*)                                                    as leads,
    count(*) filter (where is_won)                              as deals_won,
    round(100.0 * count(*) filter (where is_won) / count(*), 2) as conversion_pct
from {{ ref('fct_leads') }}
group by landing_page_id
having count(*) >= 30
order by conversion_pct desc
