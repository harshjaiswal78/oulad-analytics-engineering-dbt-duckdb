from __future__ import annotations

import argparse
from pathlib import Path

import duckdb


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Export DuckDB mart tables to CSV files")
    parser.add_argument(
        "--duckdb-path",
        default="/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt/oulad.duckdb",
        help="Path to DuckDB database file",
    )
    parser.add_argument(
        "--schema",
        default="analytics_mart",
        help="Schema containing mart tables",
    )
    parser.add_argument(
        "--output-dir",
        default="/Users/harshjaiswal/Documents/New project/oulad_tableau_dbt/exports/marts",
        help="Directory where CSV files will be written",
    )
    parser.add_argument(
        "--tables",
        nargs="*",
        default=None,
        help="Optional explicit list of tables to export. If omitted, all base tables in schema are exported.",
    )
    return parser.parse_args()


def list_tables(con: duckdb.DuckDBPyConnection, schema: str) -> list[str]:
    rows = con.execute(
        """
        select table_name
        from information_schema.tables
        where table_schema = ?
          and table_type = 'BASE TABLE'
        order by table_name
        """,
        [schema],
    ).fetchall()
    return [row[0] for row in rows]


def export_table(con: duckdb.DuckDBPyConnection, schema: str, table: str, output_dir: Path) -> Path:
    output_file = output_dir / f"{table}.csv"
    con.execute(
        f"""
        copy (select * from {schema}.{table})
        to ?
        (format csv, header true);
        """,
        [str(output_file)],
    )
    return output_file


def main() -> None:
    args = parse_args()
    db_path = Path(args.duckdb_path)
    out_dir = Path(args.output_dir)

    if not db_path.exists():
        raise FileNotFoundError(f"DuckDB database not found at: {db_path}")

    out_dir.mkdir(parents=True, exist_ok=True)

    con = duckdb.connect(str(db_path))

    available_tables = set(list_tables(con, args.schema))
    if not available_tables:
        raise RuntimeError(f"No base tables found in schema '{args.schema}'.")

    if args.tables:
        requested = args.tables
        missing = [t for t in requested if t not in available_tables]
        if missing:
            raise RuntimeError(
                f"Requested tables not found in schema '{args.schema}': {missing}. "
                f"Available: {sorted(available_tables)}"
            )
        tables_to_export = requested
    else:
        tables_to_export = sorted(available_tables)

    print(f"Exporting {len(tables_to_export)} table(s) from {args.schema} to {out_dir}")
    for table in tables_to_export:
        output_file = export_table(con, args.schema, table, out_dir)
        print(f"Exported {args.schema}.{table} -> {output_file}")

    con.close()


if __name__ == "__main__":
    main()
