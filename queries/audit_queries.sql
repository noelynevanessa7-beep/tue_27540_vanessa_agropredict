-- audit_queries.sql
-- Queries to support auditing and change-tracking

-- 1) Fields with no recent weather records (last 30 days)
SELECT f.field_id, f.name
FROM fields f
LEFT JOIN weather w ON f.field_id = w.field_id AND w.measure_date > SYSDATE - 30
WHERE w.weather_id IS NULL;

-- 2) Count of weather records per field for last 30 days
SELECT field_id, COUNT(*) AS rec_count
FROM weather
WHERE measure_date > SYSDATE - 30
GROUP BY field_id
ORDER BY rec_count ASC;

-- 3) Data completeness summary: expected daily records vs actual (example assumes expected_days)
-- This is an example; adapt to ETL expectations
SELECT f.field_id,
       f.name,
       (SELECT COUNT(*) FROM weather w WHERE w.field_id = f.field_id AND w.measure_date BETWEEN TRUNC(SYSDATE)-30 AND TRUNC(SYSDATE)) AS received_days,
       30 AS expected_days,
       ROUND( ( (SELECT COUNT(*) FROM weather w WHERE w.field_id = f.field_id AND w.measure_date BETWEEN TRUNC(SYSDATE)-30 AND TRUNC(SYSDATE)) / 30 ) * 100, 2) AS completeness_pct
FROM fields f
ORDER BY completeness_pct ASC;

-- 4) Recent errors or anomalies table (requires audit_log or ETL error table)
-- SELECT * FROM etl_errors ORDER BY error_time DESC FETCH FIRST 50 ROWS ONLY;
