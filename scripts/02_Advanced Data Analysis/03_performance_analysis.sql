/* Analyze the yearly performance of products by comparing their sales 
to both the average sales performance of the product and the previous year's sales */
-- SELECT * FROM gold.fact_sales
SELECT
	*,
	AVG(current_sales) OVER(PARTITION BY product_name) avg_product_sales,
	current_sales - AVG(current_sales) OVER(PARTITION BY product_name) sales_avg_diff,
	CASE
		WHEN current_sales - AVG(current_sales) OVER(PARTITION BY product_name) > 0 THEN 'Above Avg'
		WHEN current_sales - AVG(current_sales) OVER(PARTITION BY product_name) < 0 THEN 'Below Avg'
		ELSE 'Avg'
	END sales_avg_changes,
	-- year-over-year analysis
	LAG(current_sales) OVER(PARTITION BY product_name ORDER BY yearly_sales) py_sales,
	current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY yearly_sales) cy_py_diff,
	CASE
		WHEN current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY yearly_sales) > 0 THEN 'Increase'
		WHEN current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY yearly_sales) < 0 THEN 'Decrease'
		ELSE 'No change' 
	END cy_py_change
 
FROM (
	SELECT
		YEAR(f.order_date) yearly_sales, 
		p.product_name, 
		SUM(f.sales_amount) current_sales 
	FROM gold.fact_sales f
	LEFT JOIN gold.dim_products p
	ON f.product_key = p.product_key
	WHERE order_date IS NOT NULL
	GROUP BY p.product_key, p.product_name, YEAR(f.order_date)
)t
ORDER BY product_name, yearly_sales