/*
===============================================================================
Part-to-Whole Analysis
===============================================================================
Purpose:
    - To calculate the proportion of individual categories relative to the
      overall total.
    - To identify the contribution of each category to total sales.
    - To highlight the categories that contribute the most to overall business
      performance.

SQL Functions and Clauses Used:
    - Aggregate Function: SUM()
    - Window Function: SUM() OVER() for calculating the overall total.
===============================================================================
*/


-- Which categories contribute the most to overall sales?
-- SELECT * FROM gold.dim_products
SELECT
	*,
	SUM(category_sales) OVER() total_sales,
	CONCAT(ROUND(CAST(category_sales AS FLOAT) / (SUM(category_sales) OVER()) * 100, 2), '%') category_percentage
FROM (
	SELECT 
		p.category,
		SUM(f.sales_amount) category_sales 
	FROM gold.fact_sales f
	LEFT JOIN gold.dim_products p
	ON f.product_key = p.product_key
	GROUP BY p.category
)t
ORDER BY category_percentage DESC
