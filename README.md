# AGRO-PREDICT SYSTEM 

**Category:** Agriculture
**Student Name:** Kalaki Noelyn Vanessa
**Student ID:** 27540



## Table of Contents
- [Project Overview](#project-overview)
- [Problem Statement](#problem-statement)
- [Key Objectives](#key-objectives) 
- [Architecture & Components](#architecture--components)
- [Repository Structure](#repository-structure)
- [Getting Started](#getting-started)
- [Documentation](#documentation)
- [Screenshots](#screenshots)
- [Database Objects](#database-objects)
- [Business Intelligence](#business-intelligence)
- [Contributing](#contributing)


## Project Overview

AGRO-PREDICT is a data-driven solution to ingest, process, store, and analyze agricultural data for predictive analytics and operational monitoring. The system centralizes data within an Oracle database and exposes analytic queries and dashboards for end-users. It also helps farmers, agronomists, and agricultural planners make accurate, data-driven crop yield predictions. 

The system integrates multiple agricultural data sources including:

Soil nutrient analysis
Weather conditions
Crop characteristics
Field properties
Historical and predicted yield data  

## Problem Statement

Farmers and agricultural planners often face uncertainty when predicting crop yields due to:

Variability in soil fertility
Unpredictable weather patterns
Limited historical data analysis
Manual planning and estimation errors

These challenges lead to poor resource allocation, reduced yields, financial losses, and inefficient land usage.

AgroPredict addresses these issues by providing automated yield predictions, performance analysis, and resource planning insights using structured agricultural data and advanced database analytics.

## Key Objectives

Analyze Agricultural Data
- Combine soil, weather, crop, and field data for comprehensive analysis

Predict Crop Yields
- Generate reliable yield predictions using historical and environmental data

Enable Data-Driven Decisions
- Support farmers and planners with factual insights instead of assumptions

Optimize Resource Planning
- Assist in fertilizer, water, and cost planning

Ensure Traceability
- Maintain complete audit logs for system operations

Support Scalability
- Design a modular architecture for future enhancements  

- Provide a robust schema for agronomic observations and predictions
- Implement stored procedures and packages for transformation and validation
- Enable auditing, restriction rules, and triggers to ensure data integrity
- Deliver analytics queries and dashboard-ready datasets

## Architecture & Components

- Oracle Database: central data store with schemas, tables, constraints, views, and indexes.
- PL/SQL Packages: business logic encapsulated in `plsql-packages/`.
- ETL / Scripts: DDL and DML scripts under `database/scripts/` used to create schema objects and seed data.
- Queries: analytics and audit SQL in `queries/` for reporting.
- Documentation: design decisions, data dictionary, and architecture notes in `documentation/`.

## Repository Structure

Top-level layout (important files and directories):

```
tue27540_vanessa_AGROPREDICT/
|
├─ business_intelligence/
│  ├─ bi_requirements.md
│  ├─ dashboards.md
│  ├─ kpi_definitions.md
│  └─ mockup_images/
├─ database/
│  └─ scripts/
│     ├─ create.sql
│     ├─ generate_sample_data.sql
│     ├─ insert.sql
│     ├─ Phase6_cursors.sql
│     ├─ Phase6_functions.sql
│     ├─ Phase6_packages.sql
│     ├─ Phase7_auditing.sql
│     ├─ Phase7_restriction_rule.sql
│     ├─ Phase7_testing.sql
│     ├─ Phase7_tests.sql
│     ├─ Phase7_triggers.sql
│     └─ tests.sql
├─ plsql-packages/
│  ├─ agro_predict_pkg.pkb
│  └─ agro_predict_pkg.pks
├─ queries/
│  ├─ analytics_queries.sql
│  ├─ audit_queries.sql
│  └─ data_retrieval.sql
├─ documentation/
│  ├─ architecture.md
│  ├─ data_dictionary.md
│  ├─ design_decisions.md
│  ├─ Phase1_problem_statement.md
│  └─ presentation/
│     └─ AGRO-PREDICT_presentation.md
└─ screenshots/


```

## Getting Started

Prerequisites:
- Oracle Database (version compatible with PL/SQL packages provided)
- SQL*Plus, SQLcl, or an IDE like SQL Developer or DBeaver
- Access credentials with privileges to create schemas, tables, and objects

Basic steps:

1. Clone the repository:

```bash
git clone <repo-url>
cd AGRO-PREDICT
```

2. Review `database/scripts/create.sql` to inspect DDL and ensure compatibility.

3. Run the schema creation and seed scripts (example using SQL*Plus):

```sql
@database/scripts/create.sql
@database/scripts/insert.sql
```

4. Compile PL/SQL packages from `plsql-packages/` (use your IDE or SQL*Plus):

```sql
@plsql-packages/agro_predict_pkg.pks
@plsql-packages/agro_predict_pkg.pkb
```

Database Setup

- `create.sql` - primary DDL for tables, constraints, sequences, and indexes.
- `insert.sql` - seed and sample data to facilitate testing.
- `Phase7_triggers.sql` - triggers used for auditing and data-restriction enforcement.
- `Phase7_auditing.sql` - auditing schema and procedures.

Notes:
- Review sequences and grants before running in a shared environment.
- Back up existing schemas if running against a live database.

 PL/SQL Packages

The `plsql-packages` directory contains `agro_predict_pkg` specification and body which implement core business logic such as data validation, scoring, prediction orchestration, and helper utilities.

To compile, use your database client to run the `.pks` followed by the `.pkb` file. Check compilation errors via `USER_ERRORS` or your IDE's errors pane.

 Scripts and Queries

- `queries/analytics_queries.sql` - analytical queries used by dashboards and KPIs.
- `queries/audit_queries.sql` - queries to review audit trails and trigger logs.
- `database/scripts/Phase6_*.sql` - helper procedures, functions and packages used in earlier phases.

Testing

- `database/scripts/tests.sql` contains sample test cases and validation queries to verify integrity and business logic.
- Run the provided tests in a non-production environment.

 Deployment & Auditing

Deployment steps vary by environment but typically include running DDL, seeding data, compiling packages, and enabling scheduled jobs.

Auditing:
- Triggers and auditing procedures log data changes and access; see `Phase7_auditing.sql` and `Phase7_triggers.sql`.



- Purpose: The project implements a mandatory Phase VII restriction rule that blocks DML (INSERT/UPDATE/DELETE)
	on core tables during weekdays (Monday–Friday) and on public holidays listed in the `public_holidays` table
	(holidays within the upcoming month are considered for automated tests).

- Where to find the implementation:
	- `database/scripts/Phase7_triggers.sql` — defines `restriction_pkg` and BEFORE/AFTER triggers on core tables (`FIELDS`, `CROPS`, `SOIL_SAMPLES`, `WEATHER`, `PREDICTED_YIELDS`, `RESOURCE_PLAN`, `ACTUAL_YIELDS`).
	- `database/scripts/Phase7_auditing.sql` — `log_audit` procedure used by triggers to write `audit_log` entries.
	- `database/scripts/create.sql` — now includes `public_holidays` table used by restriction logic.

- How the rule works:
	1. A BEFORE trigger calls `restriction_pkg.enforce_restriction` which checks `TRUNC(SYSDATE)`:
		 - If today is a weekday (Mon–Fri), DML is blocked.
		 - If today is listed in `public_holidays`, DML is blocked.
	2. Denied attempts are logged using `log_audit` before an error is raised, so audit trail captures both allowed and denied attempts.

- Quick manual test steps (safe to run in a development environment):
	1. Add a test holiday for today (this forces the restriction to apply immediately):

```sql
INSERT INTO public_holidays(holiday_date, description) VALUES (TRUNC(SYSDATE), 'TEST HOLIDAY');
COMMIT;
```

	2. Run the Phase VII test script to attempt blocked and allowed DML and report results:

```sql
@database/scripts/Phase7_tests.sql
```

	3. Check audit results:

```sql
SELECT * FROM audit_log WHERE table_name IN ('FIELDS','CROPS','SOIL_SAMPLES','WEATHER') ORDER BY changed_at DESC;
```

- Notes and caveats:
	- The restriction checks `SYSDATE`; to test weekend behavior, run the same tests on a Saturday or Sunday, or temporarily remove the holiday row.
	- Triggers are best-effort for auditing; the `log_audit` procedure swallows exceptions to avoid blocking business logic.

## Documentation
Database Documentation

   Data Dictionary – Detailed table and column definitions
   Schema Design – Logical and physical schema
   Architecture Overview – System components and data flow

Query Scripts
   Data Retrieval Queries
   Analytical Queries
   Audit Queries

## Screenshots 
Database Creation

![alt text
](<screenshots/database creation.PNG>)

Tablespace Configuration

![
](<screenshots/tablespace configuration.PNG>)

Alter Table

![
](<screenshots/alter table.PNG>)

ER Diagram 

![
](screenshots/erdiagram.PNG)

Process Flow Diagram

![
](<screenshots/business model.PNG>)

Procedures & Triggers

![
](<screenshots/procedures 1.PNG>)
![
](<screenshots/procedures 2.PNG>)
![
](screenshots/procedures.PNG) 

![
](screenshots/triggers.PNG)

Test Results 

![
](<screenshots/tests 1.PNG>)

![
](screenshots/tests.PNG)



## Database Objects

Tables

   CROPS – Crop types and agronomic characteristics
   FIELDS – Agricultural field information
   SOIL_SAMPLES – Soil nutrient analysis results
   WEATHER – Weather measurements per field
   PREDICTED_YIELDS – System-generated yield predictions
   ACTUAL_YIELDS – Recorded harvest results
   RESOURCE_PLAN – Fertilizer and water planning
   AUDIT_LOG – System operation tracking 


![
](<screenshots/Actual_yields table.PNG>)

![
](<screenshots/audit_logs table.PNG>)

![
](<screenshots/Crops table.PNG>)

![
](<screenshots/fields table.PNG>)

![
](<screenshots/predicted_yields table.PNG>)

![
](<screenshots/public_holidays table.PNG>)

![
](<screenshots/resource_plan table.PNG>)

![
](<screenshots/soil_samples table.PNG>)

![
](<screenshots/weather table.PNG>)


Packages

![
](screenshots/packages.PNG)

Functions

![
](screenshots/functions.PNG)
 

## Business Intelligence

BI Requirements

   Yield trends by crop and field
   Prediction accuracy analysis
   Resource utilization efficiency

Key Performance Indicators (KPIs)

   Average predicted vs actual yield variance
   Yield growth rate per crop
   Resource cost efficiency
   Prediction confidence score trends

## Contributing

Please open issues or pull requests for improvements. Include the following in contributions:
- A clear description of the change
- Related SQL scripts or PL/SQL code
- Tests demonstrating the change



