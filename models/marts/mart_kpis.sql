select
    count(*)                                                    as leads,
    count(*) filter (where is_won)                              as deals_won,
    round(100.0 * count(*) filter (where is_won) / count(*), 2) as conversion_pct,
    median(days_to_close)                                       as median_days_to_close,
    round(100.0 * count(*) filter (where days_to_close <= 30)
          / count(*) filter (where is_won), 1)                  as pct_won_within_30_days,
    count(distinct landing_page_id)                             as landing_pages,
    count(distinct origin)                                      as channels
from {{ ref('fct_leads') }}
