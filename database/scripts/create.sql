-- ============================================
-- PHASE V: Enhanced Table Implementation
-- For AgroPredict Project
-- ============================================

-- 1. FIELDS table with more constraints
CREATE TABLE fields (
    field_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR2(100) NOT NULL UNIQUE,
    area_ha NUMBER(8,2) NOT NULL CHECK (area_ha > 0 AND area_ha <= 5000),
    location VARCHAR2(200),
    soil_type VARCHAR2(50) CHECK (soil_type IN ('Sandy', 'Loam', 'Clay', 'Silt', 'Peat')),
    created_date DATE DEFAULT SYSDATE NOT NULL,
    status VARCHAR2(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE', 'FALLOW'))
);

-- 2. CROPS table with crop categories
CREATE TABLE crops (
    crop_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR2(100) NOT NULL UNIQUE,
    category VARCHAR2(50) CHECK (category IN ('Cereal', 'Vegetable', 'Fruit', 'Legume', 'Root Crop')),
    typical_yield_per_ha NUMBER(8,2) CHECK (typical_yield_per_ha >= 0),
    growing_season_months NUMBER(2) CHECK (growing_season_months BETWEEN 1 AND 12),
    water_requirement_mm NUMBER(6,2)
);

-- 3. SOIL SAMPLES with validation
CREATE TABLE soil_samples (
    sample_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    field_id NUMBER NOT NULL,
    ph NUMBER(3,1) CHECK (ph BETWEEN 0 AND 14),
    nitrogen_ppm NUMBER(6,2) CHECK (nitrogen_ppm >= 0),
    phosphorus_ppm NUMBER(6,2) CHECK (phosphorus_ppm >= 0),
    potassium_ppm NUMBER(6,2) CHECK (potassium_ppm >= 0),
    organic_matter NUMBER(4,2) CHECK (organic_matter BETWEEN 0 AND 100),
    sample_date DATE DEFAULT SYSDATE NOT NULL,
    lab_reference VARCHAR2(50),
    CONSTRAINT fk_soil_field FOREIGN KEY (field_id) REFERENCES fields(field_id) ON DELETE CASCADE
);

-- 4. WEATHER with realistic ranges
CREATE TABLE weather (
    weather_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    field_id NUMBER NOT NULL,
    measure_date DATE NOT NULL,
    rainfall_mm NUMBER(6,2) CHECK (rainfall_mm >= 0 AND rainfall_mm <= 1000),
    avg_temp_c NUMBER(4,2) CHECK (avg_temp_c BETWEEN -50 AND 60),
    min_temp_c NUMBER(4,2),
    max_temp_c NUMBER(4,2),
    humidity_percent NUMBER(3) CHECK (humidity_percent BETWEEN 0 AND 100),
    wind_speed_kmh NUMBER(5,2),
    CONSTRAINT fk_weather_field FOREIGN KEY (field_id) REFERENCES fields(field_id) ON DELETE CASCADE,
    CONSTRAINT chk_temp_range CHECK (min_temp_c <= max_temp_c),
    CONSTRAINT uq_weather_field_date UNIQUE (field_id, measure_date)
);

-- 5. PREDICTED YIELDS with computed column
CREATE TABLE predicted_yields (
    predicted_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    field_id NUMBER NOT NULL,
    crop_id NUMBER NOT NULL,
    prediction_date DATE NOT NULL,
    predicted_yph NUMBER(8,2) CHECK (predicted_yph >= 0),
    confidence_score NUMBER(3) CHECK (confidence_score BETWEEN 0 AND 100),
    algorithm_version VARCHAR2(20),
    computed_at TIMESTAMP DEFAULT SYSTIMESTAMP,
    CONSTRAINT fk_pred_field FOREIGN KEY (field_id) REFERENCES fields(field_id),
    CONSTRAINT fk_pred_crop FOREIGN KEY (crop_id) REFERENCES crops(crop_id)
);

-- 6. RESOURCE PLAN with units
CREATE TABLE resource_plan (
    plan_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    field_id NUMBER NOT NULL,
    crop_id NUMBER NOT NULL,
    plan_date DATE NOT NULL,
    fertilizer_n_kg NUMBER(8,2) CHECK (fertilizer_n_kg >= 0),
    fertilizer_p_kg NUMBER(8,2) CHECK (fertilizer_p_kg >= 0),
    fertilizer_k_kg NUMBER(8,2) CHECK (fertilizer_k_kg >= 0),
    water_liters NUMBER(10,2) CHECK (water_liters >= 0),
    cost_estimate NUMBER(10,2),
    recommended_date DATE,
    CONSTRAINT fk_plan_field FOREIGN KEY (field_id) REFERENCES fields(field_id),
    CONSTRAINT fk_plan_crop FOREIGN KEY (crop_id) REFERENCES crops(crop_id)
);

-- 7. ACTUAL YIELDS (NEW - for comparison with predictions)
CREATE TABLE actual_yields (
    yield_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    field_id NUMBER NOT NULL,
    crop_id NUMBER NOT NULL,
    harvest_date DATE NOT NULL,
    actual_yph NUMBER(8,2) CHECK (actual_yph >= 0),
    actual_total NUMBER(10,2),
    quality_grade VARCHAR2(20) CHECK (quality_grade IN ('A', 'B', 'C', 'D')),
    CONSTRAINT fk_actual_field FOREIGN KEY (field_id) REFERENCES fields(field_id),
    CONSTRAINT fk_actual_crop FOREIGN KEY (crop_id) REFERENCES crops(crop_id)
);

-- 8. AUDIT LOG with more details
CREATE TABLE audit_log (
    audit_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    table_name VARCHAR2(100) NOT NULL,
    operation VARCHAR2(20) NOT NULL CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
    record_id NUMBER,
    changed_by VARCHAR2(100) DEFAULT USER,
    changed_at TIMESTAMP DEFAULT SYSTIMESTAMP,
    old_values CLOB,
    new_values CLOB,
    ip_address VARCHAR2(45)
);

-- ============================================
-- INDEXES FOR PERFORMANCE
-- ============================================
CREATE INDEX idx_fields_location ON fields(location);
CREATE INDEX idx_crops_category ON crops(category);
CREATE INDEX idx_soil_field_date ON soil_samples(field_id, sample_date DESC);
CREATE INDEX idx_weather_field_date ON weather(field_id, measure_date DESC);
CREATE INDEX idx_pred_field_crop ON predicted_yields(field_id, crop_id);
CREATE INDEX idx_plan_field_date ON resource_plan(field_id, plan_date);
CREATE INDEX idx_yield_field_crop ON actual_yields(field_id, crop_id);
CREATE INDEX idx_audit_table_date ON audit_log(table_name, changed_at DESC);

-- ============================================
-- PUBLIC HOLIDAYS (Phase VII restriction rules)
-- Used to record public holidays that should block DML if they occur in the upcoming month
-- Insert upcoming month holidays into this table before running tests
-- Example insert:
-- INSERT INTO public_holidays(holiday_date, description) VALUES (DATE '2025-12-25', 'Christmas');
CREATE TABLE public_holidays (
    holiday_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    holiday_date DATE NOT NULL,
    description VARCHAR2(200),
    created_at TIMESTAMP DEFAULT SYSTIMESTAMP
);

-- ============================================
-- COMMENTS FOR DOCUMENTATION
-- ============================================
COMMENT ON TABLE fields IS 'Agricultural fields with area and soil information';
COMMENT ON TABLE crops IS 'Crop types with typical characteristics';
COMMENT ON TABLE soil_samples IS 'Soil test results for fields';
COMMENT ON TABLE weather IS 'Weather measurements for fields';
COMMENT ON TABLE predicted_yields IS 'ML model predictions for crop yields';
COMMENT ON TABLE resource_plan IS 'Resource allocation plans for fields';
COMMENT ON TABLE actual_yields IS 'Actual harvest results for validation';
COMMENT ON TABLE audit_log IS 'Audit trail for all data changes';

