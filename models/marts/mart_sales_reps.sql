-- Closer (SR) performance. IDs are shortened for readability.
select
    left(sr_id, 8)                          as sales_rep,
    count(*)                                as deals_won,
    median(days_to_close)                   as median_days_to_close,
    count(distinct business_segment)        as segments_closed,
    count(distinct sdr_id)                  as sdrs_worked_with
from {{ ref('fct_leads') }}
where is_won
group by sr_id
order by deals_won desc
