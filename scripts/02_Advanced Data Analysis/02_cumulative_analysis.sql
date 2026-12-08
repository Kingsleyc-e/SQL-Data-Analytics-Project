
/*
===============================================================================
Cumulative Analysis
===============================================================================
Purpose:
    - To calculate running totals and moving averages for key business metrics.
    - To track cumulative performance and measure progress over time.
    - To identify long-term trends, growth patterns, and changes in business
      performance.

SQL Functions Used:
    - Window Functions: SUM() OVER(), AVG() OVER()
===============================================================================
*/
 


-- Calculate the total sales per month and the running total for sales over time
SELECT 
	*,
	SUM(total_sales) OVER(ORDER BY order_date) running_total_sales,
	SUM(total_sales) OVER(PARTITION BY YEAR(order_date) ORDER BY YEAR(order_date)) yearly_running_total_sales
FROM (
	SELECT 
		DATETRUNC(month, order_date) order_date,
		SUM(sales_amount) total_sales
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATETRUNC(month, order_date)
)t

 
