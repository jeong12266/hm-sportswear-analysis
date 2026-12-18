-- Q5 비교 : 카테고리별로 다른 카테고리와 함께 산 주문 비율
WITH order_cats AS (
    SELECT t.customer_id,
            t.t_dat,
            a.index_group_name
    FROM transactions AS t
    JOIN articles as a ON t.article_id = a.article_id
    GROUP BY t.customer_id, t.t_dat, a.index_group_name
),
order_size AS (
    SELECT customer_id, 
            t_dat, 
            count(*) AS n_cats
    FROM order_cats
    GROUP BY customer_id, t_dat
)
SELECT oc.index_group_name,
        COUNT(*) AS orders,
        AVG(CASE WHEN os.n_cats >=2 THEN 1 ELSE 0 END ) AS mixed_share
FROM order_cats AS oc
JOIN order_size AS os ON oc.customer_id = os.customer_id AND oc.t_dat = os.t_dat
GROUP BY oc.index_group_name
ORDER BY mixed_share DESC 
