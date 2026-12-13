CREATE VIEW daily_top AS
WITH sales AS (
 SELECT l.product_id, sum(l.tonnes) AS tonnes,
        sum(round(l.tonnes*l.price,2)-round(l.tonnes*l.unit_cost,2)) AS margin
 FROM orders o JOIN line l ON l.order_id=o.id
 WHERE o.shipped_on=DATE '2026-09-15'
 GROUP BY l.product_id
)
SELECT p.sku,p.name,s.tonnes,s.margin
FROM sales s JOIN product p ON p.id=s.product_id
ORDER BY s.margin DESC,p.sku LIMIT 5;
SELECT * FROM daily_top;
