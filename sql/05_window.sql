WITH monthly AS (
 SELECT manager_id,date_trunc('month',shipped_on)::date AS month_start,
 sum(round(tonnes*price,2)-round(tonnes*unit_cost,2)) AS margin
 FROM orders o JOIN line l ON l.order_id=o.id
 WHERE shipped_on >= DATE '2026-01-01' AND shipped_on < DATE '2026-11-01'
 GROUP BY 1,2
)
SELECT manager_id,month_start,margin,
 rank() OVER (PARTITION BY month_start ORDER BY margin DESC) AS place,
 margin-lag(margin) OVER w AS change_from_prev_active_month,
 sum(margin) OVER (w ROWS UNBOUNDED PRECEDING) AS cumulative
FROM monthly
WINDOW w AS (PARTITION BY manager_id ORDER BY month_start)
ORDER BY month_start,place,manager_id;
