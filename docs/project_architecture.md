# Project architecture and setup

## Data flow

The [generator](../scripts/generate_dataset.py) uses seed 42. Its 100,000 synthetic records include deliberate data-quality issues. Cleaning removes 500 duplicates and rejects 349 invalid transactions. The [transformed CSV](../data/processed/retail_sales_transformed.csv) contains 99,151 rows and 31 columns.

| Consumer | Input and output |
|---|---|
| MySQL | Notebook 04 loads the transformed transactions. The [SQL scripts](../sql/) analyse the retail_sales table. Notebook 05 records business results. |
| Python | [Notebook 06](../notebooks/06_exploratory_data_analysis.ipynb) produces statistical summaries, customer cohorts, RFM scores, discount analysis and reconciliation reports. |
| Power BI | [Sales_Model.xlsx](../powerbi/Sales_Model.xlsx) supplies FactSales, DimDate, DimCustomer and DimProduct. Each dimension filters sales through a one-to-many relationship. |
| Excel | The [report builder](../scripts/run_excel_report.py) stages a fresh transaction extract, uses Excel Desktop for native PivotTables and checks the filtered outputs before replacing the dashboard. |

## Local setup

The original environment used Windows, Python 3.9.4, MySQL 8, Excel Desktop and Power BI Desktop. Use a working copy for regenerating outputs. Some notebooks write reports and the generator replaces the raw CSV.

From PowerShell at the project root, with Python 3.9 installed, create an environment if one does not already exist.

    py -3.9 -m venv venv
    .\venv\Scripts\python.exe -m pip install -r requirements.txt
    .\venv\Scripts\python.exe -m jupyter notebook

Select the project Python kernel. The example assumes the pinned packages are available for your interpreter. The saved reports and diagrams can be reviewed without installing the stack.

## Refresh paths

- To review the prepared data, start with the transformed CSV and [EDA validation](final_eda_validation.md). The saved MySQL reconciliation is a snapshot. Running the source notebooks requires local MySQL credentials and the sales_analytics database. Review local paths and database write operations before running notebooks 01–05.
- For Power BI, open [the final PBIX](../powerbi/Retail_Sales_Final.pbix). Refresh currently points to D:\Sales_Business_Analytics\powerbi\Sales_Model.xlsx. After moving the project, use Data source settings to change the Excel source to your local workbook. The [editable PBIP](../powerbi/Final/Dashboard.pbip) uses the same source. Its local cache is excluded from Git. Refresh before reviewing it.
- For Excel, follow the [automation guide](excel_reporting.md). The baseline covers January 2023 through December 2025. The report builder checks the approved KPI snapshot and uses fixed period and filter tests.
- The final EDA checks compare against the original project inventory. If the original replay backup is absent, they check saved evidence. A new execution with changed file hashes can require a fresh baseline.

## Aggregation rules

Keep order IDs as text. Compute known net revenue as gross revenue less recorded discounts. Subtract matched product costs for gross profit. For example, calculating profit from known revenue minus costs for all orders would incorrectly include costs from 398 unmatched transactions. Distinct customers may appear across several products or channels, so recalculate distinct counts at the requested level.
