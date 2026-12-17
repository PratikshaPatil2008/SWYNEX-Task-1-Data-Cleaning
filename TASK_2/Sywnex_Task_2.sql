use swynex_superstore;

## Step 1: Inspect the dataset

## 1. View the cleaned dataset
SELECT * FROM orders_clean
LIMIT 10;

## 2. Check the table structure
DESCRIBE orders_clean;

## 3. Check total number of records
SELECT COUNT(*) AS total_records
FROM orders_clean;

## 4. Check the date range
SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    MIN(ship_date) AS first_ship_date,
    MAX(ship_date) AS last_ship_date
FROM orders_clean;

## Step 2: Calculate important numerical statistics

SELECT
    COUNT(*) AS total_records,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(AVG(sales), 2) AS average_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(profit), 2) AS average_profit,
    ROUND(AVG(discount), 2) AS average_discount,
    SUM(quantity) AS total_quantity
FROM orders_clean;
# The business generated approximately $2.29 million in sales and $286,397 in profit

## Step 3: Analyse sales and profit by category

SELECT
    category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    SUM(quantity) AS total_quantity
FROM orders_clean
GROUP BY category
ORDER BY total_sales DESC;
# Furniture has a much lower profit margin than the other two categories

## Step 4: Regional sales and profit analysis (west, east, north, south)

SELECT
    region,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    SUM(quantity) AS total_quantity
FROM orders_clean
GROUP BY region
ORDER BY total_sales DESC;
# West is the strongest performing region, while Central has a comparatively weak profit contribution

## Step 5: Customer segment analysis

SELECT
    segment,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    SUM(quantity) AS total_quantity
FROM orders_clean
GROUP BY segment
ORDER BY total_sales DESC;
# Consumer customers contribute approximately half of the overall sales

## Step 6: Sub-category performance

SELECT
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    SUM(quantity) AS total_quantity
FROM orders_clean
GROUP BY sub_category
ORDER BY total_profit DESC;
# Tables, Bookcases and Supplies are loss making sub-categories, even though they generate sales


## Step 7: Discount impact on sales and profit

SELECT
    discount,
    COUNT(*) AS total_records,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(profit), 2) AS average_profit
FROM orders_clean
GROUP BY discount
ORDER BY discount;
# Higher discount levels are associated with negative profitability
# This suggests that discounting may be an important factor affecting profits

## Step 8: Year-wise sales and profit

SELECT
    YEAR(order_date) AS order_year,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders_clean
GROUP BY YEAR(order_date)
ORDER BY order_year;
# The business showed an overall growth trend, reaching its strongest performance in 2019


## Step 9: Monthly sales and profit trends

SELECT
    MONTH(order_date) AS order_month,
    MONTHNAME(order_date) AS month_name,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders_clean
GROUP BY
    MONTH(order_date),
    MONTHNAME(order_date)
ORDER BY order_month;
# November and December are the strongest sales months, while December generates the highest profit


## Step 10: Shipping mode analysis

SELECT
    ship_mode,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(DATEDIFF(ship_date, order_date)), 2)
        AS average_shipping_days
FROM orders_clean
GROUP BY ship_mode
ORDER BY total_orders DESC;
# Standard Class dominates shipping usage and revenue, while Same Day provides the fastest delivery


## Step 11: Top 10 customers by sales

SELECT
    customer_id,
    customer_name,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders_clean
GROUP BY customer_id, customer_name
ORDER BY total_sales DESC
LIMIT 10;
# Sean Miller is the highest-sales customer among the top 10, but the business incurred a loss on his transactions


## Step 12: Top 10 products by sales

SELECT
    product_name,
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    SUM(quantity) AS total_quantity
FROM orders_clean
GROUP BY product_name, category, sub_category
ORDER BY total_sales DESC
LIMIT 10;
# High sales do not always mean high profit 
# Some products generate substantial revenue but contribute little or even negative profit

## Step 13: Find the 10 products with the biggest losses

SELECT
    product_name,
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    SUM(quantity) AS total_quantity
FROM orders_clean
GROUP BY product_name, category, sub_category
ORDER BY total_profit ASC
LIMIT 10;

## Step 14: Monthly order trends

SELECT
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders_clean
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY order_year, order_month;
# The business experiences stronger sales activity towards the end of the year, 
# particularly in September, November and December


## Step 15: Analyse profit by region and category

SELECT
    region,
    category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(
        (SUM(profit) / SUM(sales)) * 100,
        2
    ) AS profit_margin_percentage
FROM orders_clean
GROUP BY region, category
ORDER BY region, category;
# Office Supplies performs particularly well in the East and West, while Furniture struggles in the Central region

## Step 16: Check for unusually high discounts and losses

SELECT
    order_id,
    product_name,
    region,
    category,
    discount,
    sales,
    profit
FROM orders_clean
WHERE discount >= 0.50
AND profit < 0
ORDER BY profit ASC
LIMIT 15;

select *
from orders_clean;

SELECT
    source_index,
    order_id,
    ship_mode,
    customer_id,
    customer_name,
    segment,
    country_region,
    city,
    state,
    postal_code,
    region,
    product_id,
    category,
    sub_category,
    REPLACE(product_name, '"', ' inch') AS product_name,
    sales,
    quantity,
    discount,
    profit,
    order_date,
    ship_date
FROM orders_clean;