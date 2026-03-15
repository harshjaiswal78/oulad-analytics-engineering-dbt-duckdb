# OULAD Student Performance & Attrition Analytics

End-to-end analytics engineering project using dbt + DuckDB to model OULAD data into dashboard-ready marts for executive and diagnostic reporting.

## Dashboard Link

- Looker Studio report: [Student Performance & Attrition Intelligence](https://lookerstudio.google.com/reporting/053e25a0-78e0-4e4e-9f10-13bbfcc08ee4)

## Problem Statement

The Open University Learning Analytics Dataset (OULAD) contains large, event-level student behavior, assessment, and registration data spread across multiple CSV files.  
Without a curated model layer, it is difficult to answer core business questions reliably:

- Why is withdrawal increasing?
- Which modules and cohorts are most at risk?
- How does engagement behavior link to outcomes?
- Where should intervention teams focus first?

## Solution Overview

This project delivers a production-style analytics workflow:

1. Ingest raw CSVs into DuckDB (`raw` schema).
2. Transform data with dbt through layered models:
   - `staging`: standardization, casting, source-aligned cleanup
   - `intermediate`: business logic, reusable aggregates, engineered features
   - `marts`: consumption-ready tables for BI
3. Validate quality with schema and singular tests.
4. Publish marts to CSV for external dashboard tools.

## Tech Stack

- **Data warehouse**: DuckDB
- **Transformation**: dbt Core (`dbt-duckdb`)
- **Ingestion/exports**: Python
- **Visualization**: Looker Studio / Tableau
- **Version control**: Git + GitHub

## Data Model

### Source Tables (raw)

- `courses`
- `assessments`
- `student_assessment`
- `student_info`
- `student_registration`
- `student_vle`
- `vle`

### Transformation Flow

```text
raw sources
   -> staging models (stg_*)
   -> intermediate models (int_*)
   -> marts
       -> mart_student_outcomes
       -> mart_module_presentation_summary
```

### Mart Definitions

| Model | Grain | Primary Key | Purpose |
|---|---|---|---|
| `analytics_mart.mart_student_outcomes` | 1 row per student per module-presentation | `student_module_key` | Student-level outcomes, engagement, assessment, and attrition analysis |
| `analytics_mart.mart_module_presentation_summary` | 1 row per module-presentation | `module_presentation_key` | Module benchmarking and executive trend summaries |

### Key Analytical Fields

- Outcome flags: `is_pass`, `is_withdrawn`
- Engagement: `total_clicks`, `active_days`, `engagement_band`
- Assessment: `avg_assessment_score`, `on_time_submission_rate`, `assessment_pass_rate`
- Context: `presentation_year`, `presentation_cycle`, `code_module`, `region`, `imd_band`

## KPI Logic Used in Dashboard

- **Total Students** = `COUNT(student_module_key)`
- **Pass Rate** = `AVG(is_pass)`
- **Withdrawal Rate** = `AVG(is_withdrawn)`
- **Fail Rate** = `AVG(CASE WHEN final_result = 'Fail' THEN 1 ELSE 0 END)`
- **At-Risk Rate** = `AVG(CASE WHEN final_result IN ('Fail','Withdrawn') THEN 1 ELSE 0 END)`
- **YoY Delta (pp)** = `Rate(2014) - Rate(2013)`

## Repository Structure

```text
models/
  staging/
  intermediate/
  marts/
scripts/
  ingest_to_duckdb.py
  export_marts_to_csv.py
tests/
docs/
  PROJECT_DOCUMENTATION.md
profiles.yml
dbt_project.yml
requirements.txt
```

## Setup and Run

### 1) Environment

```bash
cd "/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt"
uv venv --python 3.12 .venv
source .venv/bin/activate
uv pip install --python .venv/bin/python -r requirements.txt
```

### 2) Ingest CSV data into DuckDB

```bash
python scripts/ingest_to_duckdb.py \
  --data-dir "/Users/harshjaiswal/Downloads/anonymisedData" \
  --duckdb-path "/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt/oulad.duckdb"
```

### 3) Build dbt models

```bash
export DBT_PROFILES_DIR="/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt"
dbt debug
dbt run
dbt test
```

### 4) Export marts

```bash
python scripts/export_marts_to_csv.py \
  --duckdb-path "/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt/oulad.duckdb" \
  --schema analytics_mart \
  --output-dir "/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt/exports/marts"
```

## Data Quality and Best Practices

- Explicit grain and stable keys at intermediate and mart layers
- Model-level YAML documentation and schema tests
- Singular tests for business rules and quality controls
- Referential integrity checks across dependent entities
- Warning-level anomaly checks for known source-system inconsistencies

## Additional Documentation

- Detailed technical documentation: [`docs/PROJECT_DOCUMENTATION.md`](docs/PROJECT_DOCUMENTATION.md)

## Troubleshooting

- If `dbt` is not found: activate `.venv` and run `which dbt`
- If VS Code dbt extension cannot detect dbt: select `.venv/bin/python` interpreter
- If Python 3.13 causes environment issues: recreate using Python 3.12 via `uv venv --python 3.12`
