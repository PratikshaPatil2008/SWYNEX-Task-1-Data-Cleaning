SELECT USER(), CURRENT_USER();

CREATE DATABASE swynex_superstore;

USE swynex_superstore;

SHOW DATABASES;

CREATE TABLE orders_raw (
    source_index INT,
    order_id VARCHAR(20),
    order_date VARCHAR(20),
    ship_date VARCHAR(20),
    ship_mode VARCHAR(30),
    customer_id VARCHAR(20),
    customer_name VARCHAR(100),
    segment VARCHAR(30),
    country_region VARCHAR(50),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    region VARCHAR(30),
    product_id VARCHAR(30),
    category VARCHAR(50),
    sub_category VARCHAR(50),
    product_name TEXT,
    sales DECIMAL(12,4),
    quantity INT,
    discount DECIMAL(5,2),
    profit DECIMAL(12,4)
);

select * from orders_raw;

CREATE TABLE orders_clean LIKE orders_raw;

INSERT INTO orders_clean
select * FROM orders_raw;

SELECT
    (SELECT COUNT(*) FROM orders_raw) AS raw_rows,
    (SELECT COUNT(*) FROM orders_clean) AS clean_rows;
    

# One order_id can appear multiple times because an order can contain multiple products.
# One customer can place multiple orders.
# source_index is just an original row reference, not a business variable.
# sales, discount and profit are important numerical columns for later analysis.
   
## Step 1 - Check the table structure
DESCRIBE orders_raw;

# Step 2 - Check total records
SELECT COUNT(*) AS total_records
FROM orders_raw;

# Step 3 - View the first 10 records
SELECT * FROM orders_raw
limit 10;

# Step 4 - Check missing values
select
    COUNT(*) AS total_records,
    SUM(source_index IS NULL) as missing_source_index,
    SUM(order_id IS NULL) as missing_order_id,
    SUM(order_date IS NULL) as missing_order_date,
    SUM(ship_date IS NULL) as missing_ship_date,
    SUM(customer_id IS NULL) as missing_customer_id,
    SUM(postal_code IS NULL) as missing_postal_code,
    SUM(product_id IS NULL) as missing_product_id,
    SUM(sales IS NULL) as missing_sales,
    SUM(quantity IS NULL) as missing_quantity,
    SUM(discount IS NULL) as missing_discount,
    SUM(profit IS NULL) as missing_profit
from orders_raw;

# Step 5 - Check duplicate records
SELECT COUNT(*) AS duplicate_groups
FROM (
    SELECT *
    FROM orders_raw
    GROUP BY
        source_index, order_id, order_date, ship_date,
        ship_mode, customer_id, customer_name, segment,
        country_region, city, state, postal_code, region,
        product_id, category, sub_category, product_name,
        sales, quantity, discount, profit
    HAVING COUNT(*) > 1
) AS duplicates;

# Step 6 - Which customer segments exist?
SELECT segment, COUNT(*) AS total_records
FROM orders_raw
GROUP BY segment
ORDER BY total_records DESC;

# Step 7 - Which product categories exist?
SELECT category, COUNT(*) AS total_records
FROM orders_raw
GROUP BY category;

# Step 8 - Product subcategories
SELECT sub_category, COUNT(*) AS total_records
FROM orders_raw
GROUP BY sub_category
ORDER BY total_records DESC;

# Step 9 - Which shipping methods are used?
SELECT ship_mode, COUNT(*) AS total_orders
FROM orders_raw
GROUP BY ship_mode
ORDER BY total_orders DESC;

# Step 10 - Regional distribution
SELECT region, COUNT(*) AS total_records
FROM orders_raw
GROUP BY region
ORDER BY total_records DESC;

# Step 11 - Explore sales and profit
SELECT
    MIN(sales) AS minimum_sales,
    MAX(sales) AS maximum_sales,
    AVG(sales) AS average_sales,
    MIN(profit) AS minimum_profit,
    MAX(profit) AS maximum_profit,
    AVG(profit) AS average_profit
FROM orders_raw;

# Step 12 - Check numerical ranges
SELECT
    MIN(quantity) AS minimum_quantity,
    MAX(quantity) AS maximum_quantity,
    MIN(discount) AS minimum_discount,
    MAX(discount) AS maximum_discount
FROM orders_raw;



### Cleaning 

# step 1 - Inspect date values
SELECT order_date, ship_date
FROM orders_clean
LIMIT 15;

describe orders_clean;

# step 2 - Check the current numerical data types
SELECT sales, quantity, discount, profit
FROM orders_clean
LIMIT 15;

# we will not convert postal codes to integers because postal codes are identifiers, not quantities

SELECT
    COUNT(*) AS total_records,
    SUM(
        order_date IS NOT NULL
        AND STR_TO_DATE(TRIM(order_date), '%d-%m-%Y') IS NULL
    ) AS invalid_order_dates,
    SUM(
        ship_date IS NOT NULL
        AND STR_TO_DATE(TRIM(ship_date), '%d-%m-%Y') IS NULL
    ) AS invalid_ship_dates
FROM orders_clean;


SELECT order_id, order_date, ship_date
FROM orders_clean
WHERE STR_TO_DATE(TRIM(ship_date), '%d-%m-%Y')
    < STR_TO_DATE(TRIM(order_date), '%d-%m-%Y');
	# Order date ≤ Ship date.
	# No shipping-date violations were detected.
	# We don't need to correct any dates for this issue.


