-- Phase6_packages.sql
-- Placeholder for package specifications and bodies (can include agro_predict_pkg)
-- Phase6_packages.sql
-- Compile the core PL/SQL package for AGRO-PREDICT. This file contains a compact
-- package specification and body that implement a prediction and resource-plan API.

CREATE OR REPLACE PACKAGE agro_predict_pkg IS
	PROCEDURE estimate_yield(p_field_id IN NUMBER, p_crop_id IN NUMBER, p_estimated_yph OUT NUMBER);
	FUNCTION predict_yield(p_field_id IN NUMBER, p_crop_id IN NUMBER) RETURN NUMBER;
	PROCEDURE create_resource_plan(p_field_id IN NUMBER);
	PROCEDURE generate_all_predictions;
END agro_predict_pkg;
/

CREATE OR REPLACE PACKAGE BODY agro_predict_pkg IS
	PROCEDURE estimate_yield(p_field_id IN NUMBER, p_crop_id IN NUMBER, p_estimated_yph OUT NUMBER) IS
		v_base_yph NUMBER;
	BEGIN
		SELECT typical_yield_per_ha INTO v_base_yph FROM crops WHERE crop_id = p_crop_id;
		p_estimated_yph := NVL(v_base_yph, 0);
	EXCEPTION WHEN NO_DATA_FOUND THEN
		p_estimated_yph := NULL;
	END estimate_yield;

	FUNCTION predict_yield(p_field_id IN NUMBER, p_crop_id IN NUMBER) RETURN NUMBER IS
		v_yph NUMBER;
		v_area NUMBER;
	BEGIN
		estimate_yield(p_field_id, p_crop_id, v_yph);
		SELECT area_ha INTO v_area FROM fields WHERE field_id = p_field_id;
		RETURN ROUND(v_yph * v_area, 3);
	EXCEPTION WHEN NO_DATA_FOUND THEN
		RETURN NULL;
	END predict_yield;

	PROCEDURE create_resource_plan(p_field_id IN NUMBER) IS
	BEGIN
		NULL; -- simplified: real implementation in plsql-packages/agro_predict_pkg.pkb
	END create_resource_plan;

	PROCEDURE generate_all_predictions IS
	BEGIN
		NULL; -- simplified placeholder: use plsql-packages package body for fuller logic
	END generate_all_predictions;
END agro_predict_pkg;
/
