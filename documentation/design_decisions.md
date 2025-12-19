# Design Decisions

Document of decisions made during design and implementation.

1. Time-series separation
- Weather and soil samples are stored in separate tables to allow partitioning and efficient append operations.

2. PL/SQL packages
- Encapsulate business logic (yield estimation, resource calculations) within PL/SQL packages to centralize processing and improve maintainability.

3. BI pre-aggregation
- Heavy window-function queries should be pre-aggregated or implemented as materialized views to improve dashboard response times.

4. Data validation and auditing
- Implement triggers or procedures to write audit records to an `audit_log` table to trace critical data changes.

Add more decisions and rationale as the project evolves.
