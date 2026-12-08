# Telecom Alarm & SLA Analysis

Analysis of network alarm data to check SLA compliance, find alarm types that
take longest to fix, and see alarm trends.

**Note:** The dataset is synthetic. I created it in Excel using formulas
(RANDBETWEEN, CHOOSE). It contains no real company data.

## Tools
Excel, SQL (SQLite), Power BI

## Data (3 tables)
- sites (30 rows): site_id, region, technology
- alarms (500 rows): alarm_id, site_id, alarm_type, severity, raised_date,
  raised_month, raised_hour, resolution_minutes
- sla_targets (4 rows): severity, sla_hours

## What I found
- Critical alarms had the lowest SLA compliance (71.7%). Only 71 of 99 were fixed within the 4-hour SLA.
- Power Failure was the slowest alarm type to fix (362 minutes on average), followed by High Temperature (263 minutes).
- Site S003 had the most alarms (30), followed by S006 (29).
- East region had the lowest SLA compliance (93.7%), and South had the highest (95.1%).
- March 2026 had the most alarms (96).
- Repeat faults: S003 raised Link Down 8 times, which points to a recurring issue at that site.

## Files
- my_queries_telecom.sql: 10 SQL queries (JOIN, GROUP BY, HAVING, CASE WHEN, window function)
- Telecom and SLA dashboards.pbix: Power BI dashboard
- alarms.csv, sites.csv, sla_targets.csv: the dataset

## Dashboard
![Dashboard](Telecom%20and%20sla%20analysis.png)
