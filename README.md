# AGRO-PREDICT

Comprehensive agricultural data prediction and monitoring repository developed for the AGRO-PREDICT project. This repository contains database schema, ETL scripts, PL/SQL packages, analytics queries, documentation, and dashboards for measuring KPIs and producing monitoring reports.

---

## Table of Contents
- Project Overview
- Architecture & Components
- Repository Structure
- Getting Started
- Database Setup
- PL/SQL Packages
- Scripts and Queries
- Testing
- Deployment & Auditing
- Contributing


## Project Overview

AGRO-PREDICT is a data-driven solution to ingest, process, store, and analyze agricultural data for predictive analytics and operational monitoring. The system centralizes data within an Oracle database and exposes analytic queries and dashboards for end-users.

Goals:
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

- `database/scripts/` - SQL scripts for schema, inserts, triggers, auditing, rules, and tests.
- `plsql-packages/` - PL/SQL package specification and body (`agro_predict_pkg.pks`, `agro_predict_pkg.pkb`).
- `queries/` - Reusable SQL queries for analytics and audit.
- `documentation/` - Architecture, design, and presentation materials.
- `business_intelligence/` - BI requirements, dashboards and KPI definitions.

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

## Database Setup

- `create.sql` - primary DDL for tables, constraints, sequences, and indexes.
- `insert.sql` - seed and sample data to facilitate testing.
- `Phase7_triggers.sql` - triggers used for auditing and data-restriction enforcement.
- `Phase7_auditing.sql` - auditing schema and procedures.

Notes:
- Review sequences and grants before running in a shared environment.
- Back up existing schemas if running against a live database.

## PL/SQL Packages

The `plsql-packages` directory contains `agro_predict_pkg` specification and body which implement core business logic such as data validation, scoring, prediction orchestration, and helper utilities.

To compile, use your database client to run the `.pks` followed by the `.pkb` file. Check compilation errors via `USER_ERRORS` or your IDE's errors pane.

## Scripts and Queries

- `queries/analytics_queries.sql` - analytical queries used by dashboards and KPIs.
- `queries/audit_queries.sql` - queries to review audit trails and trigger logs.
- `database/scripts/Phase6_*.sql` - helper procedures, functions and packages used in earlier phases.

## Testing

- `database/scripts/tests.sql` contains sample test cases and validation queries to verify integrity and business logic.
- Run the provided tests in a non-production environment.

## Deployment & Auditing

Deployment steps vary by environment but typically include running DDL, seeding data, compiling packages, and enabling scheduled jobs.

Auditing:
- Triggers and auditing procedures log data changes and access; see `Phase7_auditing.sql` and `Phase7_triggers.sql`.

Phase VII — Restriction Rules & Tests:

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


## Contributing

Please open issues or pull requests for improvements. Include the following in contributions:
- A clear description of the change
- Related SQL scripts or PL/SQL code
- Tests demonstrating the change


