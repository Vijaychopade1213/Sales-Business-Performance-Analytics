"""Rebuild the Excel management report from project data and validated KPIs."""
from pathlib import Path
from tempfile import TemporaryDirectory

import numpy as np
import pandas as pd
from openpyxl import Workbook, load_workbook
from openpyxl.chart import LineChart, BarChart, Reference
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.table import Table, TableStyleInfo

root = Path(__file__).resolve().parents[1]
dest = root / "excel" / "Sales_Formula_Review.xlsx"
dest.parent.mkdir(exist_ok=True)
sales = pd.read_csv(root / "data/processed/retail_sales_transformed.csv", parse_dates=["order_date"])
ref = pd.read_csv(root / "reports/business_kpi_summary.csv").set_index("KPI")["Value"]
known = sales.discount.notna()
if not sales.order_id.is_unique or sales.order_id.isna().any():
    raise ValueError("Order IDs must be unique and complete")
for field in ["net_revenue", "profit", "discount_amount", "profit_margin"]:
    if not sales[field].notna().equals(known):
        raise ValueError(field)
net, profit = sales.net_revenue.sum(), sales.profit.sum()
values = {
    "Total Gross Revenue": sales.gross_revenue.sum(),
    "Total Known Discount": sales.discount_amount.sum(),
    "Total Known Net Revenue": net,
    "Total Product Cost": sales.total_cost.sum(),
    "Known-Discount Product Cost": sales.loc[known, "total_cost"].sum(),
    "Total Known Gross Profit": profit,
    "Overall Profit Margin": 100 * profit / net,
    "Total Orders": len(sales),
    "Total Customers": sales.customer_id.nunique(),
    "Total Products": sales.product_id.nunique(),
    "Total Quantity Sold": sales.quantity.sum(),
    "Known-Discount Average Order Value": net / known.sum(),
    "Profitable Orders": sales.profit.gt(0).sum(),
    "Loss-Making Orders": sales.profit.lt(0).sum(),
    "Break-Even Orders": sales.profit.eq(0).sum(),
    "Unknown Profit Orders": (~known).sum(),
    "Financial Data Coverage": 100 * known.mean(),
}
if set(ref.index) != set(values) or not np.allclose(ref, pd.Series(values)[ref.index], atol=.005, rtol=0):
    raise ValueError("KPI mismatch. Review the source and reference before publishing.")

book = Workbook()
dashboard = book.active
dashboard.title = "Overview"
navy, teal, pale = "123349", "006C70", "E4F3F3"
money, percent, count = '#,##0.00;[Red](#,##0.00);0.00', '0.00%;[Red](0.00%);0.00%', '#,##0'


def strip(ws, row, left, right, text, bg=navy, fg="FFFFFF", size=11):
    ws.merge_cells(start_row=row, start_column=left, end_row=row, end_column=right)
    cell = ws.cell(row, left, text)
    cell.fill = PatternFill("solid", fgColor=bg)
    cell.font = Font(name="Calibri", size=size, bold=True, color=fg)
    cell.alignment = Alignment(vertical="center", horizontal="left", indent=1)
    ws.row_dimensions[row].height = size + 14
    return cell


def setup(ws, title, subtitle, widths):
    ws.sheet_view.showGridLines = False
    ws.sheet_properties.pageSetUpPr.fitToPage = True
    ws.page_setup.orientation = "landscape"
    ws.page_setup.fitToWidth = 1
    ws.page_setup.fitToHeight = 1
    for i, width in enumerate(widths, 1):
        ws.column_dimensions[get_column_letter(i)].width = width
    strip(ws, 1, 1, len(widths), title, size=17)
    strip(ws, 2, 1, len(widths), subtitle, teal)
    if ws.title not in ("Overview", "KPI Explorer"):
        ws.freeze_panes = "B5"


def sheet(name, frame, widths, formats, note):
    ws = book.create_sheet(name)
    setup(ws, name + "   /   Sales review", note, widths)
    ws.append([])
    ws.append(list(frame.columns))
    for row in frame.itertuples(index=False, name=None):
        ws.append([None if pd.isna(v) else v for v in row])
        ws.row_dimensions[ws.max_row].height = 19
        for cell, fmt in zip(ws[ws.max_row], formats):
            cell.number_format = fmt
    tab = Table(displayName="Review" + name, ref=f"A4:{get_column_letter(len(widths))}{ws.max_row}")
    tab.tableStyleInfo = TableStyleInfo(name="TableStyleMedium2", showRowStripes=True)
    ws.add_table(tab)
    ws.row_dimensions[4].height = 26
    return ws


