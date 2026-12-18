# H&M 스포츠웨어 카테고리 분석

> **"H&M은 Sport에 더 투자해야 하는가?"**
- 2020년 1~8월, 5개 카테고리 중 Sport만 전년 같은 기간 대비 성장 (+10%, 전체 -12%) / 매출 비중 +0.95%p (3.80% -> 4.75%)
- Sport 구매자의 객단가 차이는 투자의 근거가 되지 못함 (상품 수를 맞추면 -7 ~ +4%)
- Sport 구매자의 재구매율도 투자의 근거가 되지 못함 (카테고리 수를 맞추면 -1.7%p)
- 다른 카테고리와 함께 구매(65%)도 투자의 근거가 되지 못함 (Divided가 68%로 더 높음)
- 성장은 했지만 규모가 작고(전체 감소분의 3%) 더 투자하기에는 근거가 부족함 -> **전면 투자 보류, 작은 테스트로 먼저 검증**

> H&M이 Kaggle에 공개한 2년치 거래 데이터(약 3,100만 건)로 Sport 카테고리의 성장성과 고객 가치를 분석하고, 상품·마케팅 전략을 제안합니다.

## 1. 배경

- 2020년 코로나19 이후 재택·홈트레이닝이 늘면서 애슬레저(운동복을 일상복처럼 입는 트렌드) 수요가 커졌다는 이야기가 많았습니다.
- H&M은 Ladieswear, Menswear, Divided, Baby/Children, **Sport** 등 여러 카테고리를 운영합니다.
- 이 프로젝트는 H&M의 Sport 카테고리 수요도 커졌는지 확인하고, 이를 바탕으로 "**더 투자해야 하는가?**"를 데이터로 판단합니다.

## 2. 핵심 질문

| # | 질문 | 관점 |
|---|---|---|
| Q1 | Sport 매출 비중은 어떻게 변해왔나? 2020년 이후 달라졌나? | 시장 |
| Q2 | Sport 안에서 어떤 상품이 매출을 이끄나? | 상품(MD) |
| Q3 | Sport를 사는 고객은 누구인가? | 고객 |
| Q4 | Sport로 처음 구매한 고객은 다시 돌아오나? | 리텐션 |
| Q5 | Sport 고객은 무엇을 함께 사나? | 교차판매 |

자세한 지표 정의와 일정은 [docs/analysis_plan.md](docs/analysis_plan.md)에 있습니다.

## 3. 데이터

