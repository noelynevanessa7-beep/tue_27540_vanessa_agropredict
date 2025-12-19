# KPI Definitions

Define the metrics used in dashboards and reports.

- Estimated Total Yield (tonnes): SUM(area_ha * predicted_yield_per_ha)
- Fertilizer Required (kg): SUM(area_ha * fertilizer_rate_kg_per_ha)
- Data Completeness (%): percent of expected weather/soil records received per field
- Average Soil pH: AVG(ph) over a selected period

For each KPI include:
- SQL definition
- Source tables/views
- Refresh cadence
- Owner
