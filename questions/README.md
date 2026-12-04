# Questions

Business questions answered in this project, with the exact SQL in `scripts/02_analysis.sql`. Intermediate and Advanced questions will be added as the project progresses.

**Revenue definition used throughout:** revenue = `SUM(price)` from `order_items`, for orders with `order_status = 'delivered'`. Freight is a separate column and is not counted as revenue.

---

## Phase 0: Data Understanding

### Q0.1 Date range
- **Business question:** What period does this data cover?
- **Produce:** Earliest purchase date, latest purchase date, and the number of months between them.
- **Hint:** `orders` table, `MIN`, `MAX`, and a date-difference function.

### Q0.2 Order status mix
- **Business question:** What share of orders ends in each status?
- **Produce:** `order_status`, order count, percentage of total (rounded to 2 decimals), highest first.
- **Hint:** `GROUP BY`, and a percentage using `SUM(COUNT(*)) OVER ()` or a subquery for the total.

### Q0.3 Missing values
- **Business question:** Which timestamp columns in `orders` have gaps?
- **Produce:** Count of NULLs in `order_approved_at`, `order_delivered_carrier_date` and `order_delivered_customer_date`.
- **Hint:** `COUNT(*) - COUNT(column)`, or `SUM(CASE WHEN ... IS NULL THEN 1 ELSE 0 END)`. Bonus: which order statuses do the NULL delivery dates belong to?

### Q0.4 Customer identity
- **Business question:** Is one row in `customers` one person?
- **Produce:** Number of distinct `customer_id` versus distinct `customer_unique_id`, and the difference.
- **Hint:** `COUNT(DISTINCT ...)`. Write one line on what the difference tells you.

### Q0.5 Untranslated categories
- **Business question:** Are there products we cannot show an English category name for?
- **Produce:** Count of products with a NULL category, and count of products whose category is missing from the translation table.
- **Hint:** `LEFT JOIN` from `products` to `product_category_translation`, then check for NULLs on the right side.

---

## Phase 1: Easy Level

### Q1 Headline numbers
- **Business question:** How big is the business?
- **Produce:** Total orders, delivered orders, and total revenue from delivered orders.
- **Hint:** `orders` joined to `order_items`, `COUNT(DISTINCT order_id)`, `SUM`, and a `WHERE` on status.

### Q2 Orders over time
- **Business question:** How many orders were placed each month?
- **Produce:** Year, month, order count, ordered chronologically.
- **Hint:** `EXTRACT(YEAR FROM ...)` and `EXTRACT(MONTH FROM ...)`, or `DATE_TRUNC('month', ...)`.

### Q3 Where customers live
- **Business question:** Which 10 states have the most customers?
- **Produce:** State, number of unique customers, share of total.
- **Hint:** `customers` table, count by `customer_unique_id`, not `customer_id`.

### Q4 Top cities
- **Business question:** Which 5 cities have the most customers?
- **Produce:** City, state, unique customers.
- **Hint:** `GROUP BY` two columns, `LIMIT`.

### Q5 Payment methods
- **Business question:** How do customers pay?
- **Produce:** `payment_type`, number of payments, total payment value, average instalments.
- **Hint:** `order_payments`, `GROUP BY`, `AVG`.

### Q6 Review scores
- **Business question:** How satisfied are customers?
- **Produce:** The overall average score, then the count and percentage of reviews for each score from 1 to 5.
- **Hint:** Two small queries are fine, or one with `GROUP BY review_score`.

### Q7 Priciest items
- **Business question:** What are the 10 highest-priced items sold?
- **Produce:** `product_id`, English category name, price, seller state.
- **Hint:** Join `order_items`, `products`, translation and `sellers`. Use `LEFT JOIN` for the translation table.

### Q8 Seller footprint
- **Business question:** Which 5 states have the most sellers?
- **Produce:** State, number of sellers, share of all sellers.
- **Hint:** `sellers` table, `GROUP BY`, and the same percentage trick as Q0.2.
