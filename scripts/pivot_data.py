"""Build a lean transaction source or verify every pivot row against the CSV."""
from pathlib import Path
import sys
import pandas as pd
import numpy as np
from openpyxl import Workbook, load_workbook

root = Path(__file__).resolve().parents[1]
source = root / "data/processed/retail_sales_transformed.csv"
cols = "order_id year year_month category region sales_channel segment quantity net_revenue profit".split()
names = ["Order ID", "Year", "Period", "Category", "Region", "Channel", "Segment",
         "Units", "Net Revenue", "Gross Profit"]
df = pd.read_csv(source, usecols=cols)[cols]
df.columns = names
assert df["Order ID"].is_unique and df["Order ID"].notna().all()
assert df["Net Revenue"].isna().equals(df["Gross Profit"].isna())
df["Known"] = df["Gross Profit"].notna().astype(int)
path = Path(sys.argv[2])
if sys.argv[1] == "source":
    wb = Workbook(write_only=True)
    ws = wb.create_sheet("Transactions")
    ws.append(list(df.columns))
    for row in df.astype(object).where(df.notna(), None).itertuples(index=False, name=None):
        ws.append(row)
    wb.save(path)
else:
    wb = load_workbook(path, read_only=True, data_only=True)
    for key in ["Period", "Category", "Region", "Channel", "Segment"]:
        ws = wb["Pivot " + key]
        result = df.groupby(key).agg({"Order ID": "size", "Known": "sum", "Units": "sum",
                                        "Net Revenue": "sum", "Gross Profit": "sum"})
        rows = list(ws.iter_rows(min_row=5, max_col=6, values_only=True))
        assert len(rows) == len(result) + 2, (key, rows[:2], rows[-2:])
        actual = pd.DataFrame(rows[1:-1]).set_index(0).sort_index()
        assert list(actual.index) == list(result.index)
        np.testing.assert_allclose(actual.values, result.values, rtol=0, atol=.005)
        np.testing.assert_allclose(rows[-1][1:], result.sum().values, rtol=0, atol=.005)
        print(key, len(result), "groups and grand total passed")
    assert wb["KPI Explorer"]["B18"].value == "2025-12"
    wb.close()
