-- Schema for the Polder Seeds B.V. FP&A model (SQLite)
DROP TABLE IF EXISTS dim_region;      CREATE TABLE dim_region (region_code TEXT PRIMARY KEY, region_name TEXT);
DROP TABLE IF EXISTS dim_product;     CREATE TABLE dim_product (product_code TEXT PRIMARY KEY, product_name TEXT, list_price_eur REAL, unit_cost_eur REAL);
DROP TABLE IF EXISTS dim_cost_centre; CREATE TABLE dim_cost_centre (cost_centre_code TEXT PRIMARY KEY, cost_centre_name TEXT);
DROP TABLE IF EXISTS fact_sales_budget; CREATE TABLE fact_sales_budget (month TEXT, region_code TEXT, product_code TEXT, units INTEGER, net_price_eur REAL, unit_cost_eur REAL);
DROP TABLE IF EXISTS fact_sales_actual; CREATE TABLE fact_sales_actual (month TEXT, region_code TEXT, product_code TEXT, units INTEGER, net_price_eur REAL, unit_cost_eur REAL);
DROP TABLE IF EXISTS fact_opex;       CREATE TABLE fact_opex (month TEXT, cost_centre_code TEXT, budget_eur REAL, actual_eur REAL);
