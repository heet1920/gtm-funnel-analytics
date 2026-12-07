# Olist GTM Funnel Analytics

[![Live Demo](https://img.shields.io/badge/Live_Demo-View_Dashboard-blue?style=for-the-badge)](https://heet1920.github.io/gtm-funnel-analytics/)
[![Open in Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/heet1920/gtm-funnel-analytics/blob/main/notebooks/run_in_colab.ipynb)

This project analyzes a real go-to-market funnel: 8,000 marketing-qualified leads (MQLs) from Olist, a Brazilian e-commerce marketplace that signs up sellers. It traces which leads became closed deals, how fast they closed, and which channels, landing pages and sales reps drove the results.

The SQL is built and tested in **dbt** on **DuckDB**. Python exports the results to an HTML dashboard and to Tableau-ready CSVs.

- **Live interactive dashboard:** [View live demo →](https://heet1920.github.io/gtm-funnel-analytics/). Filter by channel, lead month or landing page, click any bar or row to drill in, and use the what-if tool to estimate the effect of shifting leads between channels. All filtering runs in the browser on the full 8,000-lead table.
- **Tableau:** load `outputs/fct_leads.csv` into Tableau Public. Steps are in [tableau/TABLEAU_GUIDE.md](tableau/TABLEAU_GUIDE.md).

## Key findings

| # | Finding | Evidence | Recommendation |
|---|---|---|---|
| 1 | **The best-converting leads have no tracked source** | "Unknown" origin leads convert at 16.7%, the highest of any channel. They make up 14.5% of leads but 22.9% of wins. | Fix UTM/source tracking first. Budget decisions are being made without seeing the strongest channel. |
| 2 | **Search drives most of the wins** | Paid search (12.3%) and organic search (11.8%) convert above the 10.5% average and together produce 55% of all wins. | Protect search budget and SEO investment |
| 3 | **Social and email bring volume but few deals** | Social is 16.9% of leads but only 8.9% of wins (5.6% conversion). Email converts at 3.0%. | Tighten qualification for social leads before sales spends time on them |
| 4 | **Two landing pages do most of the work** | Pages `22c29808` and `b76ef374` bring in 22% of leads but 41% of wins (19.2% conversion). | A/B test lower-performing pages against these two |
| 5 | **Deals close fast or not at all** | Median 14 days from first contact to close. 66% of wins close within 30 days; 18% take more than 90. | Prioritize sales follow-up in the first 30 days |
| 6 | **The sales team effectively started in Dec 2017** | The first closed deal is on 2017-12-05. Leads from Jun–Nov 2017 converted at 2.8%, versus 13.9% for Jan–Apr 2018. | Compare channels only on 2018 cohorts |
| 7 | **May 2018 leads converted worse** | 7.1% closed within 30 days, versus 9.7–11.0% for Jan–Apr. (30-day conversion is used because every cohort has had at least 30 days to close.) | Check what changed in May: lead mix, staffing or follow-up speed |
| 8 | **Big gaps in rep speed** | Among reps with 25+ wins, most close in a median of 10–17 days, but two take 74–88 days. The top rep closed 15.8% of all deals. | Review the slower reps' pipeline and coaching |

**Data-quality catch:** a dbt test found one deal dated 2 days *before* the lead's first contact. The model keeps the win but leaves its cycle time empty and flags it (`has_date_issue`), so it doesn't distort the speed metrics.

## How it works

```
seeds/ (raw Olist CSVs)
   └─► staging/   stg_mqls, stg_closed_deals         (clean names, types, missing values)
         └─► marts/  fct_leads                        (one row per lead + deal outcome)
                       ├─ mart_funnel_by_origin        mart_cohort_conversion
                       ├─ mart_landing_pages           mart_time_to_close
                       ├─ mart_segments, mart_lead_types, mart_sales_reps, mart_kpis
                       └─► scripts/build_outputs.py ─► docs/index.html + outputs/*.csv (Tableau)
```

There are 16 dbt data tests: unique and not-null keys, referential integrity (every closed deal has a matching lead), accepted channel values, and a custom `non_negative` test on days to close.

## Run it

**In Google Colab (no install):** open `notebooks/run_in_colab.ipynb` and click **Run all**.

**Locally:**
```
pip install dbt-duckdb
dbt build --profiles-dir .
python scripts/build_outputs.py
```

## Data
"Marketing Funnel by Olist" on Kaggle, published by Olist. It contains 8,000 MQLs that requested contact between Jun 2017 and May 2018, and 842 closed deals. The dataset has no deal revenue or marketing spend, so this project measures conversion and speed, not CAC or ROI.

## Tools
dbt, DuckDB, SQL, Python, Chart.js, Tableau Public, GitHub Pages
