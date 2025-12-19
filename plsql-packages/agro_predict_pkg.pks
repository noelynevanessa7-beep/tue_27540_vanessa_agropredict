-- agro_predict_pkg.pks
-- Package specification for AGRO-PREDICT

CREATE OR REPLACE PACKAGE agro_predict_pkg IS
  -- Estimate yield (per hectare) for a given field and crop
  PROCEDURE estimate_yield(
    p_field_id       IN NUMBER,
    p_crop_id        IN NUMBER,
    p_estimated_yph  OUT NUMBER
  );

  -- Return predicted total yield (area * predicted_yph)
  FUNCTION predict_yield(p_field_id IN NUMBER, p_crop_id IN NUMBER) RETURN NUMBER;

  -- Create a resource plan for a field (inserts into resource_plan table)
  PROCEDURE create_resource_plan(p_field_id IN NUMBER);

  -- Generate predictions for all fields (populates predicted_yields)
  PROCEDURE generate_all_predictions;
END agro_predict_pkg;
/
