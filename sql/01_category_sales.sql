-- ============================================================
-- Q1. 카테고리별 월 매출과 매출 비중  [완성된 예제]
-- ============================================================
-- 배우는 것:
--   * JOIN          : 거래(transactions)에 상품 정보(articles)를 붙이기
--   * CTE (WITH)    : 복잡한 쿼리를 단계별로 나누기
--   * 윈도우 함수     : SUM() OVER (PARTITION BY ...) 로 "그 달 전체 매출" 구하기
--
-- 실행: python src/run_sql.py sql/01_category_sales.sql
-- ============================================================

WITH monthly AS (
    -- 1단계: 월 x 카테고리별 매출과 판매 수량
    SELECT
        date_trunc('month', t.t_dat)  AS month,
        a.index_group_name            AS category,
        SUM(t.price)                  AS revenue,
        COUNT(*)                      AS items_sold
    FROM transactions AS t
    JOIN articles AS a USING (article_id)
    WHERE t.t_dat >= DATE '2018-10-01'   -- 첫 달(9월)은 일부 기간만 있어서 제외
      AND t.t_dat <  DATE '2020-09-01'   -- 마지막 달(9월)도 일부 기간만 있어서 제외
    GROUP BY 1, 2
)
-- 2단계: 같은 달 안에서 각 카테고리가 차지하는 비중
SELECT
    month,
    category,
    ROUND(revenue, 2)                                              AS revenue,
    items_sold,
    ROUND(revenue / SUM(revenue) OVER (PARTITION BY month), 4)     AS revenue_share
FROM monthly
ORDER BY month, category;

-- 생각해 볼 것:
--   1) Sport의 revenue_share는 2019년과 2020년 사이에 어떻게 달라졌나?
--   2) 2020년 3~5월(코로나 초기)에 Sport와 다른 카테고리는 어떻게 움직였나?
--   3) 도전: LAG() 윈도우 함수로 "전년 같은 달 대비 성장률(YoY)" 컬럼을 추가해 보기
--      힌트: LAG(revenue, 12) OVER (PARTITION BY category ORDER BY month)
