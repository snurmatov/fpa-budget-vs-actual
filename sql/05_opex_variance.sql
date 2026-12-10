-- 2026 operating expenses by cost centre: actual versus budget
SELECT c.cost_centre_name,
       ROUND(SUM(budget_eur),0) AS budget_eur, ROUND(SUM(actual_eur),0) AS actual_eur,
       ROUND(SUM(actual_eur)-SUM(budget_eur),0) AS variance_eur,
       ROUND(100.0*(SUM(actual_eur)-SUM(budget_eur))/SUM(budget_eur),1) AS variance_pct
FROM fact_opex JOIN dim_cost_centre c USING (cost_centre_code)
WHERE month LIKE '2026%' GROUP BY c.cost_centre_name ORDER BY variance_eur DESC;
