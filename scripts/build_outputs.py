"""Export the dbt marts for Tableau and build the HTML dashboard.

Run after `dbt build`:  python scripts/build_outputs.py
Outputs: outputs/*.csv (load fct_leads.csv into Tableau) and docs/index.html
"""
import json
from datetime import date
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
OUT, DOCS = ROOT / "outputs", ROOT / "docs"
OUT.mkdir(exist_ok=True)
DOCS.mkdir(exist_ok=True)

MARTS = ["fct_leads", "mart_kpis", "mart_funnel_by_origin", "mart_cohort_conversion",
         "mart_time_to_close", "mart_landing_pages", "mart_segments", "mart_lead_types",
         "mart_sales_reps"]

con = duckdb.connect(str(ROOT / "gtm.duckdb"), read_only=True)
data = {}
for m in MARTS:
    con.execute(f"COPY marts.{m} TO '{OUT / (m + '.csv')}' (HEADER)")
    if m == "fct_leads":
        continue
    cur = con.execute(f"SELECT * FROM marts.{m}")
    cols = [c[0] for c in cur.description]
    data[m] = [{c: (v.isoformat() if isinstance(v, date) else v) for c, v in zip(cols, row)}
               for row in cur.fetchall()]

# Compact, column-wise copy of every lead so the dashboard can filter in the browser.
rows = con.execute("""
    SELECT origin, strftime(contact_month, '%Y-%m') AS month, left(landing_page_id, 8) AS page,
           is_won, days_to_close, business_segment, lead_type, left(sr_id, 8) AS rep
    FROM marts.fct_leads ORDER BY first_contact_date""").fetchall()
cols = ["origin", "month", "page", "won", "days", "segment", "lead_type", "rep"]
leads = {"dict": {}, "cols": {}}
for i, c in enumerate(cols):
    vals = [r[i] for r in rows]
    if c in ("won", "days"):
        leads["cols"][c] = [(1 if v else 0) if c == "won" else v for v in vals]
    else:  # dictionary-encode text columns to keep the page small
        uniq = sorted({v for v in vals if v is not None})
        idx = {v: n for n, v in enumerate(uniq)}
        leads["dict"][c] = uniq
        leads["cols"][c] = [idx[v] if v is not None else -1 for v in vals]

template = (ROOT / "scripts" / "dashboard_template.html").read_text()
(DOCS / "index.html").write_text(template.replace("__LEADS__", json.dumps(leads, separators=(",", ":"))))
k = data["mart_kpis"][0]
print(f"{k['leads']} leads -> {k['deals_won']} deals ({k['conversion_pct']}%), "
      f"median {k['median_days_to_close']} days to close")
print("Wrote outputs/*.csv and docs/index.html")
