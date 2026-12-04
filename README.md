# olist-ecommerce-sql-analysis
SQL analysis of 100k+ Brazilian e-commerce orders (Olist) using PostgreSQL: data cleaning, joins, CTEs and window functions to answer revenue, customer, seller and delivery questions.

> **Status: practice project, in progress.** Phase 0 (data understanding) and the Easy level are complete. Intermediate and Advanced levels are being added.

## Overview
A SQL project built on the Olist Brazilian e-commerce dataset: about 100k orders placed between [earliest month, year] and [latest month, year] across 8 related tables. The aim is to practise SQL on a realistic business dataset by asking the questions a marketplace analyst would: how big is the business, who are the customers, how do they pay, and how satisfied are they.

**Tools:** PostgreSQL, pgAdmin 4
**SQL skills used so far:** table design (primary and foreign keys), joins, aggregation, CASE WHEN, COALESCE, window functions, NULL handling, data cleaning

## Dataset
[Olist Brazilian E-Commerce Public Dataset on Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). Tables used: customers, orders, order_items, order_payments, order_reviews, products, sellers, product_category_translation. The raw CSV files are not included in this repo.

## Key findings so far
| Area | Finding |
|---|---|
| Orders | 99,441 orders, of which 96,478 (97.02%) were delivered |
| Revenue | 13.22M BRL from delivered orders, about 137 BRL per order |
| Customers | 96,096 unique customers placed 99,441 orders; 3,345 orders (3.4%) came from returning customers |
| Customer geography | SP has the most customers (41.92% of all customers); top city is sao paulo |
| Payments | Credit_card is the most used method (74% of payments); credit card payments average 3.15 instalments |
| Satisfaction | Average review score is 4.09 out of 5 |
| Sellers | SP has the most sellers (59.74% of all sellers) |

## Data quality notes
- 610  products have no category and are labelled `unknown` in category analysis (COALESCE), not removed, because they still have sales.
- 13 products belonged to 2 categories missing from the translation table (`pc_gamer`, `portateis_cozinha_e_preparadores_de_alimentos`). Fixed by adding the two missing rows.
- [x] orders have no customer delivery date; these belong to non-delivered statuses [and a few delivered orders], so delivery metrics exclude them.
- `customer_id` is generated per order, so customers are counted with `customer_unique_id`.

## Repository structure
```
olist-ecommerce-sql-analysis/
├── README.md
├── dataset/
│   └── README.md
├── image/
│    ├── ER_diagram.png
│    └── schema.png     
├── questions/
│   ├── phase0_and_easy.pdf
│   └── intermediate.pdf
└── scripts/
    ├── 01_setup_and_cleaning.sql
    └── 02_analysis.sql

```

## Progress
- [x] Phase 0: data understanding (5 questions)
- [x] Easy level (8 questions)
- [ ] Intermediate level (9 questions)
- [ ] Advanced level