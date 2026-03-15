# OULAD Analytics Project Documentation

## 1) Project Overview

This project operationalizes the OULAD dataset into analytics-ready marts for dashboarding.
The implementation follows dbt best practices for modularity, testing, and grain clarity.

Core objective:
- Explain student outcomes (Pass, Fail, Withdrawn, Distinction)
- Diagnose engagement and assessment behavior patterns
- Enable executive and diagnostic dashboards in Tableau/Looker

## 2) Source Data

The pipeline ingests seven CSV files into DuckDB `raw` schema:

- `courses`
- `assessments`
- `student_assessment`
- `student_info`
- `student_registration`
- `student_vle`
- `vle`

## 3) Data Platform and Tooling

- DuckDB (local analytical warehouse)
- dbt Core + dbt-duckdb
- Python scripts for ingestion and CSV exports

## 4) Modeling Layers

### 4.1 Staging Layer (`analytics_stg`)

Purpose:
- Standardize names
- Cast data types
- Clean obvious null/format issues
- Expose stable source-facing models

### 4.2 Intermediate Layer (`analytics_int`)

Purpose:
- Centralize reusable business logic
- Create student/module snapshots
- Build engagement and assessment helper models

### 4.3 Mart Layer (`analytics_mart`)

Purpose:
- Publish dashboard-ready curated datasets with clear grain

Primary mart tables:
- `mart_student_outcomes`
- `mart_module_presentation_summary`

## 5) Grain and Keys (Critical)

### 5.1 `mart_student_outcomes`

- Grain: one row per student per module presentation
- Primary business key: `student_module_key`

### 5.2 `mart_module_presentation_summary`

- Grain: one row per module presentation
- Primary business key: `module_presentation_key`

### 5.3 Key intermediate grains

- `int_student_assessment_performance`: `assessment_result_key`
- `int_student_vle_activity`: `student_presentation_key`

## 6) KPI Definitions

Common executive KPIs:

- Total Students
  - `COUNT(student_module_key)`

- Pass Rate
  - `AVG(is_pass)`

- Withdrawal Rate
  - `AVG(is_withdrawn)`

- Fail Rate
  - `AVG(CASE WHEN final_result = 'Fail' THEN 1 ELSE 0 END)`

- At-Risk Rate
  - `AVG(CASE WHEN final_result IN ('Fail','Withdrawn') THEN 1 ELSE 0 END)`

- Engagement Gap (Pass)
  - `Pass Rate (High Engagement) - Pass Rate (Low Engagement)`

## 7) Testing and Data Quality

The project includes both:

- Schema tests in model YAML files
  - `not_null`
  - `unique`
  - accepted domain checks

- Singular tests in `tests/`
  - grain uniqueness checks
  - rate bounds checks
  - score/weight consistency checks
  - referential integrity checks
  - business-rule checks (for example withdrawal consistency)

Known real-world data quality caveats are intentionally handled using warning-level anomaly tests where appropriate.

## 8) Build and Run Instructions

### Environment

```bash
cd "/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt"
uv venv --python 3.12 .venv
source .venv/bin/activate
uv pip install --python .venv/bin/python -r requirements.txt
```

### Ingestion

```bash
python scripts/ingest_to_duckdb.py \
  --data-dir "/Users/harshjaiswal/Downloads/anonymisedData" \
  --duckdb-path "/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt/oulad.duckdb"
```

### dbt Build

```bash
export DBT_PROFILES_DIR="/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt"
dbt debug
dbt run
dbt test
```

### Mart Export

```bash
python scripts/export_marts_to_csv.py \
  --duckdb-path "/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt/oulad.duckdb" \
  --schema analytics_mart \
  --output-dir "/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt/exports/marts"
```

## 9) BI Consumption Guidance

Recommended usage:

- Use `mart_student_outcomes` for student-level analytics and cohort diagnostics.
- Use `mart_module_presentation_summary` for module benchmark and executive summaries.

Avoid:

- Joining marts on `id_student` only without respecting grain.
- Mixing module-presentation and student-module metrics in one visual without proper aggregation logic.

## 10) Dashboard Storyline (Suggested)

Page 1: Executive Summary
- Outcome rates, year/cycle trends, module and regional risk signals

Page 2: Diagnostic Deep Dive
- Engagement vs performance behavior
- Cohort-level attrition patterns

Page 3: Intervention and Monitoring
- Priority module-region matrix
- action-oriented risk tracking

## 11) Operational Notes

- Keep DuckDB file local and out of Git.
- Rebuild marts after fresh ingestion for reproducible dashboard outputs.
- Version control only project code, tests, and documentation.

