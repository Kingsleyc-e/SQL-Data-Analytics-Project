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