SELECT
    SUM(STR_TO_DATE(TRIM(order_date), '%d-%m-%Y') IS NULL) AS invalid_order_dates,
    SUM(STR_TO_DATE(TRIM(ship_date), '%d-%m-%Y') IS NULL) AS invalid_ship_dates
FROM orders_clean;
# No invalid order dates.
# No invalid shipping dates.
# Both columns follow the DD-MM-YYYY format and can be converted safely.

ALTER TABLE orders_clean
ADD COLUMN order_date_new DATE,
ADD COLUMN ship_date_new DATE;

SET SQL_SAFE_UPDATES = 0;

UPDATE orders_clean
SET
    order_date_new = STR_TO_DATE(TRIM(order_date), '%d-%m-%Y'),
    ship_date_new = STR_TO_DATE(TRIM(ship_date), '%d-%m-%Y')
WHERE source_index IS NOT NULL;

SELECT
    order_date,
    order_date_new,
    ship_date,
    ship_date_new
FROM orders_clean
LIMIT 10;

ALTER TABLE orders_clean
DROP COLUMN order_date,
DROP COLUMN ship_date;

ALTER TABLE orders_clean
CHANGE COLUMN order_date_new order_date DATE,
CHANGE COLUMN ship_date_new ship_date DATE;

SET SQL_SAFE_UPDATES = 1;

DESCRIBE orders_clean;


## Check suspicious numerical values

#range
SELECT
    MIN(sales) AS min_sales,
    MAX(sales) AS max_sales,
    MIN(quantity) AS min_quantity,
    MAX(quantity) AS max_quantity,
    MIN(discount) AS min_discount,
    MAX(discount) AS max_discount,
    MIN(profit) AS min_profit,
    MAX(profit) AS max_profit
FROM orders_clean;

SELECT
    SUM(sales < 0) AS negative_sales,
    SUM(quantity <= 0) AS invalid_quantity,
    SUM(discount < 0 OR discount > 1) AS invalid_discount,
    SUM(profit IS NULL) AS missing_profit
FROM orders_clean;

SELECT order_id, product_name, sales, discount, profit
FROM orders_clean
WHERE profit < 0
ORDER BY profit ASC
LIMIT 10;

SELECT
    SUM(sales < 0) AS negative_sales,
    SUM(quantity <= 0) AS invalid_quantity,
    SUM(discount < 0 OR discount > 1) AS invalid_discount,
    SUM(sales IS NULL) AS missing_sales,
    SUM(quantity IS NULL) AS missing_quantity,
    SUM(discount IS NULL) AS missing_discount,
    SUM(profit IS NULL) AS missing_profit
FROM orders_clean;


### Missing-value investigation

SELECT
    source_index,
    order_id,
    customer_name,
    city,
    state,
    postal_code
FROM orders_clean
WHERE postal_code IS NULL;


# Check whether missing postal codes belong to the same location
SELECT
    city,
    state,
    country_region,
    COUNT(*) AS missing_records
FROM orders_clean
WHERE postal_code IS NULL
GROUP BY city, state, country_region;

SELECT COUNT(*) AS duplicate_groups
FROM (
    SELECT
        source_index, order_id, order_date, ship_date,
        ship_mode, customer_id, customer_name, segment,
        country_region, city, state, postal_code, region,
        product_id, category, sub_category, product_name,
        sales, quantity, discount, profit
    FROM orders_clean
    GROUP BY
        source_index, order_id, order_date, ship_date,
        ship_mode, customer_id, customer_name, segment,
        country_region, city, state, postal_code, region,
        product_id, category, sub_category, product_name,
        sales, quantity, discount, profit
    HAVING COUNT(*) > 1
) AS duplicates;

SELECT
    postal_code,
    COUNT(*) AS records
FROM orders_clean
WHERE city = 'Burlington'
  AND state = 'Vermont'
  AND country_region = 'United States'
GROUP BY postal_code;

UPDATE orders_clean
SET postal_code = 'NaN'
WHERE postal_code IS NULL
  AND city = 'Burlington'
  AND state = 'Vermont'
  AND country_region = 'United States';
  
SELECT COUNT(*) AS remaining_missing_postal_codes
FROM orders_clean
WHERE postal_code IS NULL;

SELECT COUNT(*) AS rows_with_extra_spaces
FROM orders_clean
WHERE order_id <> TRIM(order_id)
   OR ship_mode <> TRIM(ship_mode)
   OR customer_id <> TRIM(customer_id)
   OR customer_name <> TRIM(customer_name)
   OR segment <> TRIM(segment)
   OR country_region <> TRIM(country_region)
   OR city <> TRIM(city)
   OR state <> TRIM(state)
   OR region <> TRIM(region)
   OR product_id <> TRIM(product_id)
   OR category <> TRIM(category)
   OR sub_category <> TRIM(sub_category)
   OR product_name <> TRIM(product_name);
   
   
### Check inconsistent category values

SELECT DISTINCT ship_mode
FROM orders_clean
ORDER BY ship_mode;

SELECT DISTINCT segment
FROM orders_clean
ORDER BY segment;

SELECT DISTINCT category, sub_category
FROM orders_clean
ORDER BY category, sub_category;

SELECT DISTINCT region
FROM orders_clean
ORDER BY region;

SELECT COUNT(*) AS invalid_date_records
FROM orders_clean
WHERE ship_date < order_date;

SELECT
    (SELECT COUNT(*) FROM orders_raw) AS raw_records,
    (SELECT COUNT(*) FROM orders_clean) AS clean_records;