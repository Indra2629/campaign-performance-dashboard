# Campaign Performance Dashboard

**Indrajeet Chavan** · Power BI · Power Query · DAX · PostgreSQL

Where should a marketing team test its next ₹10,000 of spend? This portfolio study compares five channels across three campaigns using simulated daily data from June through August 2026.

![Executive overview](docs/Page_1.png)

[Channel analytics](docs/Page_2.png) · [Campaign intelligence](docs/Page_3.png) · [Business summary](docs/Campaign_Overview.png)

These illustrations use the source data to show the intended layouts. Power BI Desktop may render them differently.

## The budget decision

Meta Ads generated the most clicks (120,782), yet only 2.77% converted to signups. Google Search converted 10.81% and generated 7,325 signups on a similar budget. A click-based ranking would have picked a different winner.

Test shifting ₹10,000 from Meta Ads to Search within the same campaign. Keep the offer and dates comparable, track total signups and cost per signup against a control, and check lead quality before scaling. Email merits a separate test among eligible subscribers because its audience and allocated costs differ from paid media.

## Explore the report

1. Download the full repository and extract it. Open [the Power BI project](powerbi/Campaign.pbip) in Power BI Desktop on Windows. Keep the sibling report and model folders together.
2. Select **Home → Refresh**. Power Query reads an embedded copy of the [raw CSV](data/raw/simulated_campaign_daily.csv). Editing a CSV on disk will not update the embedded data.
3. On **Executive Overview**, clear filters. Expect 7,083,695 impressions, 244,607 clicks, 3.45% CTR 14,641 signups, ₹2,034,016.90 spend and ₹138.93 per signup.
4. On **Channel Analytics**, select July 2026 and Free Trial. Check Google Search against [the SQL results](sql/PostgreSQL_Results.txt) for 8,024 clicks, 1,031 signups and ₹94,662.98 spend.

5. On **Campaign Intelligence**, select August and all channels. Expect 5,163 signups and +1.63% versus July. June has no prior month. [Verify monthly changes in SQL](sql/03_monthly.sql).

![Channel analytics](docs/Page_2.png)

![Campaign intelligence](docs/Page_3.png)

## Data preparation and checks

Each row represents one date, channel and campaign. Power Query promotes headers and sets date, integer, text and currency types. The staging query retains the simulation label. The model separates descriptive fields from daily metrics and uses three one-to-many relationships.

| Export | Rows | Purpose |
|---|---:|---|
| [FactCampaignDaily](data/cleaned/FactCampaignDaily.csv) | 1,380 | Date and two IDs plus impressions, clicks, signups and INR spend |
| [DimDate](data/cleaned/DimDate.csv) | 92 | Unique calendar dates |
| [DimChannel](data/cleaned/DimChannel.csv) | 5 | Channel ID and name |
| [DimCampaign](data/cleaned/DimCampaign.csv) | 3 | Campaign ID and name |

All 92 × 5 × 3 combinations passed validation. Zero rows needed removal. The [Python script](scripts/validate.py) reproduces the model projections as CSVs independently of Desktop. Run `python scripts/validate.py` from the repository root with Python 3.10+ to check the embedded bytes, missing fields, key uniqueness, ID mappings, nonnegative spend, funnel counts and totals. [Validation output](docs/validation.txt)

For SQL reconciliation, run [the schema](sql/01_create_staging_postgresql.sql) in a fresh PostgreSQL database, import the raw CSV with header enabled into campaign_daily_simulated, then run [the checks](sql/02_validate_campaign.sql). Compare with the saved results linked above.

[Twelve DAX measures](docs/DAX_measures.txt) · [Build walkthrough](docs/Build_and_SQL_Walkthrough.md)

CTR divides clicks by impressions. Conversion divides signups by clicks. Cost per signup divides spend by signups. Each ratio uses filtered totals so small days do not get disproportionate weight. Aggregated data cannot establish incremental impact, unique customers or return on ad spend.
