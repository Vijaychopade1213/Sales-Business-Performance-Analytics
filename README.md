# Sales and Business Performance Analytics

**Retail analytics portfolio · Python · MySQL · Power BI · Excel**

Which discounts deserve a closer look? In this synthetic Indian retail dataset, the 30% discount group lost **₹44,478.21** across 2,994 orders. Home & Kitchen alone lost ₹307,796.38 at that rate. The other four categories together earned ₹263,318.17. A useful first step would be to review item costs in Home & Kitchen before changing offers across all categories.

[Power BI report](powerbi/Retail_Sales_Final.pbix) · [Interactive Excel workbook](excel/Sales_Automated.xlsx) · [Analysis notebook](notebooks/06_exploratory_data_analysis.ipynb) · [SQL analysis](sql/17_discount_profitability_analysis.sql)

![Weighted gross margin by product category and discount level](images/eda/11_discounts/c124_01_weighted_gross_margin_by_category_and_discount.png)

[Category results](reports/discount_profitability/03_category/category_discount_performance.csv) · [Discount totals](reports/discount_profitability/02_levels/discount_level_summary.csv)

## Dashboard previews

### Power BI ? Sales overview

![Sales overview with monthly revenue, regional profit, category and channel comparisons](images/dashboard/powerbi.png)

[Open the report](powerbi/Retail_Sales_Final.pbix) or [inspect the editable project](powerbi/Final/Dashboard.pbip). Use the navigation bar to compare monthly growth, product pricing and customer markets.

### Excel ? Interactive sales dashboard

![Excel dashboard showing five sales metrics, four charts and five connected slicers](images/dashboard/excel.png)

[Open the workbook](excel/Sales_Automated.xlsx) or [review the automated build](scripts/run_excel_report.py). The two dashboards use the same transaction data. Power BI abbreviates large numbers, while Excel displays the full amounts in INR.

## Performance from January 2023 through December 2025

| Measure | Result |
|---|---:|
| Valid orders | 99,151 |
| Customers | 5,000 |
| Orders with known discounts | 98,753 |
| Known net revenue | ₹1,702,304,751.71 |
| Known gross profit | ₹369,183,539.78 |
| Weighted gross margin | 21.69% |
| Average known order value | ₹17,238.01 |

Each order represents one product transaction. All 398 orders with missing discounts count towards activity. Revenue and profit are unknown for those orders. Margin divides total known gross profit by total known net revenue. Average order value uses the 98,753 known orders. Gross profit excludes operating expenses, taxes and returns.

## Two customer questions

**How quickly did customers return?** All 5,000 customers placed more than one order over three years. Only 1,770 bought again in the calendar month immediately after their first observed purchase. The two rates measure different time windows. [Monthly cohort results](reports/customer_behaviour/06_retention/customer_retention_by_age.csv)

**Who might merit a reactivation test?** The [RFM rules](sql/14_rfm_customer_segmentation.sql) classified 1,037 customers as at risk. They contributed 27.69% of historical known revenue. A holdout test could measure incremental gross profit from reminders. This dataset contains no campaign outcomes.

## Explore the project

1. In Power BI Desktop, open the [five-page dashboard](powerbi/Retail_Sales_Final.pbix). On Sales overview, right-click a category bar and choose Drill through → Category detail. Use the back arrow to return.
2. In Excel Desktop, open [Sales Automated](excel/Sales_Automated.xlsx). Select 2025, South, Electronics, Online and Consumer. The dashboard should show 770 orders and ₹42,324,941.94 in known revenue. Clear the slicers to reset.
3. Browse the [chart guide](docs/eda_chart_guide.md) or open [the searchable gallery](docs/eda_gallery.html) locally with the images folder intact.
4. Review the [17 KPI comparisons](reports/final_eda/kpi_reconciliation.csv), [EDA checks](reports/final_eda/validation.csv) and [Excel checks](excel/final_validation.csv).

## Reproduce the work

See [architecture and setup](docs/project_architecture.md) for inputs, dependencies and refresh instructions. The [Excel automation guide](docs/excel_reporting.md) explains the Windows workflow. The outputs use simulated data with built-in seasonal patterns. Findings describe the sample and do not establish causal effects or actual company performance.
