# Dataset

## Source
**Brazilian E-Commerce Public Dataset by Olist** on Kaggle:
https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

The raw CSV files are **not included** in this repository. Download them from the link above (check the licence on the Kaggle page before reusing the data).

## About the data
Real (anonymised) orders from the Olist marketplace in Brazil, placed between [earliest month, year] and [latest month, year]. Currency is Brazilian real (BRL).

## Files used and the tables they load into
| CSV file | Table | Rows (approx.) |
|---|---|---|
| olist_customers_dataset.csv | customers | [~99,441] |
| olist_sellers_dataset.csv | sellers | [~3,095] |
| product_category_name_translation.csv | product_category_translation | [~71] |
| olist_products_dataset.csv | products | [~32,951] |
| olist_orders_dataset.csv | orders | [~99,441] |
| olist_order_items_dataset.csv | order_items | [~112,650] |
| olist_order_payments_dataset.csv | order_payments | [~103,886] |
| olist_order_reviews_dataset.csv | order_reviews | [~99,224] |

**Not used:** `olist_geolocation_dataset.csv`. It is the largest file (about 1 million rows) with many duplicate rows per zip code prefix. City and state columns in the customers and sellers tables are enough for the geographic questions in this project.

## How to load
1. Create a database in PostgreSQL (for example `olist_ecommerce`).
2. Run Part A of `scripts/01_setup_and_cleaning.sql` to create the tables.
3. Import each CSV in pgAdmin 4 (right-click the table > Import/Export Data), in this order: customers, sellers, product_category_translation, products, orders, order_items, order_payments, order_reviews.
4. Import settings: Format = csv, Header = ON, Encoding = UTF8, Delimiter = `,`, Quote = `"`, Escape = `"`.
5. Run Part C of `scripts/01_setup_and_cleaning.sql` (foreign keys and cleaning).
6. Check the row counts against the table above.

## Table relationships
- `orders.customer_id` links to `customers.customer_id`
- `order_items`, `order_payments` and `order_reviews` link to `orders` through `order_id`
- `order_items.product_id` links to `products`, and `order_items.seller_id` links to `sellers`
- `products.product_category_name` matches `product_category_translation` (kept as a join, not a foreign key, because some categories have no translation)

The ER diagram is in the `images` folder.

## Things worth knowing about this data
- `customer_id` is generated for every order. A real person is identified by `customer_unique_id`, so customer counts use that column.
- `review_id` repeats across orders, so the primary key of `order_reviews` is `(review_id, order_id)`.
- 610 products have no category, and 13 products belong to 2 categories missing from the translation file. See the cleaning notes in `scripts/01_setup_and_cleaning.sql`.
- Not every order was delivered. Revenue figures use delivered orders only.
- The column names `product_name_lenght` and `product_description_lenght` are misspelled in the source and kept as is.
