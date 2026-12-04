-- =====================================================================
-- Olist E-commerce SQL Analysis
-- File 01: Setup and cleaning
-- Database: PostgreSQL (run in the pgAdmin 4 Query Tool)
--
-- Run in this order, on an empty database:
--   PART A  create the tables
--   PART B  import the CSV files (done in pgAdmin, instructions below)
--   PART C  add foreign keys and apply the cleaning fix
-- =====================================================================


-- =====================================================================
-- PART A: Create tables
-- =====================================================================

create table customers(
customer_id VARCHAR(50) PRIMARY KEY,
customer_unique_id VARCHAR(50),
customer_zip_code_prefix INT,
customer_city VARCHAR(100),
customer_state CHAR(2)
);

create table sellers(
seller_id VARCHAR(50) PRIMARY KEY,
seller_zip_code_prefix INT,
seller_city VARCHAR(100),
seller_state CHAR(2)
);

create table product_category_translation(
product_category_name VARCHAR(100) PRIMARY KEY,
product_category_name_english VARCHAR(100)
);

-- Note: "lenght" is spelled this way in the source CSV, so it is kept as is
create table products(
product_id VARCHAR(50) PRIMARY KEY,
product_category_name VARCHAR(100),
product_name_lenght INT,
product_description_lenght INT,
product_photos_qty INT,
product_weight_g INT,
product_length_cm INT,
product_height_cm INT,
product_width_cm INT
);

create table orders(
order_id VARCHAR(50) PRIMARY KEY,
customer_id VARCHAR(50),
order_status VARCHAR(20),
order_purchase_timestamp TIMESTAMP,
order_approved_at TIMESTAMP,
order_delivered_carrier_date TIMESTAMP,
order_delivered_customer_date TIMESTAMP,
order_estimated_delivery_date TIMESTAMP
);

create table order_items(
order_id VARCHAR(50),
order_item_id INT,
product_id VARCHAR(50),
seller_id VARCHAR(50),
shipping_limit_date TIMESTAMP,
price NUMERIC(10,2),
freight_value NUMERIC(10,2),
PRIMARY KEY (order_id, order_item_id)
);

create table order_payments(
order_id VARCHAR(50),
payment_sequential INT,
payment_type VARCHAR(50),
payment_installments INT,
payment_value NUMERIC(10,2),
PRIMARY KEY (order_id, payment_sequential)
);

-- review_id repeats across orders, so the key is (review_id, order_id)
create table order_reviews(
review_id VARCHAR(50),
order_id VARCHAR(50),
review_score INT,
review_comment_title TEXT,
review_comment_message TEXT,
review_creation_date TIMESTAMP,
review_answer_timestamp TIMESTAMP,
PRIMARY KEY (review_id, order_id)
);


-- =====================================================================
-- PART B: Import the CSV files (pgAdmin 4)
-- Right-click each table > Import/Export Data > Import
-- Load order (parent tables first):
--   1. customers
--   2. sellers
--   3. product_category_translation
--   4. products
--   5. orders
--   6. order_items
--   7. order_payments
--   8. order_reviews
-- Settings: Format = csv, Header = ON, Encoding = UTF8, Delimiter = ","
--           Options tab: Quote = ", Escape = "
-- See dataset/README.md for the file-to-table mapping.
-- =====================================================================


-- =====================================================================
-- PART C: Foreign keys and cleaning
-- Run after all CSV files are loaded
-- =====================================================================

-- Foreign keys
ALTER TABLE orders         ADD FOREIGN KEY (customer_id) REFERENCES customers(customer_id);
ALTER TABLE order_items    ADD FOREIGN KEY (order_id)    REFERENCES orders(order_id);
ALTER TABLE order_items    ADD FOREIGN KEY (product_id)  REFERENCES products(product_id);
ALTER TABLE order_items    ADD FOREIGN KEY (seller_id)   REFERENCES sellers(seller_id);
ALTER TABLE order_payments ADD FOREIGN KEY (order_id)    REFERENCES orders(order_id);
ALTER TABLE order_reviews  ADD FOREIGN KEY (order_id)    REFERENCES orders(order_id);

-- Cleaning fix: missing category translations
-- 13 products belong to 2 categories that exist in products but not in the
-- translation table (found in 02_analysis.sql, Q0.5). Add the missing rows.
-- ON CONFLICT makes this safe to run more than once.
INSERT INTO product_category_translation (product_category_name, product_category_name_english)
VALUES ('pc_gamer', 'pc_gamer'),
       ('portateis_cozinha_e_preparadores_de_alimentos', 'portable_kitchen_and_food_preparers')
ON CONFLICT (product_category_name) DO NOTHING;

-- Not fixed here: 610 products have no category at all. They are kept
-- (they still have sales) and labelled 'unknown' with COALESCE in the
-- analysis queries.
