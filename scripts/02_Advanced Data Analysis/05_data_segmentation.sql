
/*
===============================================================================
Cumulative Analysis
===============================================================================
Purpose:
    - Calculate running totals and moving averages for key business metrics.
    - Track cumulative performance and changes over time.
    - Identify long-term trends and support business performance analysis.

SQL Functions Used:
    - Window Functions: SUM() OVER(), AVG() OVER()
    - PARTITION BY: Segment cumulative calculations by specific dimensions.
    - ORDER BY: Define the sequence of calculations.
    - ROWS BETWEEN: Specify the window frame for moving averages.
===============================================================================
*/



/* Segment products into cost ranges and 
count how many products fall into each segement */

SELECT 
	cost_range,
	COUNT(product_key) total_products 
FROM
(
	SELECT
		product_key,
		product_name,
		cost,
		CASE
			WHEN cost < 100 THEN 'Below 100'
			WHEN cost BETWEEN 100 AND 500 THEN '100 - 500'
			WHEN cost BETWEEN 501 AND 1000 THEN '501 - 1000'
			ELSE 'Above 1000'
		END cost_range
	FROM gold.dim_products
)t
GROUP BY cost_range
ORDER BY total_products DESC


/* 
Group customers into three segments based on their spending behavior.
- VIP: Customers with at least 12 months of history and spending more than $5,000
- Regular: Customers with at least 12 months of history but spending $5,000 or less
- New: Customers with a lifespan less than 12 months
And find the total number of customers by each group
*/ 
-- To get the lifespan, check the first order date and last order date of each customer
WITH customer_spending AS (
	SELECT
		c.customer_key customer_key,
		c.first_name first_name,
		MAX(f.order_date) latest_order,
		MIN(f.order_date) first_order,
		DATEDIFF(month, MIN(order_date), MAX(order_date)) lifespan,
		SUM(f.sales_amount) total_spending 
	FROM gold.fact_sales f
	LEFT JOIN gold.dim_customers c
	ON f.customer_key = c.customer_key
	GROUP BY c.customer_key, c.first_name
), 
-- customer segmentation
customer_count AS (
	SELECT 
		customer_key,
		first_name,
		lifespan,
		total_spending,
		CASE
			WHEN lifespan >= 12 AND total_spending > 5000 THEN 'VIP'
			WHEN lifespan >= 12 AND total_spending <= 5000 THEN 'Regular'
			ELSE 'New'
		END customer_segment
	FROM customer_spending
)
-- Calculate the total number of customers for the segments
SELECT
	customer_segment,
	COUNT(customer_key) total_customers
FROM customer_count
GROUP BY customer_segment
