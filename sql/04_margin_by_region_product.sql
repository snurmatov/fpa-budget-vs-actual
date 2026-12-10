-- 2026 gross margin by region and product, actual versus budget
WITH a AS (SELECT region_code, product_code, SUM(units*net_price_eur) r, SUM(units*unit_cost_eur) c FROM fact_sales_actual WHERE month LIKE '2026%' GROUP BY 1,2),
b AS (SELECT region_code, product_code, SUM(units*net_price_eur) r, SUM(units*unit_cost_eur) c FROM fact_sales_budget WHERE month LIKE '2026%' GROUP BY 1,2)
SELECT r.region_name, p.product_name,
       ROUND(a.r,0) AS revenue_act, ROUND(a.r-a.c,0) AS gm_act, ROUND(100.0*(a.r-a.c)/a.r,1) AS gm_pct_act,
       ROUND(b.r-b.c,0) AS gm_bud, ROUND((a.r-a.c)-(b.r-b.c),0) AS gm_var
FROM a JOIN b USING (region_code, product_code)
JOIN dim_region r USING (region_code) JOIN dim_product p USING (product_code)
ORDER BY gm_var;
