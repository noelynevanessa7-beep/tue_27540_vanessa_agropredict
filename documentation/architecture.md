# Architecture

High-level architecture for AGRO-PREDICT

Components:
- Data sources: CSV files, sensor feeds, external weather APIs
- Staging: staging tables or files loaded into the database
- Database: Oracle with schema objects and PL/SQL packages (stored under `database/scripts/`)
- ETL: scheduled jobs to ingest CSVs and external feeds (e.g., SQL*Loader, workflows)
- BI: dashboards that query materialized views or pre-aggregated tables

Deployment notes:
- Nightly batch for predicted yields
- Consider partitioning `weather` and `soil_samples` by date for performance
- Secure access: separate service accounts for ETL and BI
