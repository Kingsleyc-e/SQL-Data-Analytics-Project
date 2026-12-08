-- Calculate the total sales per month and thhe running total fo sales over time
SELECT 
	*,
	SUM(total_sales) OVER(ORDER BY order_date) running_total_sales,
	SUM(total_sales) OVER(PARTITION BY order_date ORDER BY order_date) yearly_running_total_sales
FROM (
	SELECT 
		DATETRUNC(month, order_date) order_date,
		SUM(sales_amount) total_sales
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATETRUNC(month, order_date)
)t


--SELECT * FROM gold.fact_sales
