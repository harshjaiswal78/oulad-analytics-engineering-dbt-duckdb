from __future__ import annotations

import argparse
from pathlib import Path

import duckdb


TABLE_FILE_MAP = {
    "courses": "courses.csv",
    "assessments": "assessments.csv",
    "student_assessment": "studentAssessment.csv",
    "student_info": "studentInfo.csv",
    "student_registration": "studentRegistration.csv",
    "student_vle": "studentVle.csv",
    "vle": "vle.csv",
}


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Ingest OULAD CSV files into DuckDB raw schema")
    parser.add_argument(
        "--data-dir",
        default="/Users/harshjaiswal/Downloads/anonymisedData",
        help="Directory containing source CSV files",
    )
    parser.add_argument(
        "--duckdb-path",
        default="/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt/oulad.duckdb",
        help="Path to DuckDB database file",
    )
    return parser.parse_args()


def validate_inputs(data_dir: Path) -> None:
    missing = [csv_name for csv_name in TABLE_FILE_MAP.values() if not (data_dir / csv_name).exists()]
    if missing:
        raise FileNotFoundError(f"Missing required CSV files: {missing}")


def ingest(data_dir: Path, duckdb_path: Path) -> None:
    duckdb_path.parent.mkdir(parents=True, exist_ok=True)

    con = duckdb.connect(str(duckdb_path))
    con.execute("create schema if not exists raw")

    for table_name, csv_name in TABLE_FILE_MAP.items():
        csv_path = data_dir / csv_name
        print(f"Loading {csv_name} -> raw.{table_name}")

        con.execute(
            f"""
            create or replace table raw.{table_name} as
            select *
            from read_csv_auto(
                ?,
                header=true,
                sample_size=-1,
                ignore_errors=false
            )
            """,
            [str(csv_path)],
        )

    con.close()


def main() -> None:
    args = parse_args()
    data_dir = Path(args.data_dir)
    duckdb_path = Path(args.duckdb_path)

    validate_inputs(data_dir)
    ingest(data_dir, duckdb_path)
    print(f"Done. DuckDB updated at: {duckdb_path}")


if __name__ == "__main__":
    main()
