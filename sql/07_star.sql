CREATE SCHEMA mart;
CREATE TABLE mart.dim_client AS SELECT id,code,name FROM client;
ALTER TABLE mart.dim_client ADD PRIMARY KEY(id);
CREATE TABLE mart.dim_manager AS SELECT id,name FROM manager;
ALTER TABLE mart.dim_manager ADD PRIMARY KEY(id);
CREATE TABLE mart.dim_product AS
 SELECT p.id,p.sku,p.name,c.name AS category
 FROM product p JOIN category c ON p.category_id=c.id;
ALTER TABLE mart.dim_product ADD PRIMARY KEY(id);
CREATE TABLE mart.dim_date AS
 SELECT d AS day,extract(year FROM d)::int AS yr,extract(quarter FROM d)::int AS qtr,
        extract(month FROM d)::int AS mon
 FROM (SELECT date '2025-01-01'+i d FROM generate_series(0,729) i) days;
ALTER TABLE mart.dim_date ADD PRIMARY KEY(day);
CREATE TABLE mart.fact_sale (
 order_id integer,
 product_id integer REFERENCES mart.dim_product,
 day date NOT NULL REFERENCES mart.dim_date,
 client_id integer NOT NULL REFERENCES mart.dim_client,
 manager_id integer NOT NULL REFERENCES mart.dim_manager,
 tonnes numeric NOT NULL, revenue numeric NOT NULL, cost numeric NOT NULL,
 PRIMARY KEY(order_id,product_id)
);
INSERT INTO mart.fact_sale
SELECT o.id,l.product_id,o.shipped_on,o.client_id,o.manager_id,l.tonnes,
 round(l.tonnes*l.price,2),round(l.tonnes*l.unit_cost,2)
FROM orders o JOIN line l ON o.id=l.order_id WHERE o.status='shipped';
SELECT d.yr,d.qtr,p.category,sum(f.tonnes) tonnes,sum(f.revenue) revenue,
 sum(f.revenue-f.cost) margin
FROM mart.fact_sale f JOIN mart.dim_date d ON f.day=d.day
JOIN mart.dim_product p ON f.product_id=p.id
WHERE d.yr=2026 AND d.qtr=3 GROUP BY 1,2,3 ORDER BY 3;