- 출처: [Kaggle - H&M Personalized Fashion Recommendations](https://www.kaggle.com/competitions/h-and-m-personalized-fashion-recommendations)
- 기간: 2018-09 ~ 2020-09
- 테이블: `transactions`(거래), `articles`(상품), `customers`(고객)
- 원본 데이터는 용량 때문에 GitHub에 올리지 않습니다(`data/raw/`는 .gitignore 처리).

## 4. 기술 스택

- **SQL (DuckDB)**: 집계, CTE, 윈도우 함수, 코호트 분석
- **Python**: pandas, matplotlib, scipy, statsmodels(통계 검정)
- **대시보드**: Tableau Public ([대시보드 보기](https://public.tableau.com/app/profile/myeonggeun.jeong/viz/HMSport/Dashboard))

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

![Tableau 대시보드](reports/figures/dashboard.png)

> Q1. 2020년 1~8월, 전년 같은 기간 대비 5개 카테고리 중 Sport만 유일하게 성장함(+10%, 전체 -12%)
> - Sport 매출 비중은 +0.95%p(3.80% -> 4.75%)
> - 코로나 초기(4~5월)에는 뚜렷한 효과 없음
> - 성장은 7~8월에 몰려 있음 (늘어난 금액의 77%)
> - Sport가 늘어난 금액은 전체가 줄어든 금액의 3% 수준이라 회사 전체에 주는 영향은 작음
> - 성장이 지속될지에 대한 검증 필요

> Q2. Sport 매출은 여성 제품과 일부 상품 유형에 몰려 있음
> - 여성 섹션(Ladies H&M Sport)이 Sport 매출의 94%
> - 2020년 1~8월 Sport 성장도 전부 여성 섹션에서 나옴 (여성 +11.5%, 남성 -1%, 아동 -68%)
> - 상위 7개 유형이 Sport 매출의 83%, 그중 레깅스·스포츠 브라 두 유형이 50%

![Sport 상품 유형 파레토 차트](reports/figures/02_sport_product_mix.png)

> Q3. Sport 구매자가 비구매자보다 객단가 22% 더 높음
> - Sport 구매자는 비구매자보다 주문당 상품 수가 더 많음(4.05개 vs 3.34개 +21%)
> - 상품 수가 비슷한 고객끼리 객단가를 비교하면 차이가 작거나 오히려 낮음(-7 ~ +4%, 평균 기준)
> - Divided 구매자의 객단가도 비구매자보다 24% 더 높음을 확인
> - 따라서 객단가 차이는 Sport에 더 투자해야 할 근거가 안 됨

> Q4. Sport 위주 고객(첫날 가장 많이 산 카테고리가 Sport)의 90일 재구매율이 나머지 고객 대비 -3.0%p
> - 첫날 Sport를 곁들여서 산 고객은 Sport를 안 산 고객보다 90일 재구매율 +3.0%p
> - 첫날 두 개 이상의 카테고리를 산 고객 중 Sport가 있는 고객의 90일 재구매율은 없는 고객보다 -1.7%p
> - 곁들임 고객의 재구매율이 더 높은 것은 Sport보다 카테고리 수와 관련이 있는 것으로 보임
> - 따라서 재구매율은 Sport에 더 투자해야 할 근거가 안 됨

![첫구매 주요 카테고리별 재구매율](reports/figures/04_first_category_retention.png)

> Q5. Sport 주문의 65%가 다른 카테고리와 함께 구매함
> - Divided는 68%로 더 높고 Menswear와 Baby/Children 카테고리도 50% 이상임
> - 함께 구매하는 것은 Sport만의 특징이라고 할 수 없음
> - 따라서 함께 구매하는 것이 Sport에 더 투자해야 할 근거가 안 됨

![카테고리별 함께 구매 비율, Sport는 5개 중 두 번째](reports/figures/05_mixed_share.png)

## 8. 인사이트와 제안

1. Sport의 객단가 차이, 재구매율, 다른 카테고리와 함께 구매 모두 더 투자해야 할 근거가 안 됨

2. Sport 매출의 7~8월 성장이 이어지는지 확인 필요 (전년 같은 달 대비 매출과 매출 비중으로 비교, Q1)

3. 투자 전면 확대 대신 Sport의 여성 섹션 제품부터 확대가 가능한지 작은 테스트로 확인 (Sport 매출의 94%이고 2020년 성장도 전부 여성 섹션에서 나옴, Q2)
   - 일부 매장이나 고객을 무작위로 나눠 적용한 그룹과 아닌 그룹을 비교
   - 판단 지표: 매출, 객단가, 재구매율

## 9. 한계와 다음 단계

**한계**
- 가격(`price`)은 원화나 달러가 아니라 정규화된 값이라 절대 금액은 알 수 없고, 비중과 추이 비교만 가능
- 첫 달(2018-09)과 마지막 달(2020-09)은 일부 기간만 들어 있음
- 같은 고객 + 같은 날 = 주문 1건으로 같은 날 매장과 온라인에 따로 산 것도 하나로 묶임
- 관찰 데이터라서 상품 수(Q3), 카테고리 수(Q4)를 각각 하나씩만 맞췄고 나이 등 다른 조건은 맞추지 않음. 인과관계는 알 수 없음
  - 그래서 결론을 "효과 없음"이 아니라 "근거 부족"으로 씀
- H&M이 대회용으로 공개한 일부 데이터라서 H&M 전체 매출을 대표한다고 볼 수 없음

**다음 단계**
- 데이터가 2020-09에서 끝나서, 성장이 이어지는지는 이후 데이터로 확인 (8장 2번)
- 인과관계는 무작위로 나눈 작은 테스트로 확인 (8장 3번)

