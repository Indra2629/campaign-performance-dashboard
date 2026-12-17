# Campaign Performance Dashboard

**Business question** — Which marketing channels generate the most signups, and which generate them at the lowest cost?

This portfolio case uses **simulated campaign data** in INR. It covers 1 June to 31 August 2026 and contains 1,380 rows, five channels, and three campaigns. One row records activity for one date, one channel, and one campaign. Email spend represents allocated platform and send costs. The file contains aggregated activity, so it cannot establish attribution across channels or tell you how many signups came from new customers.

## 1. Load and shape the data in Power Query

1. Extract the ZIP to a local folder. In Power BI Desktop, choose **Home → Get data → Text/CSV**. Select `simulated_campaign_daily.csv` and click **Transform Data**.
2. Rename the query to `StgCampaignDaily`. Confirm that row 1 contains headers and the delimiter is a comma. In the Queries pane, right-click the staging query and clear **Enable load**.
3. Assign the following types. If the source has an automatic **Changed Type** step and the date or spend shows errors, remove that step and set types again. The CSV uses ISO dates and a period as the decimal separator.

| Type | Columns |
| --- | --- |
| Date | `date` |
| Whole Number | `channel_id`, `campaign_id`, `impressions`, `clicks`, `signups` |
| Fixed Decimal Number | `spend_inr` |
| Text | `channel`, `campaign`, `data_status` |

4. Right-click **StgCampaignDaily → Reference** four times, creating each query below. Use **Choose Columns** to keep the listed fields. In each dimension, select the kept columns and choose **Remove Rows → Remove Duplicates**. This CSV contains every date in its range. The date dimension should have 92 rows, with five channel rows and three campaign rows. Keep all 1,380 fact rows.

| Query name | Columns to keep |
| --- | --- |
| `FactCampaignDaily` | `date`, `channel_id`, `campaign_id`, `impressions`, `clicks`, `signups`, `spend_inr` |
| `DimDate` | `date` |
| `DimChannel` | `channel_id`, `channel` |
| `DimCampaign` | `campaign_id`, `campaign` |

5. Confirm that **Enable load** is checked for all four references. Choose **Close & Apply**.

## 2. Build the star schema

Open **Model view**. Create or verify exactly these three active relationships. Set cardinality to **one-to-many** from dimension to fact and cross-filter direction to **Single**.

| One-side dimension field | Many-side fact field |
| --- | --- |
| `DimDate[date]` | `FactCampaignDaily[date]` |
| `DimChannel[channel_id]` | `FactCampaignDaily[channel_id]` |
| `DimCampaign[campaign_id]` | `FactCampaignDaily[campaign_id]` |

Select `DimDate`, choose **Table tools → Mark as date table**, and select its `date` column. Use fields from the dimensions for visual axes and slicers. For dates, select the plain field when you want daily values or a **Between** slicer.

## 3. Model calculations

The supplied project already includes the twelve measures in DAX_measures.txt. To rebuild from scratch add these calculated columns to DimDate before configuring visuals.

```dax
Month = FORMAT([date], "yyyy-MM")
Weekday = FORMAT(WEEKDAY([date], 2), "0") & "  " & FORMAT([date], "ddd")
```

## 4. Report pages

* Executive Overview uses date and campaign filters. The rolling line averages up to seven selected calendar days, with shorter windows at the start.
* Channel Analytics compares spend, cost per signup and conversion. Signup share uses the total across selected channels. Cost per click divides spend by clicks.
* Campaign Intelligence filters by month and channel. Monthly growth compares the latest selected calendar month with its preceding month, preserving the channel selection. Other cards cover the entire selection. June growth is blank because May is unavailable. Weekday values divide signups by the number of matching dates so weekday frequencies do not skew comparisons.

## 5. Reconcile against SQL

1. Open a PostgreSQL practice database in pgAdmin. Run `01_create_staging_postgresql.sql` in the Query Tool, then refresh the Tables list.
2. Right-click `campaign_daily_simulated` and select **Import/Export Data**. Choose **Import**, point it at the CSV, set format to **CSV**, turn **Header** on, and set the delimiter to a comma. Import it once. The composite primary key will catch duplicate attempts. If the server cannot read your local path, use this command from a psql session connected to the same database, replacing the path with your local file:

   ```sql
   \copy campaign_daily_simulated FROM 'C:/projects/campaign-performance-dashboard/data/raw/simulated_campaign_daily.csv' WITH (FORMAT csv, HEADER true)
   ```

3. Run `02_validate_campaign.sql`. Clear all Power BI slicers and cross-selections. Compare the second SQL result with the report cards and the third result with the channel matrix. Spend should match to two decimals. The SQL rates are already expressed as percentages.
4. Uncomment the `WHERE` clause in query 3. On the Channel Analytics page, set dates to **1–31 July 2026** and select **Free Trial**. For Google Search, expect **8,024 clicks**, **1,031 signups**, and **₹94,662.98 spend**. Check the other channels against SQL too. If whole numbers match but a rate differs, verify that it divides measures and that the denominator is correct.

### Expected unfiltered totals

| Impressions | Clicks | Signups | Spend | CTR | Click-to-signup conversion | Cost per signup |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7,083,695 | 244,607 | 14,641 | ₹2,034,016.90 | 3.45% | 5.99% | ₹138.93 |

### Expected channel results

| Channel | Clicks | Signups | Spend | CTR | Conversion | Cost per signup |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Google Search | 67,731 | 7,325 | ₹814,547.34 | 4.39% | 10.81% | ₹111.20 |
| Meta Ads | 120,782 | 3,342 | ₹786,461.60 | 6.04% | 2.77% | ₹235.33 |
| Email | 18,615 | 2,437 | ₹32,945.29 | 3.79% | 13.09% | ₹13.52 |
| LinkedIn Ads | 14,836 | 1,102 | ₹326,442.44 | 1.89% | 7.43% | ₹296.23 |
| Display Ads | 22,643 | 435 | ₹73,620.23 | 1.00% | 1.92% | ₹169.24 |

## 6. Explain the result and propose a test

Google Search generates the most signups. Email has the lowest measured cost per signup, with scale limited by the reachable list. Google Search is the first paid channel I would test for a small budget increase, measuring the cost and quality of the additional signups.

Meta Ads has the highest CTR at 6.04%, while 2.77% of clicks become signups. With real campaign data, first verify that the signup event fires on successful completion and that campaign tags survive the landing-page redirect. Then compare conversion by device, placement, and landing page to look for where clicks drop out. Test a landing page that matches the ad's promise against the current page. Keep the creative and audience constant and randomly split eligible traffic. Evaluate signup conversion and cost per signup. The dataset has no device, placement, or event-level data, so the dashboard can identify the channel pattern and motivate those extra checks.

