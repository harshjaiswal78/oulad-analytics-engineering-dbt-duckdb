# OULAD Analytics dbt Project (DuckDB -> Tableau/Looker)

This repository builds a production-style analytics pipeline for the OULAD dataset:

1. Ingest raw CSV files into DuckDB (`raw` schema)
2. Transform with dbt across three layers
   - `staging` -> standardization and typing
   - `intermediate` -> reusable business logic
   - `marts` -> dashboard-ready fact tables
3. Export marts to CSV for BI tooling

Detailed documentation is available in [`docs/PROJECT_DOCUMENTATION.md`](docs/PROJECT_DOCUMENTATION.md).

## Architecture

- **Warehouse**: DuckDB
- **Transformation framework**: dbt Core + dbt-duckdb
- **Primary BI outputs**:
  - `analytics_mart.mart_student_outcomes`
  - `analytics_mart.mart_module_presentation_summary`

## Repository Structure

```text
models/
  staging/       # source declarations and clean staging views
  intermediate/  # business logic and aggregations
  marts/         # final dashboard tables
scripts/
  ingest_to_duckdb.py
  export_marts_to_csv.py
tests/           # singular data quality tests
profiles.yml     # dbt DuckDB connection profile
dbt_project.yml  # dbt project config
```

## Quick Start

### 1) Create environment and install dependencies

```bash
cd "/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt"

# Recommended for dbt compatibility
uv venv --python 3.12 .venv
source .venv/bin/activate
uv pip install --python .venv/bin/python -r requirements.txt
```

### 2) Ingest OULAD CSV files into DuckDB

```bash
python scripts/ingest_to_duckdb.py \
  --data-dir "/Users/harshjaiswal/Downloads/anonymisedData" \
  --duckdb-path "/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt/oulad.duckdb"
```

### 3) Build and test dbt models

```bash
export DBT_PROFILES_DIR="/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt"
dbt debug
dbt run
dbt test
```

### 4) Export final marts for BI

```bash
python scripts/export_marts_to_csv.py \
  --duckdb-path "/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt/oulad.duckdb" \
  --schema analytics_mart \
  --output-dir "/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt/exports/marts"
```

## Modeling Standards Applied

- Explicit model grain with deterministic keys
- Layered model design (`staging` / `intermediate` / `marts`)
- Source declarations and schema tests per model YAML
- Singular tests for business rules and anomaly checks
- Referential integrity tests across key entities
- Dashboard-oriented marts with stable KPI fields

## Dashboard Consumption Notes

- Use `mart_student_outcomes` for student-level performance and attrition analysis.
- Use `mart_module_presentation_summary` for module-presentation level benchmarking.
- Do not join marts by `id_student` alone in BI. Use the modeled keys and intended grains.

## Troubleshooting

- If `dbt` is not found, activate `.venv` and verify `which dbt`.
- If VS Code dbt extension cannot detect dbt, set interpreter to `.venv/bin/python`.
- If Python 3.13 causes venv issues, use Python 3.12 with `uv venv --python 3.12`.
