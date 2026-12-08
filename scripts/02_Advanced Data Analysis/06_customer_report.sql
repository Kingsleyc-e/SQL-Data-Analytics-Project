/*
=============================================================================
Customer Report
=============================================================================
Purpose:
	- This report consolidates key customer metrics and behaviors

Highlights:
	1. Gathers essential fields such as names, ages, and transaction details.
	2. Segments customers into categories (VIP, Regular, New) and age groups.
	3. Aggregates customer-level metrics:
		- total orders
		- total sales
		- total quantity purchased
		- total products
		- lifespan (in months)
	4. Calculates valuable KPIs:
		- recency (months since last order)
		- average order value
		- average monthly spend
=============================================================================
*/
-- Create 'gold.report_customers' View
IF OBJECT_ID('gold.report_customers', 'V') IS NOT NULL
	DROP VIEW gold.report_customers; 
GO 
CREATE VIEW gold.report_customers AS
/*
----------------------------------------------------------------------------
Create view from the query for easy communication
----------------------------------------------------------------------------
*/ 
WITH base_query AS (
/*
----------------------------------------------------------------------------
1. Base Query: Retrieves core columns from tables
----------------------------------------------------------------------------
*/
	SELECT
		f.order_no,
		f.product_key,
		f.sales_amount,
		f.quantity,
		c.customer_key,
		c.customer_no,
		f.order_date,
		CONCAT(c.first_name, c.last_name) customer_name, 
		DATEDIFF(year, c.birthdate, GETDATE()) age
	FROM gold.fact_sales f
	LEFT JOIN gold.dim_customers c
	ON f.customer_key = c.customer_key
	WHERE f.order_date IS NOT NULL
),
customer_aggregation AS (
/*
----------------------------------------------------------------------------
2. Customer Aggregations: Summarises key metrics at the customer level
----------------------------------------------------------------------------
*/
SELECT 
	customer_key,
	customer_no,
	customer_name, 
	age,
	COUNT(DISTINCT order_no) total_orders,
	SUM(sales_amount) total_spending,
	SUM(quantity) quantity,
	COUNT(DISTINCT product_key) total_products,
	MAX(order_date) latest_order,
	DATEDIFF(month, MIN(order_date), MAX(order_date)) lifespan
FROM base_query
GROUP BY customer_key, customer_no, customer_name, age
)
SELECT 
	customer_key, 
	customer_no, 
	customer_name, 
	age,
	CASE 
		WHEN age < 20 THEN 'Under 20'
		WHEN age BETWEEN 20 AND 29 THEN'20-29'
		WHEN age BETWEEN 30 AND 39 THEN'30-39'
		WHEN age BETWEEN 40 AND 49 THEN '40-49'
		ELSE '50 and above'
	END age_group,
	CASE
		WHEN lifespan >= 12 AND total_spending > 5000 THEN 'VIP'
		WHEN lifespan >= 12 AND total_spending <= 5000 THEN 'Regular'
		ELSE 'New'
	END customer_segment,
	latest_order,
	DATEDIFF(month, latest_order, GETDATE()) recency,
	total_orders,
	total_spending,
	quantity,
	total_products, 
	lifespan,
	-- compute average order value (AVO)
	CASE 
		WHEN total_orders = 0 THEN 0
		ELSE total_spending / total_orders
	END avg_order_value,
	-- Compute average monthly spending
	CASE
		WHEN lifespan = 0 THEN 0
		ELSE total_spending / lifespan
	END avg_monthly_spending
FROM customer_aggregation

-- SELECT * FROM gold.report_customers