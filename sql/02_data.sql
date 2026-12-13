INSERT INTO category VALUES (1,'Сорбенты'),(2,'Флокулянты'),(3,'Коагулянты');
INSERT INTO product
SELECT i, 'R-'||i, (ARRAY['Уголь','Флокулянт','Коагулянт'])[1+(i-1)%3]||' '||i,1+(i-1)%3
FROM generate_series(1,30) i;
INSERT INTO client SELECT i,'C-'||i,'Завод '||i FROM generate_series(1,500) i;
INSERT INTO manager SELECT i,'Менеджер '||i,'m'||i||'@example.org' FROM generate_series(1,10) i;
INSERT INTO orders
SELECT i,1+i%500,1+(i/37)%10,d-3,
 CASE WHEN i%10=0 THEN 'cancelled' WHEN i%10=1 THEN 'open' ELSE 'shipped' END,
 CASE WHEN i%10>1 THEN d END
FROM (SELECT i,date '2025-01-01'+((i*73+i/29)%700) d FROM generate_series(1,60000) i) s;
INSERT INTO line
SELECT id,p,1+(id%13)*0.25,50000+p*1200+id%700,42000+p*1000
FROM orders CROSS JOIN generate_series(0,1) j
CROSS JOIN LATERAL (SELECT 1+(id+id/11+j*7)%30 AS p) k;
-- Два платежа по половине суммы, один или ни одного.
INSERT INTO payment
SELECT o.id*2+j,o.id,shipped_on+j,CASE WHEN j=0 THEN round(total/2,2) ELSE total-round(total/2,2) END
FROM orders o JOIN (SELECT order_id,sum(round(tonnes*price,2)) total FROM line GROUP BY order_id) l
ON o.id=l.order_id CROSS JOIN generate_series(0,1) j
WHERE status='shipped' AND j<o.id%3;
ANALYZE orders;
ANALYZE line;
ANALYZE payment;
ANALYZE product;
