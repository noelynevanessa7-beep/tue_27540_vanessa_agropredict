# Data Dictionary

This project data dictionary documents main tables, columns, types and brief descriptions.

## fields
- field_id NUMBER PRIMARY KEY — surrogate id for each field
- name VARCHAR2(100) — friendly name
- area_ha NUMBER — area in hectares

## crops
- crop_id NUMBER PRIMARY KEY
- name VARCHAR2(100)
- typical_yield_per_ha NUMBER — historical typical yield (tonnes/ha)

## soil_samples
- sample_id NUMBER PRIMARY KEY
- field_id NUMBER (FK -> fields.field_id)
- ph NUMBER
- organic_matter NUMBER
- sample_date DATE

## weather
- weather_id NUMBER PRIMARY KEY
- field_id NUMBER (FK -> fields.field_id)
- measure_date DATE
- rainfall_mm NUMBER
- avg_temp_c NUMBER

Add more tables (plantings, inputs, predicted_yields) as project evolves.
