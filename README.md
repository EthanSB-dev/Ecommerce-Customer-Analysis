# E-commerce Sales & Customer Retention Analysis

End-to-end analysis of an online clothing retailer's sales and customers: SQL in BigQuery, Python for cleaning and statistical testing, and an interactive Tableau dashboard, ending in a recommendation a manager can act on.

**[View the live dashboard on Tableau Public →](https://public.tableau.com/app/profile/ethan.anghelache/viz/EcommerceCustomerAnalysis_17976519117070/Overview)**

![Overview dashboard](images/dashboard_overview.png)

---

## Business Question

**Which customer groups and acquisition channels drive repeat revenue, and where should the business focus to improve retention?**

## Key Findings

1. **Repeat customers drive half of revenue.** Customers with 2+ orders are 29.9% of customers but 50.1% of revenue. The top segment (Champions) spends 3.2× more than one-time buyers.
2. **Their extra value comes from more orders, not bigger ones.** Spend per order is about $86 in every segment, and average order value stayed flat as the business grew. Growth is driven by order volume.
3. **Most customers never come back.** On average, only 3.7% of new customers buy again the following month. For 2025–2026 cohorts, month-1 retention ranges from 3.4% to 10.8%. The recent rise coincides with a late-2026 surge in overall orders, so it is an observation, not a proven improvement.
4. **Acquisition channel does not affect retention.** Repeat-purchase rates range only from 29.8% (Search) to 30.4% (Facebook). A chi-square test found no significant difference (χ² = 1.147, df = 4, p = 0.887, Cramér's V = 0.004).

## Recommendation

**Focus retention spend on turning first-time buyers into second-time buyers, across all channels.**

- Target the **15,235 "New Customers"** (one recent order) with a post-purchase campaign in their first 30 days, the window where the biggest drop-off happens.
- Don't reallocate acquisition budget by channel to improve retention; the data shows channel makes no meaningful difference.
- Measure success with **month-1 retention** and validate the campaign with an A/B test. At the current average order value (~$86), every 1,000 customers converted to a second order adds roughly $86,000 in revenue.

![Customers dashboard](images/dashboard_customers.png)

---

## Technical Details

### Stack
- **SQL (Google BigQuery):** extraction and transformation using CTEs, joins, window functions (`LAG`, `MIN OVER`, `FIRST_VALUE`, `NTILE`), cohort analysis, and RFM segmentation
- **Python (pandas, SciPy) in Google Colab:** data-quality checks, cleaning edge cases, chi-square test with effect size and confidence intervals
- **Tableau Public:** two-page interactive dashboard with region, category, and date filters
- **Data:** [`bigquery-public-data.thelook_ecommerce`](https://console.cloud.google.com/marketplace/product/bigquery-public-data/thelook-ecommerce) (synthetic e-commerce data)

### Pipeline
```
BigQuery (raw public data)
   └─ sql/04–08 → summary tables in analytics dataset
        └─ notebooks/ecommerce_analysis.ipynb → cleaning, stats test, CSV export
             └─ data/*.csv → Tableau Public dashboard
```

### Repository Structure
```
sql/
  00_table_overview.sql        Table sizes and date ranges (found future-dated rows)
  01_status_breakdown.sql      Order status mix
  02_quality_checks.sql        Duplicates, nulls, invalid prices, orphan records
  03_traffic_source_buyers.sql Buyers by acquisition channel
  04_monthly_kpis.sql          Monthly revenue, orders, customers, AOV, MoM growth
  05_cohort_retention.sql      Retention by first-purchase cohort
  06_customer_rfm.sql          One row per customer: recency, frequency, monetary
  07_customer_segments.sql     RFM scores and named segments
  08_sales_fact.sql            Item-level table for the dashboard
notebooks/
  ecommerce_analysis.ipynb     Cleaning, significance test, CSV export
data/                          Cleaned CSVs used by Tableau
images/                        Dashboard screenshots
```

### Data Decisions & Assumptions
- **Cutoff:** data limited to orders before 2026-12-01 (last full month: November 2026) because the source contains future-dated rows and refreshes regularly.
- **Revenue definition:** excludes Cancelled (15.0% of items) and Returned (10.0%) items; "Processing" orders are counted as revenue.
- **Dashboard date range:** starts January 2020, since 2019 volumes are too small to chart meaningfully. Dashboard KPIs ($7.50M revenue, 87,180 orders) therefore differ slightly from all-time SQL totals ($7.56M, 87,918).
- **Reconciliation:** item counts and revenue match across every table (127,236 sold items, $7,562,668.41 all-time revenue).
- **Customer count:** 62,555 customers have at least one valid order; 13,201 users whose only orders were cancelled or returned are excluded.
- **RFM method:** recency and monetary value scored by quintile; frequency uses the raw order count (1–4) because 70.1% of customers have exactly one order, which makes quintiles unreliable.
- **Cleaning:** "Brasil" standardized to "Brazil" for mapping; 6 items priced under $1 verified against product cost and kept; 3,471 high spenders kept as real customers (median used for "typical spend").

### Limitations
- The dataset is **synthetic**, so some patterns (such as a ~78% sign-up-to-purchase rate and a maximum of 4 orders per customer) are unrealistic.
- Colombia (6 customers) and Austria (5) are too small for country-level conclusions.
- Findings are observational; the recommendation should be validated with an A/B test.

### How to Reproduce
1. In BigQuery, create a dataset named `analytics` (US location) in your project.
2. Run `sql/04`–`08` in order, replacing `thelook-analysis-ethan` with your project ID.
3. Open `notebooks/ecommerce_analysis.ipynb` in Google Colab, set `PROJECT` to your project ID, and run all cells to generate the CSVs.
4. Connect the CSVs in Tableau Public, or explore the [live dashboard](https://public.tableau.com/app/profile/ethan.anghelache/viz/EcommerceCustomerAnalysis_17976519117070/Overview).
