-- ============================================================
-- Q4. 첫 구매를 Sport로 한 고객은 다시 돌아오나?
-- ============================================================
-- 이 프로젝트에서 가장 어렵고, 면접에서 가장 좋은 이야깃거리가 되는 쿼리예요.
--
-- 목표 결과 (예시):
--   first_category | customers | repurchase_30d | repurchase_60d | repurchase_90d
--   Sport          | ...       | 0.21           | 0.30           | 0.37
--   Ladieswear     | ...       | ...            | ...            | ...
--
-- 단계 힌트:
--   1) first_purchase CTE: 고객별 첫 구매일
--        MIN(t_dat) AS first_date  (customer_id별)
--   2) first_category CTE: 첫 구매일에 가장 많이 산 카테고리
--        첫 구매일 거래만 남기고 → 카테고리별 개수 →
--        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY 개수 DESC) = 1
--   3) next_purchase CTE: 첫 구매일 "이후" 가장 빠른 구매일
--        t_dat > first_date 인 것 중 MIN(t_dat)
--   4) 재구매 여부: next_date - first_date <= 30 이면 1
--   5) first_category별로 AVG() → 재구매율
--
-- ⚠ 공정한 비교를 위해:
--   데이터는 2020-09-22에 끝나요. 2020-08에 처음 산 고객은 90일을 지켜볼 수 없죠.
--   → first_date <= DATE '2020-06-24' 인 고객만 남기세요 (끝 날짜 - 90일).
-- ============================================================

WITH first_purchase AS(
    SELECT customer_id, 
            MIN(t_dat) AS first_date
    FROM transactions
    GROUP BY customer_id
),
first_category_rank AS(
    SELECT fp.customer_id, 
        a.index_group_name, 
        COUNT(*) AS num, 
        ROW_NUMBER() OVER (PARTITION BY fp.customer_id ORDER BY COUNT(*) DESC, SUM(t.price) DESC, a.index_group_name) AS rn         
                                                            -- 동점처리기준(개수 -> 매출 -> 알파벳순) : Sport에 불리할 수 있지만 결론에 영향이 없음
    FROM transactions as t 
    JOIN first_purchase as fp ON t.customer_id = fp.customer_id AND t.t_dat = fp.first_date
    JOIN articles as a ON a.article_id = t.article_id
    GROUP BY fp.customer_id, a.index_group_name
),
next_purchase AS (
    SELECT t.customer_id,
            MIN(t_dat) AS next_date
    FROM transactions AS t
    JOIN first_purchase AS fp ON t.customer_id = fp.customer_id
    WHERE fp.first_date < t_dat     -- 같은 날 구매는 재구매가 아님
    GROUP BY t.customer_id
),
customer_journey AS (
    SELECT fp.customer_id, fcr.index_group_name, fp.first_date, np.next_date
    FROM first_purchase as fp
    JOIN first_category_rank as fcr ON fp.customer_id = fcr.customer_id
    LEFT JOIN next_purchase as np ON np.customer_id = fp.customer_id
    WHERE rn = 1
)
SELECT index_group_name AS first_category,
        COUNT(*) AS customers,
        AVG(CASE WHEN next_date - first_date <= 30 THEN 1 ELSE 0 END) AS repurchase_30d,        -- NULL도 재구매에서 0으로 처리
        AVG(CASE WHEN next_date - first_date <= 60 THEN 1 ELSE 0 END) AS repurchase_60d,
        AVG(CASE WHEN next_date - first_date <= 90 THEN 1 ELSE 0 END) AS repurchase_90d
FROM customer_journey
WHERE first_date <= DATE '2020-06-24'                -- 이 날짜 이후 구매 고객은 90일을 다 지켜볼 수 없음 / 버리는 데이터 존재가 한계
GROUP BY first_category
ORDER BY customers