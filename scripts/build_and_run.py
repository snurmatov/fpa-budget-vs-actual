"""Load the CSVs into SQLite, run every SQL file in /sql and export results to /output
(the CSVs Power BI reads). Run: python scripts/build_and_run.py"""
import csv, sqlite3
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
db = sqlite3.connect(ROOT / "polder_seeds.db")
db.executescript((ROOT / "sql" / "01_schema.sql").read_text())
for f in sorted((ROOT / "data").glob("*.csv")):
    with open(f) as fh:
        rows = list(csv.reader(fh)); hdr, body = rows[0], rows[1:]
    db.executemany(f"INSERT INTO {f.stem} VALUES ({','.join('?'*len(hdr))})", body)
db.commit()
out = ROOT / "output"; out.mkdir(exist_ok=True)
for q in sorted((ROOT / "sql").glob("0[2-9]*.sql")):
    cur = db.execute(q.read_text())
    cols = [d[0] for d in cur.description]; res = cur.fetchall()
    with open(out / (q.stem + ".csv"), "w", newline="") as fh:
        w = csv.writer(fh); w.writerow(cols); w.writerows(res)
    print(f"\n{q.stem}"); print(cols)
    for r in res[:8]: print(r)
