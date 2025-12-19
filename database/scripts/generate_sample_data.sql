-- generate_sample_data.sql
-- Bulk-generate sample rows to satisfy Phase V requirement (100-500+ rows per main table)
SET SERVEROUTPUT ON
DECLARE
  v_field_count NUMBER;
  v_crop_count NUMBER;
  v_i NUMBER;
  v_field_id NUMBER;
  v_crop_id NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_field_count FROM fields;
  SELECT COUNT(*) INTO v_crop_count FROM crops;

  IF v_field_count = 0 THEN
    -- create 20 example fields
    FOR i IN 1..20 LOOP
      INSERT INTO fields(name, area_ha, location, soil_type, created_date)
      VALUES('Field_'||TO_CHAR(i), ROUND(DBMS_RANDOM.VALUE(1,50),2), 'Location_'||TO_CHAR(i), CASE WHEN MOD(i,4)=0 THEN 'Clay' WHEN MOD(i,3)=0 THEN 'Loam' WHEN MOD(i,2)=0 THEN 'Sandy' ELSE 'Silt' END, SYSDATE);
    END LOOP;
    COMMIT;
  END IF;

  -- Ensure there are at least 100 weather rows
  SELECT COUNT(*) INTO v_i FROM weather;
  IF v_i < 120 THEN
    FOR i IN 1..120 LOOP
      SELECT field_id INTO v_field_id FROM (SELECT field_id FROM fields ORDER BY DBMS_RANDOM.RANDOM) WHERE ROWNUM = 1;
      INSERT INTO weather(field_id, measure_date, rainfall_mm, avg_temp_c, min_temp_c, max_temp_c, humidity_percent, wind_speed_kmh)
      VALUES(v_field_id, TRUNC(SYSDATE) - TRUNC(DBMS_RANDOM.VALUE(0,365)), ROUND(DBMS_RANDOM.VALUE(0,50),2), ROUND(DBMS_RANDOM.VALUE(10,35),2), ROUND(DBMS_RANDOM.VALUE(5,20),2), ROUND(DBMS_RANDOM.VALUE(20,40),2), TRUNC(DBMS_RANDOM.VALUE(30,95)), ROUND(DBMS_RANDOM.VALUE(0,30),2));
    END LOOP;
    COMMIT;
  END IF;

  -- Ensure there are at least 120 soil_samples
  SELECT COUNT(*) INTO v_i FROM soil_samples;
  IF v_i < 120 THEN
    FOR i IN 1..120 LOOP
      SELECT field_id INTO v_field_id FROM (SELECT field_id FROM fields ORDER BY DBMS_RANDOM.RANDOM) WHERE ROWNUM = 1;
      INSERT INTO soil_samples(field_id, ph, nitrogen_ppm, phosphorus_ppm, potassium_ppm, organic_matter, sample_date)
      VALUES(v_field_id, ROUND(DBMS_RANDOM.VALUE(5.0,7.5),1), ROUND(DBMS_RANDOM.VALUE(10,100),2), ROUND(DBMS_RANDOM.VALUE(5,80),2), ROUND(DBMS_RANDOM.VALUE(5,80),2), ROUND(DBMS_RANDOM.VALUE(0.5,5),2), TRUNC(SYSDATE) - TRUNC(DBMS_RANDOM.VALUE(0,365)));
    END LOOP;
    COMMIT;
  END IF;

  -- Ensure predicted_yields has entries (generate using package if available)
  BEGIN
    IF v_field_count > 0 AND v_crop_count > 0 THEN
      FOR r IN (SELECT field_id FROM fields) LOOP
        SELECT crop_id INTO v_crop_id FROM (SELECT crop_id FROM crops WHERE ROWNUM = 1);
        INSERT INTO predicted_yields(field_id, crop_id, prediction_date, predicted_yph, confidence_score, algorithm_version)
        VALUES(r.field_id, v_crop_id, SYSDATE, ROUND(DBMS_RANDOM.VALUE(1000,4000),2), ROUND(DBMS_RANDOM.VALUE(60,95)), 'v1.0');
      END LOOP;
      COMMIT;
    END IF;
  EXCEPTION WHEN OTHERS THEN
    NULL;
  END;
END;
/

PROMPT Sample data generation completed (check counts in tables)
