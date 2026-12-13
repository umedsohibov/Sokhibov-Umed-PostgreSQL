CREATE SCHEMA reagent;
SET search_path = reagent, pg_catalog;

CREATE TABLE client (
 id integer PRIMARY KEY,
 code text NOT NULL UNIQUE,
 name text NOT NULL CHECK (btrim(name) <> '')
);
CREATE TABLE manager (
 id integer PRIMARY KEY,
 name text NOT NULL,
 email text NOT NULL UNIQUE
);
CREATE TABLE category (
 id integer PRIMARY KEY,
 name text NOT NULL UNIQUE
);
CREATE TABLE product (
 id integer PRIMARY KEY,
 sku text NOT NULL UNIQUE,
 name text NOT NULL,
 category_id integer NOT NULL REFERENCES category
);
CREATE TABLE orders (
 id integer PRIMARY KEY,
 client_id integer NOT NULL REFERENCES client,
 manager_id integer NOT NULL REFERENCES manager,
 ordered_on date NOT NULL,
 status text NOT NULL CHECK (status IN ('open','shipped','cancelled')),
 shipped_on date,
 CHECK ((status = 'shipped') = (shipped_on IS NOT NULL)),
 CHECK (shipped_on >= ordered_on)
);
CREATE TABLE line (
 order_id integer REFERENCES orders,
 product_id integer REFERENCES product,
 tonnes numeric(10,3) NOT NULL CHECK (tonnes > 0 AND tonnes <> 'NaN'),
 price numeric(12,2) NOT NULL CHECK (price > 0 AND price <> 'NaN'),
 unit_cost numeric(12,2) NOT NULL CHECK (unit_cost >= 0 AND unit_cost <> 'NaN'),
 PRIMARY KEY (order_id,product_id)
);
CREATE TABLE payment (
 id integer PRIMARY KEY,
 order_id integer NOT NULL REFERENCES orders,
 paid_on date NOT NULL,
 amount numeric(16,2) NOT NULL CHECK (amount > 0 AND amount <> 'NaN')
);
CREATE INDEX payment_order_idx ON payment(order_id);
