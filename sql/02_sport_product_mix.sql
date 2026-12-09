-- ============================================================
-- Q2. Sport 카테고리 안에서 어떤 상품 유형이 매출을 이끄나?
-- ============================================================
-- 목표 결과 (예시):
--   product_type_name | revenue | items_sold | revenue_share | cumulative_share
--   Trousers          | ...     | ...        | 0.25          | 0.25
--   Bra               | ...     | ...        | 0.18          | 0.43
--   ...
--
-- 단계 힌트:
--   1) transactions와 articles를 JOIN하고 index_group_name = 'Sport'만 남기기
--   2) product_type_name별로 SUM(price), COUNT(*) 구하기
--   3) 전체 대비 비중:  revenue / SUM(revenue) OVER ()
--   4) 누적 비중(파레토): SUM(revenue) OVER (ORDER BY revenue DESC) / SUM(revenue) OVER ()
--   5) 매출 큰 순서로 정렬
--
-- 도전:
--   * 상품 유형 대신 article_id(개별 상품) 단위로 바꾸면,
--     상위 몇 %의 상품이 매출 80%를 만드는지 계산할 수 있어요.
--     (힌트: ROW_NUMBER() OVER (ORDER BY revenue DESC) / COUNT(*) OVER ())
--
-- 막히면 VS Code의 Claude에게 "내 쿼리 리뷰해줘"라고 물어보세요.
-- ============================================================
WITH by_type AS (
    SELECT a.product_type_name,
        COUNT(*) AS items_sold,
        SUM(t.price) AS revenue
    FROM articles as a
    JOIN transactions as t ON a.article_id = t.article_id
    WHERE a.index_group_name = 'Sport'
    GROUP BY a.product_type_name
)
SELECT
    product_type_name,
    items_sold,
    revenue,
    ROUND(revenue, 2) AS revenue_rounded,
    ROUND(revenue / SUM(revenue) OVER (), 4) AS revenue_share,
    ROUND(SUM(revenue) OVER (ORDER BY revenue DESC) / SUM(revenue) OVER (), 4) AS cumulative_share
FROM by_type
ORDER BY revenue DESC;