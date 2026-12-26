"""Build and verify the four Power BI import tables from transformed sales."""
from pathlib import Path
import os
import tempfile

import pandas as pd
from openpyxl import Workbook, load_workbook
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.table import Table, TableColumn, TableStyleInfo

root = Path(__file__).resolve().parents[1]
output = root / "powerbi" / "Sales_Model.xlsx"
data = pd.read_csv(root / "data/processed/retail_sales_transformed.csv", parse_dates=["order_date"])
customers = data[["customer_id", "customer_name", "segment", "region", "state", "city"]].drop_duplicates()
products = data[["product_id", "product_name", "category", "sub_category"]].drop_duplicates()
dates = pd.date_range(data.order_date.min(), data.order_date.max())
calendar = pd.DataFrame(dict(date=dates, year=dates.year, quarter="Q" + dates.quarter.astype(str),
                             month_number=dates.month, month_name=dates.month_name(),
                             year_month=dates.strftime("%Y-%m"), weekday_number=dates.dayofweek + 1,
                             weekday=dates.day_name()))
fact = data[["order_id", "order_date", "customer_id", "product_id", "sales_channel",
             "payment_method", "quantity", "unit_price", "cost_price", "discount",
             "discount_missing_flag", "gross_revenue", "discount_amount",
             "net_revenue", "total_cost", "profit"]]
tables = dict(FactSales=fact, DimCustomer=customers, DimProduct=products, DimDate=calendar)
book = Workbook(write_only=True)
for name, frame in tables.items():
    sheet = book.create_sheet(name)
    sheet.freeze_panes = "A2"
    for i, col in enumerate(frame, 1):
        sheet.column_dimensions[get_column_letter(i)].width = max(18, len(col)+4)
    sheet.append(list(frame.columns))
    for row in frame.astype(object).where(frame.notna(), None).itertuples(index=False, name=None):
        sheet.append(row)
    table = Table(displayName=name, ref=f"A1:{get_column_letter(len(frame.columns))}{len(frame)+1}")
    table.tableColumns = [TableColumn(id=i, name=col) for i, col in enumerate(frame, 1)]
    table.tableStyleInfo = TableStyleInfo(name="TableStyleMedium2", showRowStripes=True)
    sheet.add_table(table)
with tempfile.TemporaryDirectory(dir=output.parent) as folder:
    temp = Path(folder) / output.name
    book.save(temp)
    check = load_workbook(temp, read_only=True)
    for name, expected in tables.items():
        rows = check[name].values
        columns = next(rows)
        actual = pd.DataFrame(rows, columns=columns)
        pd.testing.assert_frame_equal(actual, expected.reset_index(drop=True),
                                      check_dtype=False, rtol=0, atol=1e-8)
        assert actual.iloc[:, 0].is_unique and actual.iloc[:, 0].notna().all()
        print(name, len(actual), flush=True)
        if name == "FactSales":
            assert actual.discount.isna().equals(actual.profit.isna())
            print(actual.discount.isna().sum(), actual.net_revenue.sum(), actual.profit.sum())
    check.close()
    if output.exists():
        raise FileExistsError("Archive the existing workbook before rebuilding.")
    os.rename(temp, output)
