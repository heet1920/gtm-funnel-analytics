-- One row per closed (won) deal. Some profile fields are mostly empty in the
-- source, so only the reliable ones are cleaned and kept.
select
    mql_id,
    seller_id,
    sdr_id,
    sr_id,
    won_date,
    cast(won_date as date)                                                as won_day,
    coalesce(business_segment, 'unknown')                                 as business_segment,
    coalesce(lead_type, 'unknown')                                        as lead_type,
    coalesce(trim(split_part(lead_behaviour_profile, ',', 1)), 'unknown') as behaviour_profile,
    coalesce(business_type, 'unknown')                                    as business_type
from {{ ref('olist_closed_deals') }}
