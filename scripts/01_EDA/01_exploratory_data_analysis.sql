/*
===============================================================================
Database, Dimensions, and Date Range Exploration
===============================================================================
Purpose:
    - To explore the database structure, including available tables, schemas,
      columns, and metadata.
    - To examine the structure and distinct values within dimension tables.
    - To identify the date ranges of key data points and understand the
      historical coverage of the data.

SQL Functions and Metadata Used:
    - INFORMATION_SCHEMA.TABLES
    - INFORMATION_SCHEMA.COLUMNS
    - DISTINCT
    - ORDER BY
    - MIN(), MAX(), DATEDIFF()
===============================================================================
*/


-- Explore all objects in the DB
SELECT * FROM INFORMATION_SCHEMA.TABLES


-- Explore all columns in the DB
SELECT * FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'dim_customers'

/*
======================================
EXPLORATORY DATA ANALYSIS
======================================
*/
--Explore all countries our customers come from 
SELECT DISTINCT country FROM gold.dim_customers

-- Explore all categories 'The major divisions'
--SELECT DISTINCT category FROM gold.dim_products
SELECT DISTINCT category, subcategory, product_name FROM gold.dim_products
ORDER BY 1,2,3

-- Find the date of the first and last order
-- How many years of sales are available
SELECT * FROM gold.fact_sales

SELECT
	MIN(order_date) first_order_date,
	MAX(order_date) last_order_date,
	DATEDIFF(year, MIN(order_date), MAX(order_date)) yearly_range_diff
FROM gold.fact_sales

-- Find the date of the first and last order
-- How many orders each of them have
SELECT
	order_no,
	MIN(order_date) min_date,
	MAX(order_date) max_date,
	COUNT(order_no) order_no_count
FROM gold.fact_sales 
GROUP BY order_no
ORDER BY order_no_count DESC

-- Find the youngest and the oldest customer
SELECT
	MIN(birthdate) oldest_birthdate,
	MAX(birthdate) youngest_birthdate,
	DATEDIFF(year, MIN(birthdate), GETDATE()) oldest_date
FROM gold.dim_customers

