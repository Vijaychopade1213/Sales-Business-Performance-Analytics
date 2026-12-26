# Excel reporting automation

Double-click [Run_Excel_Report.cmd](../Run_Excel_Report.cmd) from the project folder. Close Sales_Automated.xlsx before rebuilding. Keep the Windows session signed in with Excel Desktop available.

The workflow uses the project Python environment and the existing transformed CSV. It reads the 17 approved KPIs from reports/business_kpi_summary.csv. It does not regenerate raw sales or update MySQL. The current templates and filter checks target the January 2023 through December 2025 portfolio dataset. Review the date ranges, fixed chart capacity, test selections and KPI reference before using another reporting period.

1. Build the summary sheets and KPI Explorer.
2. Create a fresh transaction extract and five native PivotTables.
3. Build one dashboard with four charts and five connected slicers.
4. Apply and verify conditional formatting.
5. Exercise the slicers in Excel and compare the resulting KPIs with the source CSV.

The report is published to excel/Sales_Automated.xlsx after validation. The next successful run replaces this generated file. Save manual edits separately. Existing step workbooks are left untouched. A timestamped log and successful filter checks are stored in excel/run_logs. If a run fails, check the newest log before using any previous report.

For a non-interactive command window run:

    .\Run_Excel_Report.cmd --test

The flag skips the final pause. It still generates and publishes the workbook.
