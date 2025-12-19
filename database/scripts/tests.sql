-- tests.sql
-- Run this after creating schema and inserting sample data to validate PL/SQL package

-- 1) Generate predictions for all fields
EXEC agro_predict_pkg.generate_all_predictions;

-- 2) Create resource plans for all fields
DECLARE
  CURSOR c IS SELECT field_id FROM fields;
BEGIN
  FOR r IN c LOOP
    agro_predict_pkg.create_resource_plan(r.field_id);
  END LOOP;
END;
/

-- 3) Show predicted yields
SELECT * FROM predicted_yields ORDER BY computed_at DESC;

-- 4) Show resource plans
SELECT * FROM resource_plan ORDER BY computed_at DESC;
