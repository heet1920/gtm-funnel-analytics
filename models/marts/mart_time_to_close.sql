select
    case
        when days_to_close <= 7   then '1. 0-7 days'
        when days_to_close <= 30  then '2. 8-30 days'
        when days_to_close <= 90  then '3. 31-90 days'
        when days_to_close <= 180 then '4. 91-180 days'
        else '5. 180+ days'
    end                                                   as bucket,
    count(*)                                              as deals_won,
    round(100.0 * count(*) / sum(count(*)) over (), 1)    as share_pct
from {{ ref('fct_leads') }}
where is_won
group by bucket
order by bucket
