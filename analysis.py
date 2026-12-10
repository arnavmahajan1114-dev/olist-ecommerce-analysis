"""Fetch Olist data, load it into SQLite, run queries.sql, build dashboard.html."""
import json, sqlite3, urllib.request
from pathlib import Path
import pandas as pd

URL = "https://raw.githubusercontent.com/olist/work-at-olist-data/master/datasets/"
FILES = {n: f"olist_{f}_dataset.csv" for n, f in [("orders","orders"),("items","order_items"),
         ("products","products"),("customers","customers"),("reviews","order_reviews")]}
FILES["translation"] = "product_category_name_translation.csv"

Path("data").mkdir(exist_ok=True)
db = sqlite3.connect(":memory:")
for table, name in FILES.items():
    path = Path("data", name)
    if not path.exists():
        urllib.request.urlretrieve(URL + name, path)
    pd.read_csv(path, encoding="utf-8-sig").drop_duplicates().to_sql(table, db, index=False)

out = {}
for block in Path("queries.sql").read_text().split("-- name: ")[1:]:
    name, sql = block.split("\n", 1)
    if name == "base":
        db.executescript(sql)
    else:
        out[name] = pd.read_sql(sql, db)

k = out.pop("kpi").iloc[0]
d = out["delay"]
head = f"Late orders average {d.value.iloc[-1]:.1f} stars at 8+ days, against {d.value.iloc[0]:.1f} when on time"
cards = [("Delivered orders", f"{k.orders:,.0f}"), ("Product revenue", f"R$ {k.revenue/1e6:.2f}M"),
         ("Average order value", f"R$ {k.aov:.0f}"), ("Average delivery", f"{k.days:.1f} days"),
         ("Delivered late", f"{k.late:.1f}%"), ("Average review", f"{k.score:.2f} / 5"),
         ("Repeat customers", f"{k['repeat']:.1f}%")]
html = (Path("template.html").read_text()
        .replace("__HEAD__", head)
        .replace("__KPI__", "".join(f"<div><b>{v}</b><span>{n}</span></div>" for n, v in cards))
        .replace("__DATA__", json.dumps({n: t.to_dict("records") for n, t in out.items()})))
Path("dashboard.html").write_text(html, encoding="utf-8")

for n, v in cards: print(n, v)
for n, t in out.items(): print(f"\n{n}\n{t.to_string(index=False)}")
