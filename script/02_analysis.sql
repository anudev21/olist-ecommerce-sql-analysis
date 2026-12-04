-- =====================================================================
-- Olist E-commerce SQL Analysis
-- File 02: Analysis queries
-- Prerequisite: 01_setup_and_cleaning.sql has been run and data is loaded.
-- Revenue definition: SUM(price) from order_items for delivered orders
-- (freight is not revenue). Currency: BRL.
-- =====================================================================


-- =====================================================================
-- Phase 0: Data understanding
-- =====================================================================

-- Q0.1 Date range
select min(order_purchase_timestamp) as earliest_purchase_date,
       max(order_purchase_timestamp) as latest_purchase_date,
       extract(year  from age(max(order_purchase_timestamp), min(order_purchase_timestamp))) * 12
     + extract(month from age(max(order_purchase_timestamp), min(order_purchase_timestamp))) as months_covered
from orders;

-- Q0.2 Order status mix
select order_status,
       count(*) as order_count,
       round(count(*) * 100 / sum(count(*)) over(), 2) as percentage_of_total
from orders
group by order_status
order by percentage_of_total desc;

-- Q0.3 Missing values
select order_status,
       count(*) - count(order_approved_at) as order_approved_at_nulls,
       count(*) - count(order_delivered_carrier_date) as order_delivered_carrier_date_nulls,
       count(*) - count(order_delivered_customer_date) as order_delivered_customer_date_nulls
from orders
group by order_status;

-- Q0.4 Customer identity
select count(distinct(customer_id)) as distinct_customer_id_count,
       count(distinct(customer_unique_id)) as distinct_customer_unique_id_count,
       count(distinct(customer_id)) - count(distinct(customer_unique_id)) as difference_in_count
from customers;

-- Q0.5 Untranslated categories
-- Note: the two queries on translation gaps return results only BEFORE the
-- fix in 01_setup_and_cleaning.sql is applied (13 products, 2 categories).
-- After the fix they return 0 rows.

-- products with no category at all
select count(*)
from products
where product_category_name is null;

-- products whose category has no translation: how many are affected
select count(*)
from products p
left join product_category_translation t
       on p.product_category_name = t.product_category_name
where t.product_category_name is null
  and p.product_category_name is not null;

-- products whose category has no translation: which categories are missing
select distinct p.product_category_name
from products p
left join product_category_translation t
       on p.product_category_name = t.product_category_name
where t.product_category_name is null
  and p.product_category_name is not null;

-- are the products with no category also missing other attributes?
select count(*)
from products
where product_category_name is null
  and product_photos_qty is null;

-- fallback label for products with no category
select coalesce(t.product_category_name_english, 'unknown') as category,
       count(*) as product_count
from products p
left join product_category_translation t
       on p.product_category_name = t.product_category_name
group by category
order by product_count desc;


-- =====================================================================
-- Phase 1: Easy level
-- =====================================================================

-- Q1 Headline numbers
select count(distinct o.order_id) as total_orders,
       count(distinct case when o.order_status = 'delivered' then o.order_id end) as delivered_orders,
       round(sum(case when o.order_status = 'delivered' then i.price else 0 end) / 1000000, 2) as total_revenue_m
from orders o
left join order_items i
       on o.order_id = i.order_id;

-- Q2 Orders over time
select extract(year from order_purchase_timestamp) as year,
       extract(month from order_purchase_timestamp) as month,
       count(distinct order_id) as order_count
from orders
group by year, month
order by year, month;

-- Q3 Where customers live
select customer_state,
       count(distinct customer_unique_id) as number_of_customers,
       round(count(distinct customer_unique_id) * 100 / sum(count(distinct customer_unique_id)) over(), 2) as share_of_total
from customers
group by customer_state
order by share_of_total desc
limit 10;

-- Q4 Top cities
select customer_city,
       customer_state,
       count(distinct customer_unique_id) as unique_customer
from customers
group by customer_city, customer_state
order by unique_customer desc
limit 5;

-- Q5 How do customers pay
select payment_type,
       count(*) as number_of_payments,
       sum(payment_value) as total_payment_value,
       round(avg(payment_installments), 2) as avg_installments
from order_payments
group by payment_type
order by number_of_payments desc;

-- Q6 Review scores
select review_score,
       count(*) as review_count,
       round(100 * count(*) / sum(count(*)) over (), 2) as percentage,
       (select round(avg(review_score), 2) from order_reviews) as avg_score
from order_reviews
group by review_score
order by review_score;

-- Q7 Priciest items
select o.product_id,
       coalesce(t.product_category_name_english, 'unknown') as category,
       o.price,
       s.seller_state
from order_items o
left join products p on o.product_id = p.product_id
left join product_category_translation t on p.product_category_name = t.product_category_name
left join sellers s on o.seller_id = s.seller_id
order by o.price desc
limit 10;

-- Q8 Seller footprint
select seller_state as state,
       count(distinct seller_id) as seller_count,
       round(count(distinct seller_id) * 100 / sum(count(distinct seller_id)) over(), 2) as share_of_sellers
from sellers
group by state
order by seller_count desc
limit 5;
