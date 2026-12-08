/*
===============================================================================
Change Over Time Analysis
===============================================================================
Purpose:
    - To analyse trends, growth, and changes in key business metrics over time.
    - To identify historical patterns, fluctuations, and potential seasonality.
    - To measure performance growth or decline across different time periods.

SQL Functions Used:
    - Date Functions: DATEPART(), DATETRUNC(), FORMAT()
    - Aggregate Functions: SUM(), COUNT(), AVG()
===============================================================================
*/
 

-- Analyze sales performance over time
-- SELECT * FROM gold.fact_sales
SELECT
    YEAR(order_date) order_year,
	MONTH(order_date) order_month,
	SUM(sales_amount) total_sales,
	SUM(quantity) total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY order_year, order_month;

-- Using Datetrunc
SELECT
    DATETRUNC(year, order_date) order_year,
    DATETRUNC(month, order_date) order_month,
    SUM(sales_amount) total_sales,
	SUM(quantity) total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(year, order_date), DATETRUNC(month, order_date)
ORDER BY DATETRUNC(year, order_date), DATETRUNC(month, order_date)


-- Using Format
-- Format returns text, that affects the month's sorting as they will be sorted alphabetically instead
SELECT 
    FORMAT(order_date, 'yyyy-MMM') order_month,
    SUM(sales_amount) total_sales,
	SUM(quantity) total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY FORMAT(order_date, 'yyyy-MMM')
ORDER BY order_month
 
