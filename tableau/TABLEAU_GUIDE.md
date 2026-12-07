# Build the Tableau Public dashboard

Tableau Public's web editor runs in Chrome, so this works on a Chromebook. Plan on about 45–60 minutes.

## 1. Load the data
1. Sign in at public.tableau.com and click **Create → Web Authoring**.
2. Click **Upload from computer** and choose `outputs/fct_leads.csv`. It has one row per lead (8,000 rows), so every chart can be built from this one file.
3. Check the field types: `first_contact_date`, `contact_month` and `won_day` should be **Date**, `is_won` should be **Boolean**, and `days_to_close` should be a **Number**.

## 2. Create calculated fields
Right-click in the Data pane and choose **Create Calculated Field** for each of these:

| Name | Formula |
|---|---|
| Deals Won | `SUM(IIF([is_won], 1, 0))` |
| Leads | `COUNT([mql_id])` |
| Conversion Rate | `[Deals Won] / [Leads]` (format it as a percentage, 1 decimal) |
| Won Within 30 Days | `SUM(IIF([days_to_close] <= 30, 1, 0)) / [Leads]` |
| Close Speed Bucket | `IF [days_to_close] <= 7 THEN "0-7 days" ELSEIF [days_to_close] <= 30 THEN "8-30 days" ELSEIF [days_to_close] <= 90 THEN "31-90 days" ELSEIF [days_to_close] <= 180 THEN "91-180 days" ELSE "180+ days" END` |

## 3. Build the sheets
1. **KPI tiles.** Make one sheet each for Leads, Deals Won, Conversion Rate and median `days_to_close`. Use the Text mark type with a large font.
2. **Conversion by channel.** Put `origin` on Rows and Conversion Rate on Columns, then sort descending. Add a reference line at the overall average.
3. **Lead share vs. win share.** Put `origin` on Columns. Add Leads and Deals Won as **Percent of Total** quick table calculations, side by side.
4. **Monthly cohorts.** Put `contact_month` (Month, continuous) on Columns. Use a dual axis with Leads as bars and Won Within 30 Days as a line. Filter out months with fewer than 50 leads.
5. **Time to close.** Put Close Speed Bucket on Columns and Deals Won on Rows. Filter `is_won` = True.
6. **Segments.** Put `business_segment` on Rows and Deals Won on Columns, then keep the top 10.
7. **Landing pages.** Put `landing_page_id` on Rows with Leads and Conversion Rate. Filter to Leads ≥ 30.

## 4. Assemble and publish
1. Create a **Dashboard** at 1200 × 1400. Put the KPI tiles on top, then channel conversion and lead vs. win share, then cohorts and time to close, then segments and landing pages.
2. Add an `origin` filter that applies to all sheets. This lets people click a channel and see its full funnel.
3. Add a title: "Olist GTM Funnel: 8,000 Leads → 842 Deals". Add a text box with a data source note.
4. Click **Publish**, then copy the link and add it to the README and your resume.
