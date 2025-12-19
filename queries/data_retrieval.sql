-- data_retrieval.sql
-- Useful retrieval queries for AGRO-PREDICT

-- 1) List of fields with current crop (example join if planting table exists)
SELECT f.field_id,
       f.name,
       f.area_ha
FROM fields f
ORDER BY f.field_id;

-- 2) Crops reference table
SELECT crop_id, name, typical_yield_per_ha FROM crops ORDER BY crop_id;

-- 3) Recent soil samples (last 30 days)
SELECT sample_id, field_id, ph, organic_matter, sample_date
FROM soil_samples
WHERE sample_date > SYSDATE - 30
ORDER BY field_id, sample_date DESC;

-- 4) Recent weather measurements (last 30 days)
SELECT weather_id, field_id, measure_date, rainfall_mm, avg_temp_c
FROM weather
WHERE measure_date > SYSDATE - 30
ORDER BY field_id, measure_date DESC;

-- 5) Example: basic field summary with last soil pH and last rainfall
SELECT f.field_id,
       f.name,
       f.area_ha,
       (SELECT ph FROM soil_samples s WHERE s.field_id = f.field_id ORDER BY sample_date DESC FETCH FIRST 1 ROWS ONLY) AS last_ph,
       (SELECT rainfall_mm FROM weather w WHERE w.field_id = f.field_id ORDER BY measure_date DESC FETCH FIRST 1 ROWS ONLY) AS last_rainfall_mm
FROM fields f;