sales["period"] = sales.order_date.dt.strftime("%Y-%m")
frames = {}
for name, key in [("Monthly", "period"), ("Category", "category"), ("Region", "region"),
                  ("Channel", "sales_channel")]:
    grouped = sales.groupby(key)
    result = grouped.agg(Orders=("order_id", "size"), Known=("profit", "count"))
    result[["Net revenue", "Gross profit"]] = grouped[["net_revenue", "profit"]].sum(min_count=1)
    result["Margin"] = result["Gross profit"] / result["Net revenue"].replace(0, np.nan)
    result["AOV"] = result["Net revenue"] / result.Known.replace(0, np.nan)
    result["Coverage"] = result.Known / result.Orders
    if name != "Monthly":
        result = result.sort_values("Net revenue", ascending=False)
    frame = result.rename_axis("Month" if name == "Monthly" else name).reset_index()
    frames[name] = frame
    sheet(name, frame, [24, 13, 13, 21, 21, 14, 16, 15],
          ["General", count, count, money, money, percent, money, percent],
          "INR   /   Known = orders with recorded discounts. Margin and AOV use known orders only.")

audit = pd.DataFrame({"Metric": ref.index, "Calculated": pd.Series(values)[ref.index].values,
                      "Reference": ref.values, "Difference": pd.Series(values)[ref.index].values - ref.values,
                      "Result": "PASS"})
frames["Validation"] = audit
sheet("Validation", audit, [43, 23, 23, 17, 14], ["General", money, money, "0.000000", "General"],
      "Compared with business_kpi_summary.csv   /   Margin and coverage in percentage points. Tolerance 0.005.")
setup(dashboard, "Retail sales   /   Executive review",
      f"Synthetic data    |    {sales.period.min()} to {sales.period.max()}    |    INR    |    {len(sales):,} orders",
      [14] * 12)

for i, (label, value, fmt) in enumerate([
    ("Known net revenue", net, money), ("Known gross profit", profit, money),
    ("Weighted margin", profit / net, percent), ("Average order value", net / known.sum(), money)
]):
    col = 1 + 3*i
    strip(dashboard, 4, col, col+2, label, teal)
    strip(dashboard, 5, col, col+2, value, pale, navy, 15).number_format = fmt

for name, chart, anchor, title in [
    ("Monthly", LineChart(), "A7", "Monthly net revenue (INR)"),
    ("Category", BarChart(), "G7", "Net revenue by category (INR)")
]:
    ws = book[name]
    chart.add_data(Reference(ws, min_col=4, min_row=4, max_row=ws.max_row), titles_from_data=True)
    chart.set_categories(Reference(ws, min_col=1, min_row=5, max_row=ws.max_row))
    chart.title, chart.legend, chart.width, chart.height = title, None, 15.5, 8.7
    chart.y_axis.numFmt = '0,,"M"'
    if name == "Monthly":
        chart.x_axis.tickLblSkip = 6
        chart.series[0].graphicalProperties.line.solidFill = teal
    else:
        chart.type = "bar"
        chart.series[0].graphicalProperties.solidFill = "21658A"
    dashboard.add_chart(chart, anchor)
strip(dashboard, 26, 1, 12, f"Financial coverage   {known.mean():.2%}    |    {(~known).sum():,} missing discounts remain blank and are excluded from profit and revenue.", pale, navy)
strip(dashboard, 27, 1, 12, "Read the detail tabs for monthly trends, categories, regions and channels. Validation compares all 17 KPIs.", navy)
dashboard.print_area = "A1:L27"
# Step 99.2: year selector, formula-driven metrics and month lookup
from openpyxl.worksheet.datavalidation import DataValidation

review = book.create_sheet("KPI Explorer", 1)
setup(review, "KPI explorer   /   Annual and monthly review",
      "Choose a year and month in the gold cells. Financial amounts are in INR.", [32, 23, 24, 23, 21])

years = sorted(sales.order_date.dt.year.unique().tolist())

