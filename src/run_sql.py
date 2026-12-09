"""SQL 파일을 실행하고 결과를 화면에 보여준 뒤 reports/results/에 CSV로 저장합니다.

사용법:
    python src/run_sql.py sql/01_category_sales.sql
    python src/run_sql.py sql/01_category_sales.sql --full   # 샘플이 있어도 전체 DB 사용

파일 하나에는 SELECT 문 하나만 넣어주세요. (WITH ... SELECT 는 하나로 칩니다)
"""
import argparse
import re
import sys
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parents[1]


def pick_db(full: bool) -> Path:
    full_db = ROOT / "data" / "hm.duckdb"
    sample_db = ROOT / "data" / "hm_sample.duckdb"
    if full and full_db.exists():
        return full_db
    if sample_db.exists() and not full:
        return sample_db
    if full_db.exists():
        return full_db
    sys.exit("DB가 없어요. 먼저 python src/build_db.py --sample 0.1 을 실행하세요.")


def strip_comments(sql: str) -> str:
    sql = re.sub(r"/\*.*?\*/", "", sql, flags=re.S)
    return "\n".join(line.split("--")[0] for line in sql.splitlines()).strip()


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("sql_file")
    parser.add_argument("--full", action="store_true", help="전체 DB(hm.duckdb) 사용")
    parser.add_argument("--rows", type=int, default=30, help="화면에 보여줄 행 수")
    args = parser.parse_args()

    path = Path(args.sql_file)
    sql = path.read_text(encoding="utf-8")
    if not strip_comments(sql).rstrip(";").strip():
        sys.exit(f"{path.name}: 아직 쿼리가 없어요. 주석의 힌트를 보고 작성해 보세요!")

    db = pick_db(args.full)
    print(f"[DB] {db.name}\n")
    con = duckdb.connect(str(db), read_only=True)
    try:
        df = con.sql(sql).df()
    except duckdb.Error as e:
        sys.exit(f"SQL 오류:\n{e}")
    finally:
        con.close()

    with __import__("pandas").option_context("display.width", 200, "display.max_columns", 20):
        print(df.head(args.rows).to_string())
    print(f"\n({len(df):,} 행)")

    out_dir = ROOT / "reports" / "results"
    out_dir.mkdir(parents=True, exist_ok=True)
    out = out_dir / f"{path.stem}.csv"
    df.to_csv(out, index=False, encoding="utf-8-sig")  # 엑셀에서 한글이 안 깨지게
    print(f"저장: {out.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
