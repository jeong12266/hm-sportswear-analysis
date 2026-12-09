# H&M 스포츠웨어 카테고리 분석

> **"스포츠 카테고리는 충성 고객을 만드는가?"**
> H&M의 2년치 실거래 데이터(약 3,100만 건)로 Sport 카테고리의 성장성과 고객 가치를 분석하고, 상품·마케팅 전략을 제안합니다.

## 1. 배경

- 2020년 코로나19 이후 재택·홈트레이닝이 늘면서 애슬레저(운동복을 일상복처럼 입는 트렌드) 수요가 커졌습니다.
- H&M은 Ladieswear, Menswear, Divided, Baby/Children, **Sport** 등 여러 카테고리를 운영합니다.
- 이 프로젝트는 **"H&M이 Sport 카테고리에 더 투자해야 하는가?"**를 데이터로 판단합니다.

## 2. 핵심 질문

| # | 질문 | 관점 |
|---|---|---|
| Q1 | Sport 매출 비중은 어떻게 변해왔나? 2020년 이후 달라졌나? | 시장 |
| Q2 | Sport 안에서 어떤 상품이 매출을 이끄나? | 상품(MD) |
| Q3 | Sport를 사는 고객은 누구인가? | 고객 |
| Q4 | Sport로 처음 구매한 고객은 재구매를 더 많이 하나? | 리텐션 |
| Q5 | Sport 고객은 무엇을 함께 사나? | 교차판매 |

자세한 지표 정의와 일정은 [docs/analysis_plan.md](docs/analysis_plan.md)에 있습니다.

## 3. 데이터

- 출처: [Kaggle - H&M Personalized Fashion Recommendations](https://www.kaggle.com/competitions/h-and-m-personalized-fashion-recommendations)
- 기간: 2018-09 ~ 2020-09
- 테이블: `transactions`(거래), `articles`(상품), `customers`(고객)
- 원본 데이터는 용량 때문에 GitHub에 올리지 않습니다(`data/raw/`는 .gitignore 처리).

## 4. 기술 스택

- **SQL (DuckDB)**: 집계, CTE, 윈도우 함수, 코호트 분석
- **Python**: pandas, matplotlib/seaborn, scipy(통계 검정)
- **대시보드**: Tableau Public 또는 Power BI (예정)

## 5. 폴더 구조

```
hm-sportswear-analysis/
├── data/
│   ├── raw/            # Kaggle CSV 원본 (git 제외)
│   └── *.duckdb        # 변환된 데이터베이스 (git 제외)
├── docs/
│   └── analysis_plan.md
├── sql/                # 질문별 SQL 쿼리 (01 ~ 05)
├── notebooks/          # 분석·시각화 노트북
├── src/
│   ├── build_db.py     # CSV → DuckDB 변환
│   └── run_sql.py      # SQL 파일 실행 → 결과 CSV 저장
├── reports/
│   ├── figures/        # 그래프 이미지
│   └── results/        # 쿼리 결과 CSV
├── environment.yml
└── README.md
```

## 6. 실행 방법

```bash
# 1) 환경 만들기 (처음 한 번)
conda env create -f environment.yml
conda activate hm-analysis

# 2) Kaggle CSV 3개를 data/raw/ 에 넣은 뒤 DB 만들기
python src/build_db.py --sample 0.1   # 고객 10%만 샘플 (빠름, 연습용)
python src/build_db.py                # 전체 데이터

# 3) SQL 실행
python src/run_sql.py sql/01_category_sales.sql
```

## 7. 결과 요약

> 분석을 마친 뒤 작성합니다. 핵심 숫자 3개와 그래프 1~2개만 넣으세요.

## 8. 인사이트와 제안

> 분석을 마친 뒤 작성합니다. "그래서 회사는 무엇을 해야 하나?"에 답하세요.

## 9. 한계와 다음 단계

- 가격(`price`)은 원화나 달러가 아니라 정규화된 값이라 절대 금액은 알 수 없고, 비중과 추이 비교만 가능합니다.
- 첫 달(2018-09)과 마지막 달(2020-09)은 일부 기간만 들어 있습니다.
