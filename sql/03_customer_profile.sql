-- ============================================================
-- Q3. Sport를 사는 고객은 누구인가?
-- ============================================================
-- 비교: Sport 구매 경험이 있는 고객 vs 없는 고객
--
-- 목표 결과 (예시):
--   is_sport_buyer | customers | avg_age | club_active_ratio | avg_orders | avg_order_value
--   true           | ...       | ...     | ...               | ...        | ...
--   false          | ...       | ...     | ...               | ...        | ...
--
-- 단계 힌트:
--   1) 고객별 집계 CTE 만들기 (customer_level)
--        - 주문 수: COUNT(DISTINCT t_dat)  ← 같은 고객 + 같은 날 = 주문 1건 (분석계획서 참고)
--        - 매출:   SUM(price)
--        - Sport 구매 여부: MAX(CASE WHEN index_group_name = 'Sport' THEN 1 ELSE 0 END)
--   2) customers 테이블과 JOIN해서 age, club_member_status 붙이기
--   3) Sport 구매 여부로 GROUP BY 해서 평균 비교
--        - 객단가 = 매출 / 주문 수
--        - 클럽 회원 비율: AVG(CASE WHEN club_member_status = 'ACTIVE' THEN 1 ELSE 0 END)
--
-- 도전:
--   * 연령대(10대, 20대...)별 Sport 구매 고객 비율 구하기
--     힌트: FLOOR(age / 10) * 10 AS age_group
--   * 객단가 차이가 통계적으로 의미 있는지는 Python에서 t-test로 확인 (노트북에서)
-- ============================================================
WITH customer_level AS (
    SELECT t.customer_id,
            COUNT(DISTINCT t_dat) AS n_orders,
            SUM(t.price) AS revenue,
            MAX(CASE WHEN index_group_name='Sport' THEN 1 ELSE 0 END) AS is_sport_buyer
    FROM articles as a JOIN transactions as t ON a.article_id = t.article_id
    GROUP BY t.customer_id
    )
SELECT is_sport_buyer,
    COUNT(*) AS customers,
    AVG(c.age) AS avg_age,
    AVG(CASE WHEN club_member_status = 'ACTIVE' THEN 1 ELSE 0 END) AS club_active_ratio,
    AVG(n_orders) AS avg_orders,
    AVG(revenue / n_orders) AS avg_order_value
FROM customers as c JOIN customer_level as lvl ON c.customer_id = lvl.customer_id
GROUP BY is_sport_buyer
