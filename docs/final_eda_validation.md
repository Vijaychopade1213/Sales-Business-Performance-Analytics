# Final EDA validation and Power BI handover

The synthetic retail dataset covers January 2023 through December 2025.
38 checks passed. All seven final audit CSVs were read back.
This is a source readiness assessment. Power BI relationships and measures still need implementation and testing.

## Evidence

- [Validation results](../reports/final_eda/validation.csv) cover transactions, KPIs, reports, charts, findings, replay and model inputs.
- [KPI comparison](../reports/final_eda/kpi_reconciliation.csv) reconciles 17 recomputed metrics to saved Python and MySQL values within 0.005. No live database refresh was performed.
- [Inventory](../reports/final_eda/report_inventory.csv) covers 363 pre-audit CSVs. Nine upstream reports were outside the EDA replay.
- A fresh Jupyter kernel executed the 135 cells preceding Step 97 on copied data. The run reused the verified PNG library. The [record](../reports/final_eda/replay_record.csv) identifies the code and data.
- The replay reproduced 354 CSVs. Numeric comparisons use absolute tolerance 0.000001. Regional export sizes were checked against each run's files separately.
- [Chart gallery](eda_gallery.html) includes 178 verified PNG files. [Selected findings](../reports/final_eda/business_findings.csv) compare observations to rounded published values.

## Model design

Use [transformed sales](../data/processed/retail_sales_transformed.csv) at order grain. Derive the [proposed dimensions](../reports/final_eda/power_bi_inputs.csv) and use one-to-many, single-direction relationships to Sales.
Keep IDs as text, dates as dates, money as fixed decimal and discount as a decimal fraction formatted as a percentage.
Keep the customer RFM snapshot separate from transaction-level history. Its labels describe the end of the observation period.

## Baseline for report testing

- 99,151 orders including 398 with missing discounts. Do not impute zero.
- Known net revenue INR 1,702,304,751.71 and gross profit INR 369,183,539.78. Exclude unknown orders from financial denominators and matched costs.
- Weighted gross margin 21.69% and average order value INR 17,238.01. Recompute ratios under filters.
- Validate totals without filters first, then compare years, channels and categories. Do not sum distinct customers across groups.
