-- Analyze sales performance over time
-- SELECT * FROM gold.fact_sales
SELECT
	MONTH(order_date) order_month,
	SUM(sales_amount) total_sales,
	SUM(quantity) total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY MONTH(order_date)
ORDER BY order_month
 