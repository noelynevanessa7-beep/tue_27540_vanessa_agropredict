# BI Requirements

This document lists requirements for dashboards, KPIs and data sources for AGRO-PREDICT.

## Dashboards
- Executive dashboard: total estimated yield, top-performing fields, resource allocation summary
- Audit dashboard: data load status, missing samples, anomalies
- Performance dashboard: yields over time, rolling rainfall, soil health trends

## Data sources
- `fields`, `crops`, `soil_samples`, `weather`
- Predicted yields view (to be created from PL/SQL or scheduled jobs)

## Refresh cadence
- Weather: daily
- Soil samples: weekly (or when received)
- Predicted yields: nightly batch

## Access & security
- BI users read-only accounts; ETL service account with write access to staging tables

## Deliverables
- Pre-aggregated tables or materialized views for heavy window-function queries
- Documentation of KPI calculations and data lineage
