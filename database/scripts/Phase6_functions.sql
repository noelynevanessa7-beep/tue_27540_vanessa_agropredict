-- Phase6_functions.sql
-- Placeholder for scalar and utility functions used by the application
-- Phase6_functions.sql
-- Utility function to calculate predicted yield by delegating to the package function.

CREATE OR REPLACE FUNCTION calculate_predicted_yield(p_field_id IN NUMBER, p_crop_id IN NUMBER) RETURN NUMBER IS
	v_total NUMBER;
BEGIN
	-- Use the package function if available
	BEGIN
		v_total := agro_predict_pkg.predict_yield(p_field_id, p_crop_id);
	EXCEPTION WHEN OTHERS THEN
		v_total := NULL;
	END;
	RETURN v_total;
END calculate_predicted_yield;
/
