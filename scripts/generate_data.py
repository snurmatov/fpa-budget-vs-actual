"""Generate synthetic monthly data for a fictional vegetable seeds distributor,
Polder Seeds B.V., used for a budget-versus-actual FP&A exercise.
All figures are invented. Run: python scripts/generate_data.py"""
import csv, random, datetime as dt
from pathlib import Path

random.seed(42)
OUT = Path(__file__).resolve().parents[1] / "data"
OUT.mkdir(exist_ok=True)

regions = [("BNL", "Benelux"), ("DACH", "Germany, Austria, Switzerland"),
           ("IBR", "Iberia"), ("NOR", "Nordics"), ("CEE", "Central and Eastern Europe"),
           ("CAS", "Central Asia")]
products = [("TOM", "Tomato", 0.42, 0.16), ("CUC", "Cucumber", 0.35, 0.13),
            ("PEP", "Sweet pepper", 0.48, 0.19), ("LET", "Lettuce", 0.12, 0.05),
            ("ONI", "Onion", 0.09, 0.04)]          # code, name, list price per seed (EUR), unit cost
region_size = {"BNL": 1.4, "DACH": 1.1, "IBR": 1.0, "NOR": 0.5, "CEE": 0.8, "CAS": 0.6}
# sowing seasonality: Q1 peak for greenhouse crops
season = [1.25, 1.35, 1.2, 1.0, 0.85, 0.75, 0.7, 0.75, 0.9, 1.0, 1.05, 1.2]
cost_centres = [("SAL", "Sales"), ("MKT", "Marketing"), ("LOG", "Logistics"), ("G&A", "General and administration")]

months = [dt.date(y, m, 1) for y in (2025, 2026) for m in range(1, 13)]

def w(name, header, rows):
    with open(OUT / name, "w", newline="") as f:
        cw = csv.writer(f); cw.writerow(header); cw.writerows(rows)

w("dim_region.csv", ["region_code", "region_name"], regions)
w("dim_product.csv", ["product_code", "product_name", "list_price_eur", "unit_cost_eur"], products)
w("dim_cost_centre.csv", ["cost_centre_code", "cost_centre_name"], cost_centres)

budget, actual = [], []
for m in months:
    for rc, _ in regions:
        for pc, _, price, cost in products:
            base = 300_000 * region_size[rc] * season[m.month - 1] * (1.06 if m.year == 2026 else 1.0)
            if pc in ("LET", "ONI"): base *= 2.2          # cheaper seeds sell in larger volumes
            b_units = round(base * random.uniform(0.97, 1.03))
            b_price = round(price * (1.03 if m.year == 2026 else 1.0), 4)
            budget.append([m.isoformat(), rc, pc, b_units, b_price, round(cost, 4)])
            # actuals: volume noise, a 2026 price squeeze in Iberia, strong Central Asia growth
            vol = random.uniform(0.88, 1.10)
            if rc == "CAS": vol *= 1.15
            if rc == "IBR" and m.year == 2026: vol *= 0.92
            a_price = b_price * random.uniform(0.95, 1.02)
            if rc == "IBR" and m.year == 2026: a_price *= 0.94
            a_cost = cost * random.uniform(0.98, 1.06)
            actual.append([m.isoformat(), rc, pc, round(b_units * vol), round(a_price, 4), round(a_cost, 4)])

hdr = ["month", "region_code", "product_code", "units", "net_price_eur", "unit_cost_eur"]
w("fact_sales_budget.csv", hdr, budget)
w("fact_sales_actual.csv", hdr, actual)

opex_budget = {"SAL": 500_000, "MKT": 220_000, "LOG": 260_000, "G&A": 300_000}
opex = []
for m in months:
    for cc, _ in cost_centres:
        b = opex_budget[cc] * (1.04 if m.year == 2026 else 1.0)
        a = b * random.uniform(0.92, 1.08)
        if cc == "LOG" and m.year == 2026 and m.month >= 6: a *= 1.12   # freight overspend
        opex.append([m.isoformat(), cc, round(b, 2), round(a, 2)])
w("fact_opex.csv", ["month", "cost_centre_code", "budget_eur", "actual_eur"], opex)
print("Data written to", OUT)
