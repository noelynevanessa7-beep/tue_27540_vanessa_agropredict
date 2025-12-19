INSERT INTO crops 
(name, category, typical_yield_per_ha, growing_season_months, water_requirement_mm)
VALUES ('Maize', 'Cereal', 2500, 4, 450);

INSERT INTO crops 
(name, category, typical_yield_per_ha, growing_season_months, water_requirement_mm)
VALUES ('Beans', 'Legume', 1500, 3, 300);

INSERT INTO crops 
(name, category, typical_yield_per_ha, growing_season_months, water_requirement_mm)
VALUES ('Potatoes', 'Root Crop', 3500, 4, 500);

INSERT INTO fields 
(name, area_ha, location, soil_type, created_date, status)
VALUES ('North Field', 4.5, 'Kigali', 'Loam', SYSDATE, 'ACTIVE');

INSERT INTO fields 
(name, area_ha, location, soil_type, created_date, status)
VALUES ('East Field', 3.1, 'Rwamagana', 'Clay', SYSDATE, 'ACTIVE');

INSERT INTO soil_samples 
(field_id, ph, nitrogen_ppm, phosphorus_ppm, potassium_ppm, organic_matter, sample_date, lab_reference)
VALUES ((SELECT field_id FROM fields WHERE name = 'North Field'), 6.3, 35, 20, 30, 2.1, DATE '2024-02-01', 'LAB-001');

INSERT INTO soil_samples 
(field_id, ph, nitrogen_ppm, phosphorus_ppm, potassium_ppm, organic_matter, sample_date, lab_reference)
VALUES ((SELECT field_id FROM fields WHERE name = 'East Field'), 6.7, 40, 32, 22, 1.8, DATE '2024-02-10', 'LAB-002');

INSERT INTO weather 
(field_id, measure_date, rainfall_mm, avg_temp_c, min_temp_c, max_temp_c, humidity_percent, wind_speed_kmh)
VALUES ((SELECT field_id FROM fields WHERE name = 'North Field'), DATE '2024-02-05', 14, 25, 18, 30, 65, 12);

INSERT INTO weather 
(field_id, measure_date, rainfall_mm, avg_temp_c, min_temp_c, max_temp_c, humidity_percent, wind_speed_kmh)
VALUES ((SELECT field_id FROM fields WHERE name = 'North Field'), DATE '2024-02-10', 10, 27, 19, 32, 60, 10);

INSERT INTO weather 
(field_id, measure_date, rainfall_mm, avg_temp_c, min_temp_c, max_temp_c, humidity_percent, wind_speed_kmh)
VALUES ((SELECT field_id FROM fields WHERE name = 'East Field'), DATE '2024-03-01', 20, 23, 17, 28, 72, 8);

INSERT INTO predicted_yields 
(field_id, crop_id, prediction_date, predicted_yph, confidence_score, algorithm_version, computed_at)
VALUES (
	(SELECT field_id FROM fields WHERE name = 'North Field'),
	(SELECT crop_id FROM crops WHERE name = 'Maize'),
	SYSDATE, 2600, 0.88, 'v1.0', SYSDATE
);

INSERT INTO predicted_yields 
(field_id, crop_id, prediction_date, predicted_yph, confidence_score, algorithm_version, computed_at)
VALUES (
	(SELECT field_id FROM fields WHERE name = 'East Field'),
	(SELECT crop_id FROM crops WHERE name = 'Beans'),
	SYSDATE, 1700, 0.81, 'v1.0', SYSDATE
);

INSERT INTO actual_yields 
(field_id, crop_id, harvest_date, actual_yph, actual_total, quality_grade)
VALUES (
	(SELECT field_id FROM fields WHERE name = 'North Field'),
	(SELECT crop_id FROM crops WHERE name = 'Maize'),
	DATE '2024-06-01', 2550, 11200, 'A'
);

INSERT INTO actual_yields 
(field_id, crop_id, harvest_date, actual_yph, actual_total, quality_grade)
VALUES (
	(SELECT field_id FROM fields WHERE name = 'East Field'),
	(SELECT crop_id FROM crops WHERE name = 'Beans'),
	DATE '2024-07-10', 1650, 8500, 'B'
);

INSERT INTO resource_plan
(field_id, crop_id, plan_date, fertilizer_n_kg, fertilizer_p_kg, fertilizer_k_kg, water_liters, cost_estimate, recommended_date)
VALUES (
	(SELECT field_id FROM fields WHERE name = 'North Field'),
	(SELECT crop_id FROM crops WHERE name = 'Maize'),
	SYSDATE, 22, 15, 10, 1200, 150, SYSDATE
);

INSERT INTO resource_plan
(field_id, crop_id, plan_date, fertilizer_n_kg, fertilizer_p_kg, fertilizer_k_kg, water_liters, cost_estimate, recommended_date)
VALUES (
	(SELECT field_id FROM fields WHERE name = 'East Field'),
	(SELECT crop_id FROM crops WHERE name = 'Beans'),
	SYSDATE, 14, 12, 8, 900, 110, SYSDATE
);

INSERT INTO audit_log
(table_name, operation, record_id, changed_by, changed_at, old_values, new_values, ip_address)
VALUES (
	'FIELDS', 'INSERT', (SELECT field_id FROM fields WHERE name = 'North Field'), 'SYSTEM', SYSDATE, NULL, 'Field created', '127.0.0.1'
);