for address, choices, label, default in [
    ("B4", years, "Year", years[-1]), ("D4", list(range(1, 13)), "Month number", 12)
]:
    picker = DataValidation(type="list", formula1='"' + ",".join(map(str, choices)) + '"',
                            showErrorMessage=True, allow_blank=False)
    picker.error = "Select an available value from the list."
    review.add_data_validation(picker)
    picker.add(address)
    cell = review[address]
    cell.value = default
    cell.fill = PatternFill("solid", fgColor="FFE3A1")
    cell.font = Font(bold=True, color=navy, size=13)
    cell.alignment = Alignment(horizontal="center", vertical="center")
    review.cell(4, cell.column - 1, label).font = Font(bold=True, color=teal)
review.row_dimensions[4].height = 26
strip(review, 6, 1, 5, "Annual performance   /   All recorded months in the selected year", teal)
last = book["Monthly"].max_row
periods = f"Monthly!$A$5:$A${last}"
for i, (label, col, fmt) in enumerate([
    ("Orders", "B", count), ("Known orders", "C", count),
    ("Known net revenue", "D", money), ("Known gross profit", "E", money),
    ("Gross margin", "", percent), ("Average order value", "", money),
    ("Financial coverage", "", percent), ("Unknown orders", "", count),
    ("Months with sales", "", count)
], 7):
    review.cell(i, 1, label)
    if col:
        formula = f'=SUMIFS(Monthly!${col}$5:${col}${last},{periods},$B$4&"-*")'
    else:
        formula = {11: '=IFERROR(B10/B9,"N/A")', 12: '=IFERROR(B9/B8,"N/A")',
                   13: '=IFERROR(B8/B7,"N/A")', 14: "=B7-B8",
                   15: f'=COUNTIFS({periods},$B$4&"-*",Monthly!$B$5:$B${last},">0")'}[i]
    review.cell(i, 2, formula).number_format = fmt
    review.row_dimensions[i].height = 21
    review.cell(i, 2).fill = PatternFill("solid", fgColor=pale)
strip(review, 17, 1, 5, "Monthly lookup   /   Exact match on year and month", teal)
review["A18"] = "Selected period"
review["B18"] = '=B4&"-"&TEXT(D4,"00")'
for i, (label, col, fmt) in enumerate([
    ("Orders", "B", count), ("Known orders", "C", count), ("Net revenue", "D", money),
    ("Gross profit", "E", money), ("Gross margin", "F", percent),
    ("Average order value", "G", money), ("Coverage", "H", percent)
], 19):
    review.cell(i, 1, label)
    lookup = f'Monthly!${col}$5:${col}${last}'
    review.cell(i, 2, f'=IFERROR(INDEX({lookup},MATCH($B$18,{periods},0)),"N/A")').number_format = fmt
    review.cell(i, 2).fill = PatternFill("solid", fgColor=pale)
    review.row_dimensions[i].height = 21
strip(review, 7, 3, 5, "How to read these figures")
for i, message in enumerate([
    "SUMIFS adds monthly totals for the chosen year.",
    "COUNTIFS counts months with orders.",
    "Margin = total gross profit / net revenue.",
    "AOV = net revenue / known orders.",
    "Coverage = known orders / all orders.",
    "Unknown discounts stay outside financial totals.",
    "The Overview tab covers the entire dataset.",
], 8):
    strip(review, i, 3, 5, message, "F1F6FA", navy, 10)
strip(review, 27, 1, 5, "INDEX and MATCH retrieve one month. IFERROR displays N/A if the lookup fails.", pale, navy)
review.print_area = "A1:E27"

with TemporaryDirectory(dir=dest.parent) as tmp:
    path = Path(tmp) / dest.name
    book.save(path)
    check = load_workbook(path)
    if len(check["Overview"]._charts) != 2:
        raise ValueError("Chart count")
    for name, frame in frames.items():
        rows = list(check[name].values)
        saved = pd.DataFrame(rows[4:], columns=rows[3])
        pd.testing.assert_frame_equal(saved, frame, check_dtype=False, atol=.000001, rtol=0)
        if name != "Validation":
            np.testing.assert_allclose(saved[["Orders", "Known", "Net revenue", "Gross profit"]].sum(),
                                       [len(sales), known.sum(), net, profit], atol=.005, rtol=0)
        print(name, len(saved))
    check.close()
    path.replace(dest)
print(dest)

