CREATE VIEW balances AS
SELECT o.id,c.name AS client,m.name AS manager,l.total,
       coalesce(p.paid,0) AS paid,l.total-coalesce(p.paid,0) AS balance,
       CASE WHEN p.paid IS NULL THEN 'Нет оплаты'
            WHEN p.paid<l.total THEN 'Частично'
            WHEN p.paid=l.total THEN 'Оплачено' ELSE 'Переплата' END AS state
FROM orders o
INNER JOIN client c ON c.id=o.client_id
INNER JOIN manager m ON m.id=o.manager_id
INNER JOIN (SELECT order_id,sum(round(tonnes*price,2)) total
            FROM line GROUP BY order_id) l ON l.order_id=o.id
LEFT JOIN (SELECT order_id,sum(amount) paid FROM payment GROUP BY order_id) p
 ON p.order_id=o.id
WHERE o.status='shipped';
SELECT * FROM balances ORDER BY id LIMIT 9;
