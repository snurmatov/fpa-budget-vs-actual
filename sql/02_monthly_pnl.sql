-- Monthly gross-margin P&L: actual versus budget
WITH a AS (
  SELECT month, SUM(units*net_price_eur) AS revenue, SUM(units*unit_cost_eur) AS cogs
  FROM fact_sales_actual GROUP BY month),
b AS (
  SELECT month, SUM(units*net_price_eur) AS revenue, SUM(units*unit_cost_eur) AS cogs
  FROM fact_sales_budget GROUP BY month),
o AS (
  SELECT month, SUM(actual_eur) AS opex_act, SUM(budget_eur) AS opex_bud FROM fact_opex GROUP BY month)
SELECT a.month,
       ROUND(a.revenue,0)                         AS revenue_act,
       ROUND(b.revenue,0)                         AS revenue_bud,
       ROUND(a.revenue-b.revenue,0)               AS revenue_var,
       ROUND(a.revenue-a.cogs,0)                  AS gross_margin_act,
       ROUND(b.revenue-b.cogs,0)                  AS gross_margin_bud,
       ROUND(100.0*(a.revenue-a.cogs)/a.revenue,1) AS gm_pct_act,
       ROUND(100.0*(b.revenue-b.cogs)/b.revenue,1) AS gm_pct_bud,
       ROUND(a.revenue-a.cogs-o.opex_act,0)       AS ebit_act,
       ROUND(b.revenue-b.cogs-o.opex_bud,0)       AS ebit_bud
FROM a JOIN b USING (month) JOIN o USING (month)
ORDER BY a.month;
