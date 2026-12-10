-- ============================================================
-- Q5. Sport를 산 주문에는 무엇이 함께 담겼나?
-- ============================================================
-- 주문 정의: 같은 customer_id + 같은 t_dat
--
-- 목표 결과 (예시):
--   other_category | orders_with_sport | share
--   Ladieswear     | ...               | 0.42
--   Divided        | ...               | 0.18
--   (none)         | ...               | 0.30   ← Sport만 산 주문
--
-- 단계 힌트:
--   1) sport_orders CTE: Sport 상품이 하나라도 들어간 주문 (customer_id, t_dat) 목록
--   2) 그 주문들의 모든 거래를 다시 가져와서 Sport가 아닌 카테고리만 보기
--   3) 주문 단위로 DISTINCT 한 뒤 카테고리별 주문 수 세기
--   4) Sport만 산 주문 수도 따로 구해서 UNION ALL 로 붙이기 (도전)
--
-- 도전:
--   * 카테고리 대신 product_type_name으로 바꾸면
--     "레깅스를 산 사람은 스포츠 브라도 같이 산다" 같은 구체적 인사이트가 나와요.
-- ============================================================
WITH sport_orders AS(
    SELECT t.customer_id,
            t.t_dat
    FROM transactions AS t JOIN articles AS a ON t.article_id = a.article_id
    WHERE a.index_group_name ='Sport'
    GROUP BY t.customer_id,t.t_dat
),
other_items AS(
    SELECT t.customer_id,
            t.t_dat,
            a.index_group_name
    FROM sport_orders AS so 
    JOIN transactions AS t ON so.customer_id = t.customer_id AND so.t_dat = t.t_dat
    JOIN articles AS a ON t.article_id = a.article_id
    WHERE a.index_group_name != 'Sport'
    GROUP BY t.customer_id, t.t_dat, a.index_group_name
),
result AS(
    SELECT oi.index_group_name AS other_category,
            COUNT(*) AS orders_with_sport,
            COUNT(*) / (SELECT COUNT(*) FROM sport_orders) AS share
    FROM other_items AS oi
    GROUP BY oi.index_group_name
    UNION ALL
    SELECT '(none)',
            (SELECT COUNT(*) FROM sport_orders) - (SELECT COUNT(DISTINCT(customer_id,t_dat)) FROM other_items),
            ((SELECT COUNT(*) FROM sport_orders) - (SELECT COUNT(DISTINCT(customer_id,t_dat)) FROM other_items)) / (SELECT COUNT(*) FROM sport_orders)
)
SELECT * FROM result ORDER BY orders_with_sport DESC