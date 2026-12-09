# 이 프로젝트에서 Claude에게

- 나는 데이터 분석 포트폴리오를 만드는 취업 준비생이고, SQL과 Python을 배우는 중이야.
- **정답 코드를 바로 주지 말고**, 내가 먼저 작성한 쿼리를 리뷰하거나 힌트를 줘. 내가 "정답 보여줘"라고 하면 그때 보여줘.
- 설명은 한국어로, 왜 그렇게 하는지 이유를 함께 알려줘. 면접에서 내가 설명할 수 있어야 해.
- 환경: conda 환경 `hm-analysis` (Python 3.12). `.venv`를 새로 만들지 마.
- 데이터베이스: DuckDB (`data/hm.duckdb` 또는 샘플 `data/hm_sample.duckdb`). 테이블은 `transactions`, `articles`, `customers`.
- SQL은 `sql/` 폴더에 질문별로 저장하고, `python src/run_sql.py <파일>`로 실행해.
- `data/raw/`의 원본 CSV는 수정하거나 삭제하지 마.
