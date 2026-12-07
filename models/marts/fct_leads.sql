-- Lead-level fact table: every MQL with its deal outcome. This is the table to
-- load into Tableau.
select
    m.mql_id,
    m.first_contact_date,
    m.contact_month,
    m.origin,
    m.landing_page_id,
    d.mql_id is not null                                          as is_won,
    d.won_day,
    -- 1 source deal is dated 2 days before first contact; keep the win but
    -- leave its cycle time empty so it doesn't skew speed metrics.
    case when d.won_day >= m.first_contact_date
         then date_diff('day', m.first_contact_date, d.won_day) end as days_to_close,
    coalesce(d.won_day < m.first_contact_date, false)             as has_date_issue,
    d.business_segment,
    d.lead_type,
    d.behaviour_profile,
    d.business_type,
    d.sdr_id,
    d.sr_id
from {{ ref('stg_mqls') }} m
left join {{ ref('stg_closed_deals') }} d using (mql_id)
