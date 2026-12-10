-- Revenue variance bridge by region for 2026: volume, mix and price effects
-- volume = (total actual units - total budget units) x budget average price
-- mix    = sum over products of (actual units - actual total units x budget share) x budget price
-- price  = sum over products of (actual price - budget price) x actual units
WITH b AS (
  SELECT region_code, product_code, SUM(units) AS u, SUM(units*net_price_eur)/SUM(units) AS p
  FROM fact_sales_budget WHERE month LIKE '2026%' GROUP BY region_code, product_code),
a AS (
  SELECT region_code, product_code, SUM(units) AS u, SUM(units*net_price_eur)/SUM(units) AS p
  FROM fact_sales_actual WHERE month LIKE '2026%' GROUP BY region_code, product_code),
bt AS (SELECT region_code, SUM(u) AS u_tot, SUM(u*p)/SUM(u) AS p_avg FROM b GROUP BY region_code),
at AS (SELECT region_code, SUM(u) AS u_tot FROM a GROUP BY region_code),
j AS (
  SELECT b.region_code, b.product_code, b.u AS bu, b.p AS bp, a.u AS au, a.p AS ap,
         bt.u_tot AS bu_tot, bt.p_avg AS bp_avg, at.u_tot AS au_tot
  FROM b JOIN a USING (region_code, product_code)
         JOIN bt USING (region_code) JOIN at USING (region_code))
SELECT region_code,
       ROUND(SUM(bu*bp),0)                                   AS revenue_bud,
       ROUND(MAX((au_tot-bu_tot)*bp_avg),0)                  AS volume_effect,
       ROUND(SUM((au - au_tot*bu/bu_tot)*bp),0)              AS mix_effect,
       ROUND(SUM((ap-bp)*au),0)                              AS price_effect,
       ROUND(SUM(au*ap),0)                                   AS revenue_act
FROM j GROUP BY region_code ORDER BY region_code;
