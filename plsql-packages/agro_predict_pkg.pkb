-- agro_predict_pkg.pkb
-- Package body for AGRO-PREDICT

CREATE OR REPLACE PACKAGE BODY agro_predict_pkg IS

  ------------------------------------------------------------------
  -- estimate_yield: simple empirical model using typical_yield_per_ha,
  -- last 30-day rainfall and latest soil pH to adjust expected yield per ha
  ------------------------------------------------------------------
  PROCEDURE estimate_yield(
    p_field_id      IN NUMBER,
    p_crop_id       IN NUMBER,
    p_estimated_yph OUT NUMBER
  ) IS
    v_base_yph      NUMBER;
    v_area_ha       NUMBER;
    v_rainfall_30d  NUMBER;
    v_last_ph       NUMBER;
    v_rain_factor   NUMBER := 1;
    v_ph_factor     NUMBER := 1;
  BEGIN
    p_estimated_yph := NULL;

    SELECT typical_yield_per_ha INTO v_base_yph FROM crops WHERE crop_id = p_crop_id;
    SELECT area_ha INTO v_area_ha FROM fields WHERE field_id = p_field_id;

    SELECT NVL(SUM(rainfall_mm),0) INTO v_rainfall_30d FROM weather
     WHERE field_id = p_field_id AND measure_date >= SYSDATE - 30;

    SELECT ph INTO v_last_ph FROM (
      SELECT ph FROM soil_samples WHERE field_id = p_field_id ORDER BY sample_date DESC
    ) WHERE ROWNUM = 1;

    -- Apply simple rainfall factor: assume expected 30-day rainfall = 50mm
    IF v_rainfall_30d IS NOT NULL THEN
      v_rain_factor := 1 + ((v_rainfall_30d - 50) / 50) * 0.1; -- small sensitivity
      IF v_rain_factor < 0.6 THEN v_rain_factor := 0.6; END IF;
      IF v_rain_factor > 1.4 THEN v_rain_factor := 1.4; END IF;
    END IF;

    -- pH effect: optimal around 6.5, penalty 5% yield loss per pH unit away
    IF v_last_ph IS NOT NULL THEN
      v_ph_factor := 1 - (ABS(v_last_ph - 6.5) * 0.05);
      IF v_ph_factor < 0.6 THEN v_ph_factor := 0.6; END IF;
    END IF;

    p_estimated_yph := ROUND(v_base_yph * v_rain_factor * v_ph_factor, 3);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      p_estimated_yph := v_base_yph; -- fallback to typical
    WHEN OTHERS THEN
      p_estimated_yph := NULL;
  END estimate_yield;

  ------------------------------------------------------------------
  -- predict_yield: returns total predicted yield for the field (area * yph)
  ------------------------------------------------------------------
  FUNCTION predict_yield(p_field_id IN NUMBER, p_crop_id IN NUMBER) RETURN NUMBER IS
    v_yph NUMBER;
    v_area NUMBER;
  BEGIN
    estimate_yield(p_field_id, p_crop_id, v_yph);
    SELECT area_ha INTO v_area FROM fields WHERE field_id = p_field_id;
    IF v_yph IS NULL THEN
      RETURN NULL;
    ELSE
      RETURN ROUND(v_yph * v_area, 3);
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN NULL;
  END predict_yield;

  ------------------------------------------------------------------
  -- create_resource_plan: simple plan based on area and soil pH
  ------------------------------------------------------------------
  PROCEDURE create_resource_plan(p_field_id IN NUMBER) IS
    v_area NUMBER;
    v_last_ph NUMBER;
    v_ph_factor NUMBER := 1;
    v_fertilizer_kg NUMBER;
    v_water_liters NUMBER;
  BEGIN
    SELECT area_ha INTO v_area FROM fields WHERE field_id = p_field_id;
    SELECT ph INTO v_last_ph FROM (
      SELECT ph FROM soil_samples WHERE field_id = p_field_id ORDER BY sample_date DESC
    ) WHERE ROWNUM = 1;

    -- fertilizer: base 25 kg/ha. If pH low (<6.0) increase fertilizer by 10%
    IF v_last_ph IS NOT NULL AND v_last_ph < 6 THEN
      v_ph_factor := 1.10;
    END IF;

    v_fertilizer_kg := ROUND(v_area * 25 * v_ph_factor, 2);
    v_water_liters := ROUND(v_area * 1000 * 5, 0); -- example: 5 m3/ha -> liters

  INSERT INTO resource_plan(field_id, fertilizer_kg, water_liters, computed_at)
  VALUES (p_field_id, v_fertilizer_kg, v_water_liters, SYSDATE);

    COMMIT;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      NULL;
  END create_resource_plan;

  ------------------------------------------------------------------
  -- generate_all_predictions: populates predicted_yields table
  ------------------------------------------------------------------
  PROCEDURE generate_all_predictions IS
    CURSOR c_fields IS SELECT field_id FROM fields;
    v_field_id NUMBER;
    v_crop_id NUMBER := 1; -- default crop for demo; can be extended
    v_pred_yph NUMBER;
    v_total NUMBER;
  BEGIN
    FOR r IN c_fields LOOP
      v_field_id := r.field_id;
      estimate_yield(v_field_id, v_crop_id, v_pred_yph);
      SELECT NVL(area_ha,0) INTO v_total FROM fields WHERE field_id = v_field_id;
      v_total := ROUND(v_pred_yph * v_total,3);

  INSERT INTO predicted_yields(field_id, crop_id, predicted_yph, predicted_total, computed_at)
  VALUES (v_field_id, v_crop_id, v_pred_yph, v_total, SYSDATE);
    END LOOP;
    COMMIT;
  END generate_all_predictions;

END agro_predict_pkg;
/
