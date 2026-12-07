-- One row per marketing qualified lead (MQL).
select
    mql_id,
    first_contact_date,
    cast(date_trunc('month', first_contact_date) as date) as contact_month,
    landing_page_id,
    coalesce(origin, 'unknown')                             as origin
from {{ ref('olist_marketing_qualified_leads') }}
