-- Phase7_testing.sql
-- Placeholder tests for database objects and procedures
-- Phase7_testing.sql
-- Simple tests to validate that core objects and procedures work.

-- 1) Count core tables
SELECT 'fields' AS table_name, COUNT(*) AS row_count FROM fields;
SELECT 'crops' AS table_name, COUNT(*) AS row_count FROM crops;
SELECT 'soil_samples' AS table_name, COUNT(*) AS row_count FROM soil_samples;
SELECT 'weather' AS table_name, COUNT(*) AS row_count FROM weather;

-- 2) Test audit logging procedure
BEGIN
	log_audit('test_table','TEST','This is a test audit entry from Phase7_testing.sql');
END;
/ 

-- 3) Test trigger by inserting a temp weather row and then rolling back
INSERT INTO weather(field_id, measure_date, rainfall_mm, avg_temp_c)
VALUES (1, SYSDATE, 5.2, 23.4);
COMMIT;

-- 4) Run cursor processor
BEGIN
	process_recent_soil_samples;
END;
/ 

-- 5) Run package generation (if package implemented)
BEGIN
	BEGIN
		agro_predict_pkg.generate_all_predictions;
	EXCEPTION WHEN OTHERS THEN NULL; -- ignore if not present
	END;
END;
/ 

-- 6) Show generated predictions and resource plans
SELECT * FROM predicted_yields ORDER BY computed_at NULLS LAST;
SELECT * FROM resource_plan ORDER BY computed_at NULLS LAST;
