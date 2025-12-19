-- analytics_queries.sql
-- Examples using window functions and aggregates for BI

-- 1) Rolling 7-day rainfall sum per field
SELECT field_id, measure_date,
       SUM(rainfall_mm) OVER (PARTITION BY field_id ORDER BY measure_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS rainfall_7d
FROM weather
ORDER BY field_id, measure_date;

-- 2) Top-3 latest soil samples per field
SELECT * FROM (
  SELECT s.*, ROW_NUMBER() OVER (PARTITION BY field_id ORDER BY sample_date DESC) rn
  FROM soil_samples s
) WHERE rn <= 3;

-- 3) Yield per hectare ranking across fields for a selected crop (example using typical_yield_per_ha)
SELECT f.field_id,
       f.name,
       c.name AS crop_name,
       c.typical_yield_per_ha,
       RANK() OVER (ORDER BY c.typical_yield_per_ha DESC) AS yield_rank
FROM fields f
CROSS JOIN crops c
WHERE c.crop_id = 1; -- change as needed

-- 4) Pre-aggregation example: average rainfall per month per field
SELECT field_id,
       TRUNC(measure_date, 'MM') AS month,
       AVG(rainfall_mm) AS avg_rainfall
FROM weather
GROUP BY field_id, TRUNC(measure_date, 'MM')
ORDER BY field_id, month;

-- 5) Example: combine rolling rainfall with predicted yield for BI
-- (Assumes predicted_yield_per_ha is available in a view or table)
-- SELECT f.field_id, f.name, p.predicted_yield_per_ha,
--        SUM(rainfall_mm) OVER (PARTITION BY f.field_id ORDER BY w.measure_date ROWS BETWEEN 29 PRECEDING AND CURRENT ROW) AS rainfall_30d
-- FROM fields f
-- JOIN predicted_yields p ON p.field_id = f.field_id
-- LEFT JOIN weather w ON w.field_id = f.field_id;
