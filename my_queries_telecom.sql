-- =====================================================================
-- Telecom Alarm & SLA Analysis - SQL queries
-- Written in standard SQL: runs in SQLite (DB Browser) and MySQL 8.0+
-- Tables: alarms (500 rows), sites (30 rows), sla_targets (4 rows)
-- Note: "+ 0" turns number columns into numbers, in case the CSV
--       import stored them as text, so maths and sorting are correct.
-- =====================================================================


-- Q1: How many alarms in total?
SELECT COUNT(*) AS total_alarms
FROM alarms;


-- Q2: Alarms per severity
SELECT severity,
       COUNT(*) AS total_alarms
FROM alarms
GROUP BY severity
ORDER BY total_alarms DESC;


-- Q3: Average fix time by alarm type (slowest first)
SELECT alarm_type,
       COUNT(*) AS total_alarms,
       ROUND(AVG((resolution_minutes + 0)), 1) AS avg_resolution_minutes
FROM alarms
GROUP BY alarm_type
ORDER BY avg_resolution_minutes DESC;


-- Q4: SLA % by severity (JOIN + CASE WHEN)
SELECT a.severity,
       COUNT(*) AS total_alarms,
       SUM(CASE WHEN (a.resolution_minutes + 0) <= (t.sla_hours + 0) * 60
                THEN 1 ELSE 0 END) AS within_sla,
       ROUND(100.0 * SUM(CASE WHEN (a.resolution_minutes + 0) <= (t.sla_hours + 0) * 60
                              THEN 1 ELSE 0 END) / COUNT(*), 1) AS sla_percent
FROM alarms a
JOIN sla_targets t
    ON a.severity = t.severity
GROUP BY a.severity
ORDER BY sla_percent ASC;


-- Q5: SLA % by region (two JOINs + CASE WHEN)
SELECT s.region,
       COUNT(*) AS total_alarms,
       ROUND(100.0 * SUM(CASE WHEN (a.resolution_minutes + 0) <= (t.sla_hours + 0) * 60
                              THEN 1 ELSE 0 END) / COUNT(*), 1) AS sla_percent
FROM alarms a
JOIN sites s
    ON a.site_id = s.site_id
JOIN sla_targets t
    ON a.severity = t.severity
GROUP BY s.region
ORDER BY sla_percent ASC;


-- Q6: Top 10 sites by number of alarms
SELECT site_id,
       COUNT(*) AS total_alarms
FROM alarms
GROUP BY site_id
ORDER BY total_alarms DESC
LIMIT 10;


-- Q7: Alarms per month
SELECT raised_month,
       COUNT(*) AS total_alarms
FROM alarms
GROUP BY raised_month
ORDER BY raised_month;


-- Q8: Busiest hours of the day
SELECT (raised_hour + 0) AS hour_of_day,
       COUNT(*) AS total_alarms
FROM alarms
GROUP BY hour_of_day
ORDER BY total_alarms DESC
LIMIT 5;


-- Q9: Repeat faults - same site and same alarm type 5 or more times (HAVING)
SELECT site_id,
       alarm_type,
       COUNT(*) AS times_raised
FROM alarms
GROUP BY site_id, alarm_type
HAVING COUNT(*) >= 5
ORDER BY times_raised DESC;


-- Q10: Top 2 sites per region (window function RANK)
SELECT region, site_id, total_alarms, region_rank
FROM (
    SELECT region,
           site_id,
           total_alarms,
           RANK() OVER (PARTITION BY region ORDER BY total_alarms DESC) AS region_rank
    FROM (
        SELECT s.region,
               a.site_id,
               COUNT(*) AS total_alarms
        FROM alarms a
        JOIN sites s
            ON a.site_id = s.site_id
        GROUP BY s.region, a.site_id
    ) AS alarm_counts
) AS ranked
WHERE region_rank <= 2
ORDER BY region, region_rank;
