/*
=============================================================================
Product Report
=============================================================================
Purpose:
	- This report consolidates key product metrics and behaviors

Highlights:
	1. Gathers essential fields such as product name, category, subcategory, and cost.
	2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.  
	3. Aggregates product-level metrics:
		- total orders
		- total sales
		- total quantity sold
		- total customers (unique)
		- lifespan (in months)
	4. Calculates valuable KPIs:
		- recency (months since last sale)
		- average order revenue (AOR)
		- average monthly revenue
=============================================================================
*/
/*
-- Create 'gold.report_products' View
IF OBJECT_ID('gold.report_products', 'V') IS NOT NULL
	DROP VIEW gold.report_products; 
GO 
CREATE VIEW gold.report_products AS
*/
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
		f.order_date, 
		p.product_no, 
		p.product_name, 
		p.category,
		p.subcategory,
		p.cost
	FROM gold.fact_sales f
	LEFT JOIN gold.dim_products p
	ON p.product_key = f.product_key 
	WHERE f.order_date IS NOT NULL
),
product_aggregation AS (
/*
----------------------------------------------------------------------------
2. Product Aggregations: Summarises key metrics at the product level
----------------------------------------------------------------------------
*/
	SELECT 
		product_key,
		product_no, 
		product_name, 
		category,
		subcategory,
		cost,
		COUNT(DISTINCT order_no) total_orders,
		SUM(sales_amount) total_sales,
		SUM(quantity) quantity,
		COUNT(DISTINCT product_key) total_products,
		MAX(order_date) latest_order,
		DATEDIFF(month, MIN(order_date), MAX(order_date)) lifespan
	FROM base_query
	GROUP BY product_key, product_no, product_name, category, subcategory, cost
)
SELECT 
	product_key,
		product_no, 
		product_name, 
		category,
		subcategory,
		cost, 
		total_sales,
	CASE
		WHEN total_sales >= 1000000 THEN 'High-Performers'
		WHEN total_sales BETWEEN 100000 AND 999999 THEN 'Mid-Range'
		ELSE 'Low-Performers'
	END product_segment,
	latest_order,
	DATEDIFF(month, latest_order, GETDATE()) recency,
	total_orders, 
	quantity,
	total_products, 
	lifespan,
	-- compute average order value (AVO)
	CASE 
		WHEN total_orders = 0 THEN 0
		ELSE total_sales / total_orders
	END avg_order_value,
	-- Compute average monthly spending
	CASE
		WHEN lifespan = 0 THEN 0
		ELSE total_sales / lifespan
	END avg_monthly_spending
FROM product_aggregation