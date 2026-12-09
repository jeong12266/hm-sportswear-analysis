"""Kaggle H&M CSV 파일을 DuckDB 데이터베이스로 변환합니다.

사용법:
    python src/build_db.py               # 전체 데이터 -> data/hm.duckdb
    python src/build_db.py --sample 0.1  # 고객 10% 샘플 -> data/hm_sample.duckdb
"""
import argparse
import sys
import time
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
FILES = {
    "articles": "articles.csv",
    "customers": "customers.csv",
    "transactions": "transactions_train.csv",
}


def main() -> None:
    parser = argparse.ArgumentParser(description="H&M CSV -> DuckDB")
    parser.add_argument(
        "--sample", type=float, default=None,
        help="고객 비율로 샘플링 (0~1 사이, 예: 0.1 = 10%%)",
    )
    args = parser.parse_args()

    if args.sample is not None and not (0 < args.sample <= 1):
        sys.exit("--sample 값은 0보다 크고 1 이하여야 해요. 예: --sample 0.1")

    missing = [f for f in FILES.values() if not (RAW / f).exists()]
    if missing:
        sys.exit(
            "data/raw/ 폴더에 아래 파일이 없어요:\n  - "
            + "\n  - ".join(missing)
            + "\nKaggle에서 CSV를 받아 data/raw/ 에 넣어주세요. (images 폴더는 필요 없어요)"
        )

    db_path = ROOT / "data" / ("hm_sample.duckdb" if args.sample else "hm.duckdb")
    print(f"DB 파일: {db_path}")
    con = duckdb.connect(str(db_path))
    start = time.time()

    def csv(name: str) -> str:
        return (RAW / FILES[name]).as_posix()

    # article_id, product_code는 앞자리 0을 지키기 위해 문자(VARCHAR)로 읽습니다.
    print("1/3 articles 읽는 중...")
    con.execute(f"""
        CREATE OR REPLACE TABLE articles AS
        SELECT * FROM read_csv('{csv("articles")}', header = true,
            types = {{'article_id': 'VARCHAR', 'product_code': 'VARCHAR'}})
    """)

    # 샘플링: customer_id 해시값으로 고객을 고르면 실행할 때마다 같은 고객이 뽑힙니다.
    sample_filter = ""
    if args.sample:
        cutoff = int(args.sample * 1000)
        sample_filter = f"WHERE hash(customer_id) % 1000 < {cutoff}"

    print("2/3 customers 읽는 중...")
    con.execute(f"""
        CREATE OR REPLACE TABLE customers AS
        SELECT * FROM read_csv('{csv("customers")}', header = true,
            types = {{'customer_id': 'VARCHAR', 'age': 'INTEGER'}})
        {sample_filter}
    """)

    print("3/3 transactions 읽는 중... (전체 데이터는 몇 분 걸릴 수 있어요)")
    con.execute(f"""
        CREATE OR REPLACE TABLE transactions AS
        SELECT * FROM read_csv('{csv("transactions")}', header = true,
            types = {{'t_dat': 'DATE', 'customer_id': 'VARCHAR', 'article_id': 'VARCHAR',
                      'price': 'DOUBLE', 'sales_channel_id': 'INTEGER'}})
        {sample_filter}
    """)

    print(f"\n완료! ({time.time() - start:.0f}초)\n")
    for table in FILES:
        n = con.sql(f"SELECT COUNT(*) FROM {table}").fetchall()[0][0]
        print(f"  {table:<13} {n:>12,} 행")

    lo, hi = con.sql("SELECT MIN(t_dat), MAX(t_dat) FROM transactions").fetchall()[0]
    print(f"\n  거래 기간: {lo} ~ {hi}")
    groups = con.sql(
        "SELECT DISTINCT index_group_name FROM articles ORDER BY 1"
    ).fetchall()
    print("  카테고리(index_group_name):", ", ".join(g[0] for g in groups))
    con.close()


if __name__ == "__main__":
    main()
