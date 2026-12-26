# Sales and Business Performance Analytics

## Exploratory charts

[Open the offline gallery](eda_gallery.html) · [CSV index](../reports/chart_export/chart_catalog.csv)

178 PNG figures from 69 plotting cells. A single figure may contain several panels. Open the HTML file locally with the project folders intact.

Synthetic Indian retail data, January 2023 to December 2025. Amounts are in INR. One lakh is 100,000 and one crore is 10,000,000. Orders missing a discount count towards activity but have unknown net revenue and gross profit.

## Reading the figures

### Univariate (6)

Read distributions before averages. Wide price ranges can make a few orders dominate totals.

- [Cell 6, figure 1 · Net Revenue Distribution](../images/eda/01_univariate/c006_01_net_revenue_distribution.png)
- [Cell 7, figure 1 · Gross Profit Distribution](../images/eda/01_univariate/c007_01_gross_profit_distribution.png)
- [Cell 8, figure 1 · Order Quantity Distribution](../images/eda/01_univariate/c008_01_order_quantity_distribution.png)
- [Cell 9, figure 1 · Discount Percentage Distribution](../images/eda/01_univariate/c009_01_discount_percentage_distribution.png)
- [Cell 10, figure 1 · Univariate Box Plot Analysis](../images/eda/01_univariate/c010_01_univariate_box_plot_analysis.png)
- [Cell 12, figure 1 · Categorical Distribution Analysis](../images/eda/01_univariate/c012_01_categorical_distribution_analysis.png)

### Bivariate (7)

Compare relationships across two variables. Scatter plots show association, not causation.

- [Cell 16, figure 1 · Net Revenue vs Gross Profit](../images/eda/02_bivariate/c016_01_net_revenue_vs_gross_profit.png)
- [Cell 19, figure 1 · Discount vs Profit Margin](../images/eda/02_bivariate/c019_01_discount_vs_profit_margin.png)
- [Cell 21, figure 1 · Quantity vs Net Revenue](../images/eda/02_bivariate/c021_01_quantity_vs_net_revenue.png)
- [Cell 25, figure 1 · Category Performance Analysis](../images/eda/02_bivariate/c025_01_category_performance_analysis.png)
- [Cell 29, figure 1 · Category vs Profit Margin](../images/eda/02_bivariate/c029_01_category_vs_profit_margin.png)
- [Cell 33, figure 1 · Sales Channel Performance Analysis](../images/eda/02_bivariate/c033_01_sales_channel_performance_analysis.png)
- [Cell 35, figure 1 · Regional Business Performance Analysis](../images/eda/02_bivariate/c035_01_regional_business_performance_analysis.png)

### Multivariate (8)

Use the same metric across cells. Revenue scale and percentage margin answer different questions.

- [Cell 39, figure 1 · Category-wise Revenue Across Regions](../images/eda/03_multivariate/c039_01_category_wise_revenue_across_regions.png)
- [Cell 40, figure 1 · Category-wise Profit Margin Across Regions](../images/eda/03_multivariate/c040_01_category_wise_profit_margin_across_regions.png)
- [Cell 42, figure 1 · Category and Discount Profitability Analysis](../images/eda/03_multivariate/c042_01_category_and_discount_profitability_analysis.png)
- [Cell 44, figure 1 · Category and Sales Channel Performance Analysis](../images/eda/03_multivariate/c044_01_category_and_sales_channel_performance_analysis.png)
- [Cell 46, figure 1 · Customer Segment and Sales Channel Performance](../images/eda/03_multivariate/c046_01_customer_segment_and_sales_channel_performance.png)
- [Cell 48, figure 1 · Regional and Sales Channel Profitability Analysis](../images/eda/03_multivariate/c048_01_regional_and_sales_channel_profitability_analysis.png)
- [Cell 50, figure 1 · Annual Category Performance Analysis](../images/eda/03_multivariate/c050_01_annual_category_performance_analysis.png)
- [Cell 52, figure 1 · Quantity and Discount Profitability Analysis](../images/eda/03_multivariate/c052_01_quantity_and_discount_profitability_analysis.png)

### Correlation (15)

Pearson measures linear association. Spearman compares ranks. Some metrics share formula inputs.

- [Cell 57, figure 1 · Full Pearson Correlation Matrix](../images/eda/04_correlation/c057_01_full_pearson_correlation_matrix.png)
- [Cell 57, figure 2 · Pearson Correlation - Unique Relationships](../images/eda/04_correlation/c057_02_pearson_correlation_unique_relationships.png)
- [Cell 57, figure 3 · Top 10 Strongest Pearson Relationships](../images/eda/04_correlation/c057_03_top_10_strongest_pearson_relationships.png)
- [Cell 57, figure 4 · Pearson Correlation Strength Distribution](../images/eda/04_correlation/c057_04_pearson_correlation_strength_distribution.png)
- [Cell 59, figure 1 · Full Spearman Correlation Matrix](../images/eda/04_correlation/c059_01_full_spearman_correlation_matrix.png)
- [Cell 59, figure 2 · Spearman Correlation - Unique Relationships](../images/eda/04_correlation/c059_02_spearman_correlation_unique_relationships.png)
- [Cell 59, figure 3 · Top 10 Strongest Spearman Relationships](../images/eda/04_correlation/c059_03_top_10_strongest_spearman_relationships.png)
- [Cell 59, figure 4 · Spearman Correlation Strength Distribution](../images/eda/04_correlation/c059_04_spearman_correlation_strength_distribution.png)
- [Cell 61, figure 1 · Correlation Relationship Classification](../images/eda/04_correlation/c061_01_correlation_relationship_classification.png)
- [Cell 61, figure 2 · Pearson vs Spearman Strength Transition](../images/eda/04_correlation/c061_02_pearson_vs_spearman_strength_transition.png)
- [Cell 61, figure 3 · Pearson vs Spearman Coefficient Comparison](../images/eda/04_correlation/c061_03_pearson_vs_spearman_coefficient_comparison.png)
- [Cell 61, figure 4 · Top 10 Pearson vs Spearman Differences](../images/eda/04_correlation/c061_04_top_10_pearson_vs_spearman_differences.png)
- [Cell 62, figure 1 · Key Business Correlation Relationships](../images/eda/04_correlation/c062_01_key_business_correlation_relationships.png)
- [Cell 62, figure 2 · Discount vs Weighted Profit Margin / Discount vs Loss-Making Order Rate](../images/eda/04_correlation/c062_02_discount_vs_weighted_profit_margin_discount_vs_loss_ma.png)
- [Cell 62, figure 3 · Business Recommendation Priorities](../images/eda/04_correlation/c062_03_business_recommendation_priorities.png)

### Outliers (23)

Treat flagged orders as review candidates. High-value sales can be valid and remain in the analysis.

- [Cell 67, figure 1 · IQR Outlier Percentage by Numerical Variable](../images/eda/05_outliers/c067_01_iqr_outlier_percentage_by_numerical_variable.png)
- [Cell 67, figure 2 · Lower vs Upper IQR Outlier Occurrences](../images/eda/05_outliers/c067_02_lower_vs_upper_iqr_outlier_occurrences.png)
- [Cell 67, figure 3 · IQR Transaction Classification](../images/eda/05_outliers/c067_03_iqr_transaction_classification.png)
- [Cell 67, figure 4 · Distribution of IQR Flags per Transaction](../images/eda/05_outliers/c067_04_distribution_of_iqr_flags_per_transaction.png)
- [Cell 67, figure 5 · IQR Outlier Analysis — Net Revenue](../images/eda/05_outliers/c067_05_iqr_outlier_analysis_net_revenue.png)
- [Cell 67, figure 6 · IQR Outlier Analysis — Gross Profit](../images/eda/05_outliers/c067_06_iqr_outlier_analysis_gross_profit.png)
- [Cell 68, figure 1 · Z-Score Outlier Percentage by Variable](../images/eda/05_outliers/c068_01_z_score_outlier_percentage_by_variable.png)
- [Cell 68, figure 2 · Net Revenue Z-Score Distribution](../images/eda/05_outliers/c068_02_net_revenue_z_score_distribution.png)
- [Cell 69, figure 1 · Modified Z-Score Outlier Percentage by Variable](../images/eda/05_outliers/c069_01_modified_z_score_outlier_percentage_by_variable.png)
- [Cell 69, figure 2 · Net Revenue Modified Z-Score Distribution](../images/eda/05_outliers/c069_02_net_revenue_modified_z_score_distribution.png)
- [Cell 70, figure 1 · Outlier Detection Method Comparison](../images/eda/05_outliers/c070_01_outlier_detection_method_comparison.png)
- [Cell 70, figure 2 · Transaction Review Priority by Method Consensus](../images/eda/05_outliers/c070_02_transaction_review_priority_by_method_consensus.png)
- [Cell 70, figure 3 · Pairwise Outlier Detection Similarity](../images/eda/05_outliers/c070_03_pairwise_outlier_detection_similarity.png)
- [Cell 71, figure 1 · Average Flagged Variables by Review Priority](../images/eda/05_outliers/c071_01_average_flagged_variables_by_review_priority.png)
- [Cell 71, figure 2 · Financial Status by Outlier Review Priority](../images/eda/05_outliers/c071_02_financial_status_by_outlier_review_priority.png)
- [Cell 72, figure 1 · Outlier Rate by Product Category](../images/eda/05_outliers/c072_01_outlier_rate_by_product_category.png)
- [Cell 72, figure 2 · Category and Variable Outlier Rate](../images/eda/05_outliers/c072_02_category_and_variable_outlier_rate.png)
- [Cell 72, figure 3 · Outlier Review Priority by Category](../images/eda/05_outliers/c072_03_outlier_review_priority_by_category.png)
- [Cell 73, figure 1 · Financial Contribution: Flagged vs Unflagged](../images/eda/05_outliers/c073_01_financial_contribution_flagged_vs_unflagged.png)
- [Cell 73, figure 2 · Hypothetical Financial Impact of Outlier Exclusion](../images/eda/05_outliers/c073_02_hypothetical_financial_impact_of_outlier_exclusion.png)
- [Cell 73, figure 3 · Weighted Profit Margin by Review Priority](../images/eda/05_outliers/c073_03_weighted_profit_margin_by_review_priority.png)
- [Cell 74, figure 1 · Outlier Treatment and Review Distribution](../images/eda/05_outliers/c074_01_outlier_treatment_and_review_distribution.png)
- [Cell 75, figure 1 · Outlier Business Recommendation Priorities](../images/eda/05_outliers/c075_01_outlier_business_recommendation_priorities.png)

### Financial (21)

Weighted gross margin divides known gross profit by known net revenue. Product cost excludes overhead.

- [Cell 80, figure 1 · Sales and Business Performance - Executive KPIs](../images/eda/06_financial/c080_01_sales_and_business_performance_executive_kpis.png)
- [Cell 80, figure 2 · Financial Performance Comparison](../images/eda/06_financial/c080_02_financial_performance_comparison.png)
- [Cell 80, figure 3 · Transaction Profitability Status](../images/eda/06_financial/c080_03_transaction_profitability_status.png)
- [Cell 80, figure 4 · Financial Data Coverage | 398 Incomplete Orders](../images/eda/06_financial/c080_04_financial_data_coverage_398_incomplete_orders.png)
- [Cell 81, figure 1 · Yearly Net Revenue and Gross Profit](../images/eda/06_financial/c081_01_yearly_net_revenue_and_gross_profit.png)
- [Cell 81, figure 2 · Year-over-Year Financial Growth](../images/eda/06_financial/c081_02_year_over_year_financial_growth.png)
- [Cell 81, figure 3 · Yearly Weighted Profit Margin](../images/eda/06_financial/c081_03_yearly_weighted_profit_margin.png)
- [Cell 81, figure 4 · Yearly Average Order Value](../images/eda/06_financial/c081_04_yearly_average_order_value.png)
- [Cell 82, figure 1 · Monthly Net Revenue and Gross Profit](../images/eda/06_financial/c082_01_monthly_net_revenue_and_gross_profit.png)
- [Cell 82, figure 2 · Month-over-Month Revenue Growth](../images/eda/06_financial/c082_02_month_over_month_revenue_growth.png)
- [Cell 82, figure 3 · Month-over-Month Gross Profit Growth](../images/eda/06_financial/c082_03_month_over_month_gross_profit_growth.png)
- [Cell 82, figure 4 · Monthly Order Volume](../images/eda/06_financial/c082_04_monthly_order_volume.png)
- [Cell 83, figure 1 · Monthly Weighted Profit Margin vs Overall Benchmark](../images/eda/06_financial/c083_01_monthly_weighted_profit_margin_vs_overall_benchmark.png)
- [Cell 83, figure 2 · Category-wise Weighted Profit Margin](../images/eda/06_financial/c083_02_category_wise_weighted_profit_margin.png)
- [Cell 83, figure 3 · Sales Channel Weighted Profit Margin](../images/eda/06_financial/c083_03_sales_channel_weighted_profit_margin.png)
- [Cell 83, figure 4 · Transaction-Level Profit Margin Distribution](../images/eda/06_financial/c083_04_transaction_level_profit_margin_distribution.png)
- [Cell 84, figure 1 · Revenue to Gross Profit Waterfall](../images/eda/06_financial/c084_01_revenue_to_gross_profit_waterfall.png)
- [Cell 84, figure 2 · Gross Revenue Composition](../images/eda/06_financial/c084_02_gross_revenue_composition.png)
- [Cell 84, figure 3 · Yearly Gross Revenue Breakdown](../images/eda/06_financial/c084_03_yearly_gross_revenue_breakdown.png)
- [Cell 84, figure 4 · Monthly Gross Revenue Breakdown](../images/eda/06_financial/c084_04_monthly_gross_revenue_breakdown.png)
- [Cell 85, figure 1 · Financial Insights by Review Priority](../images/eda/06_financial/c085_01_financial_insights_by_review_priority.png)

### Time Series (29)

Compare matching time periods. Moving averages smooth peaks and may omit early windows.

- [Cell 87, figure 1 · Daily Net Revenue (2023-2025) / Daily Gross Profit (2023-2025)](../images/eda/07_time_series/c087_01_daily_net_revenue_2023_2025_daily_gross_profit_2023_20.png)
- [Cell 88, figure 1 · Daily Net Revenue Trend](../images/eda/07_time_series/c088_01_daily_net_revenue_trend.png)
- [Cell 88, figure 2 · Monthly Revenue and Gross Profit Trend](../images/eda/07_time_series/c088_02_monthly_revenue_and_gross_profit_trend.png)
- [Cell 88, figure 3 · Quarterly Revenue and Gross Profit Trend](../images/eda/07_time_series/c088_03_quarterly_revenue_and_gross_profit_trend.png)
- [Cell 88, figure 4 · Quarterly Weighted Profit Margin](../images/eda/07_time_series/c088_04_quarterly_weighted_profit_margin.png)
- [Cell 89, figure 1 · Daily Revenue Moving Average Analysis](../images/eda/07_time_series/c089_01_daily_revenue_moving_average_analysis.png)
- [Cell 89, figure 2 · Daily Gross Profit Moving Average Analysis](../images/eda/07_time_series/c089_02_daily_gross_profit_moving_average_analysis.png)
- [Cell 89, figure 3 · Monthly Revenue Moving Average Analysis](../images/eda/07_time_series/c089_03_monthly_revenue_moving_average_analysis.png)
- [Cell 89, figure 4 · Monthly Gross Profit Moving Average Analysis](../images/eda/07_time_series/c089_04_monthly_gross_profit_moving_average_analysis.png)
- [Cell 89, figure 5 · Daily Revenue Deviation from 30-Day Moving Average](../images/eda/07_time_series/c089_05_daily_revenue_deviation_from_30_day_moving_average.png)
- [Cell 90, figure 1 · Daily Rolling Revenue Growth](../images/eda/07_time_series/c090_01_daily_rolling_revenue_growth.png)
- [Cell 90, figure 2 · Monthly Rolling Revenue Growth](../images/eda/07_time_series/c090_02_monthly_rolling_revenue_growth.png)
- [Cell 90, figure 3 · 30-Day Revenue, Profit and Order Growth](../images/eda/07_time_series/c090_03_30_day_revenue_profit_and_order_growth.png)
- [Cell 90, figure 4 · Latest Rolling Revenue Growth by Window](../images/eda/07_time_series/c090_04_latest_rolling_revenue_growth_by_window.png)
- [Cell 91, figure 1 · Monthly Revenue Seasonal Index](../images/eda/07_time_series/c091_01_monthly_revenue_seasonal_index.png)
- [Cell 91, figure 2 · Monthly Revenue Heatmap by Year](../images/eda/07_time_series/c091_02_monthly_revenue_heatmap_by_year.png)
- [Cell 91, figure 3 · Year-Normalized Monthly Seasonal Index](../images/eda/07_time_series/c091_03_year_normalized_monthly_seasonal_index.png)
- [Cell 91, figure 4 · Revenue, Profit and Order Seasonality](../images/eda/07_time_series/c091_04_revenue_profit_and_order_seasonality.png)
- [Cell 91, figure 5 · Monthly Seasonal Pattern Consistency](../images/eda/07_time_series/c091_05_monthly_seasonal_pattern_consistency.png)
- [Cell 92, figure 1 · Quarterly Seasonal Index Comparison](../images/eda/07_time_series/c092_01_quarterly_seasonal_index_comparison.png)
- [Cell 92, figure 2 · Quarterly Revenue Seasonality by Year](../images/eda/07_time_series/c092_02_quarterly_revenue_seasonality_by_year.png)
- [Cell 92, figure 3 · Average Daily Revenue by Weekday](../images/eda/07_time_series/c092_03_average_daily_revenue_by_weekday.png)
- [Cell 92, figure 4 · Weekday Seasonal Index by Year](../images/eda/07_time_series/c092_04_weekday_seasonal_index_by_year.png)
- [Cell 92, figure 5 · Weekday vs Weekend Average Daily Revenue](../images/eda/07_time_series/c092_05_weekday_vs_weekend_average_daily_revenue.png)
- [Cell 95, figure 1 · STL Decomposition: Monthly Revenue](../images/eda/07_time_series/c095_01_stl_decomposition_monthly_revenue.png)
- [Cell 95, figure 2 · STL Decomposition: Monthly Gross Profit](../images/eda/07_time_series/c095_02_stl_decomposition_monthly_gross_profit.png)
- [Cell 95, figure 3 · STL Decomposition: Monthly Orders](../images/eda/07_time_series/c095_03_stl_decomposition_monthly_orders.png)
- [Cell 95, figure 4 · Actual vs Seasonally Adjusted Revenue](../images/eda/07_time_series/c095_04_actual_vs_seasonally_adjusted_revenue.png)
- [Cell 95, figure 5 · Trend and Seasonal Strength Comparison](../images/eda/07_time_series/c095_05_trend_and_seasonal_strength_comparison.png)

### Products (29)

Read contribution alongside margin. Pareto ranking includes the product crossing the 80% threshold.

- [Cell 98, figure 1 · Product Assortment by Category](../images/eda/08_products/c098_01_product_assortment_by_category.png)
- [Cell 98, figure 2 · Average Product Unit Price by Category](../images/eda/08_products/c098_02_average_product_unit_price_by_category.png)
- [Cell 99, figure 1 · Category Revenue and Gross Profit](../images/eda/08_products/c099_01_category_revenue_and_gross_profit.png)
- [Cell 99, figure 2 · Category Revenue Contribution](../images/eda/08_products/c099_02_category_revenue_contribution.png)
- [Cell 99, figure 3 · Weighted Profit Margin by Category](../images/eda/08_products/c099_03_weighted_profit_margin_by_category.png)
- [Cell 99, figure 4 · Category Revenue and Profitability Matrix](../images/eda/08_products/c099_04_category_revenue_and_profitability_matrix.png)
- [Cell 99, figure 5 · Category Loss-Making Order Rate](../images/eda/08_products/c099_05_category_loss_making_order_rate.png)
- [Cell 100, figure 1 · Top 10 Products by Net Revenue](../images/eda/08_products/c100_01_top_10_products_by_net_revenue.png)
- [Cell 100, figure 2 · Top 10 Products by Gross Profit](../images/eda/08_products/c100_02_top_10_products_by_gross_profit.png)
- [Cell 100, figure 3 · Top 10 Products by Quantity Sold](../images/eda/08_products/c100_03_top_10_products_by_quantity_sold.png)
- [Cell 100, figure 4 · Product Revenue and Profitability Matrix](../images/eda/08_products/c100_04_product_revenue_and_profitability_matrix.png)
- [Cell 100, figure 5 · Product Performance Classification](../images/eda/08_products/c100_05_product_performance_classification.png)
- [Cell 100, figure 6 · Distribution of Product Profit Margins](../images/eda/08_products/c100_06_distribution_of_product_profit_margins.png)
- [Cell 101, figure 1 · Product Revenue Pareto Analysis](../images/eda/08_products/c101_01_product_revenue_pareto_analysis.png)
- [Cell 101, figure 2 · Revenue vs Profit Concentration](../images/eda/08_products/c101_02_revenue_vs_profit_concentration.png)
- [Cell 101, figure 3 · ABC Classification: Products vs Revenue](../images/eda/08_products/c101_03_abc_classification_products_vs_revenue.png)
- [Cell 101, figure 4 · Revenue vs Profit ABC Classification](../images/eda/08_products/c101_04_revenue_vs_profit_abc_classification.png)
- [Cell 101, figure 5 · Category-wise ABC Product Distribution](../images/eda/08_products/c101_05_category_wise_abc_product_distribution.png)
- [Cell 102, figure 1 · Net Revenue by Subcategory](../images/eda/08_products/c102_01_net_revenue_by_subcategory.png)
- [Cell 102, figure 2 · Gross Profit by Subcategory](../images/eda/08_products/c102_02_gross_profit_by_subcategory.png)
- [Cell 102, figure 3 · Weighted Profit Margin by Subcategory](../images/eda/08_products/c102_03_weighted_profit_margin_by_subcategory.png)
- [Cell 102, figure 4 · Subcategory Revenue and Profitability Matrix](../images/eda/08_products/c102_04_subcategory_revenue_and_profitability_matrix.png)
- [Cell 102, figure 5 · Revenue ABC Product Distribution by Subcategory](../images/eda/08_products/c102_05_revenue_abc_product_distribution_by_subcategory.png)
- [Cell 103, figure 1 · Highest Revenue Growth / Lowest Revenue Growth](../images/eda/08_products/c103_01_highest_revenue_growth_lowest_revenue_growth.png)
- [Cell 103, figure 2 · Product Revenue vs Profit Growth](../images/eda/08_products/c103_02_product_revenue_vs_profit_growth.png)
- [Cell 103, figure 3 · Product Growth and Profitability Matrix](../images/eda/08_products/c103_03_product_growth_and_profitability_matrix.png)
- [Cell 103, figure 4 · Product Growth Classification](../images/eda/08_products/c103_04_product_growth_classification.png)
- [Cell 103, figure 5 · Category Revenue and Profit Growth — 2025](../images/eda/08_products/c103_05_category_revenue_and_profit_growth_2025.png)
- [Cell 103, figure 6 · Top 10 Absolute Revenue Growth Drivers](../images/eda/08_products/c103_06_top_10_absolute_revenue_growth_drivers.png)

### Regional (30)

Consider order volume and product mix when comparing regions. Customers can use multiple channels.

- [Cell 106, figure 1 · Geographical Coverage by Region](../images/eda/09_regional/c106_01_geographical_coverage_by_region.png)
- [Cell 106, figure 2 · Order Coverage by Region and Sales Channel](../images/eda/09_regional/c106_02_order_coverage_by_region_and_sales_channel.png)
- [Cell 107, figure 1 · Revenue and Gross Profit by Region](../images/eda/09_regional/c107_01_revenue_and_gross_profit_by_region.png)
- [Cell 107, figure 2 · Weighted Profit Margin by Region](../images/eda/09_regional/c107_02_weighted_profit_margin_by_region.png)
- [Cell 107, figure 3 · Regional Revenue Contribution](../images/eda/09_regional/c107_03_regional_revenue_contribution.png)
- [Cell 107, figure 4 · Loss-Making Order Rate by Region](../images/eda/09_regional/c107_04_loss_making_order_rate_by_region.png)
- [Cell 107, figure 5 · Regional Revenue and Profitability Matrix](../images/eda/09_regional/c107_05_regional_revenue_and_profitability_matrix.png)
- [Cell 108, figure 1 · Revenue and Gross Profit by State](../images/eda/09_regional/c108_01_revenue_and_gross_profit_by_state.png)
- [Cell 108, figure 2 · Revenue Ranking by City](../images/eda/09_regional/c108_02_revenue_ranking_by_city.png)
- [Cell 108, figure 3 · Weighted Profit Margin by State](../images/eda/09_regional/c108_03_weighted_profit_margin_by_state.png)
- [Cell 108, figure 4 · Loss-Making Order Rate by City](../images/eda/09_regional/c108_04_loss_making_order_rate_by_city.png)
- [Cell 108, figure 5 · City Revenue and Profitability Matrix](../images/eda/09_regional/c108_05_city_revenue_and_profitability_matrix.png)
- [Cell 109, figure 1 · Revenue and Gross Profit by Sales Channel](../images/eda/09_regional/c109_01_revenue_and_gross_profit_by_sales_channel.png)
- [Cell 109, figure 2 · Sales Channel Revenue Contribution](../images/eda/09_regional/c109_02_sales_channel_revenue_contribution.png)
- [Cell 109, figure 3 · Profit Margin by Sales Channel](../images/eda/09_regional/c109_03_profit_margin_by_sales_channel.png)
- [Cell 109, figure 4 · Average Order Value by Channel](../images/eda/09_regional/c109_04_average_order_value_by_channel.png)
- [Cell 109, figure 5 · Loss-Making Order Rate by Channel](../images/eda/09_regional/c109_05_loss_making_order_rate_by_channel.png)
- [Cell 109, figure 6 · Customer Sales Channel Preference](../images/eda/09_regional/c109_06_customer_sales_channel_preference.png)
- [Cell 110, figure 1 · Region and Sales Channel Revenue](../images/eda/09_regional/c110_01_region_and_sales_channel_revenue.png)
- [Cell 110, figure 2 · Region and Sales Channel Gross Profit](../images/eda/09_regional/c110_02_region_and_sales_channel_gross_profit.png)
- [Cell 110, figure 3 · Region and Sales Channel Profitability](../images/eda/09_regional/c110_03_region_and_sales_channel_profitability.png)
- [Cell 110, figure 4 · Sales Channel Revenue Share Within Each Region](../images/eda/09_regional/c110_04_sales_channel_revenue_share_within_each_region.png)
- [Cell 110, figure 5 · Region and Channel Loss-Making Order Rate](../images/eda/09_regional/c110_05_region_and_channel_loss_making_order_rate.png)
- [Cell 110, figure 6 · Customer Channel Preference by Region](../images/eda/09_regional/c110_06_customer_channel_preference_by_region.png)
- [Cell 111, figure 1 · Regional Revenue Trends (2023-2025)](../images/eda/09_regional/c111_01_regional_revenue_trends_2023_2025.png)
- [Cell 111, figure 2 · Regional Revenue and Profit Growth - 2025](../images/eda/09_regional/c111_02_regional_revenue_and_profit_growth_2025.png)
- [Cell 111, figure 3 · Regional Revenue CAGR (2023-2025)](../images/eda/09_regional/c111_03_regional_revenue_cagr_2023_2025.png)
- [Cell 111, figure 4 · Regional Profit Margin Change - 2025](../images/eda/09_regional/c111_04_regional_profit_margin_change_2025.png)
- [Cell 111, figure 5 · Regional Contribution to Business Growth - 2025](../images/eda/09_regional/c111_05_regional_contribution_to_business_growth_2025.png)
- [Cell 111, figure 6 · Regional Growth and Profitability Matrix - 2025](../images/eda/09_regional/c111_06_regional_growth_and_profitability_matrix_2025.png)

### Customers (6)

Repeat purchases span the full dataset. Monthly retention counts activity in a particular month. RFM labels are descriptive.

- [Cell 114, figure 1 · Customer Distribution by Segment / Customer Distribution by Region](../images/eda/10_customers/c114_01_customer_distribution_by_segment_customer_distribution.png)
- [Cell 115, figure 1 · Customer revenue concentration / Customer revenue and gross profit](../images/eda/10_customers/c115_01_customer_revenue_concentration_customer_revenue_and_gr.png)
- [Cell 116, figure 1 · Orders per customer / Time to first return on a later date](../images/eda/10_customers/c116_01_orders_per_customer_time_to_first_return_on_a_later_da.png)
- [Cell 117, figure 1 · Share of known net revenue (%) / Weighted gross margin (%)](../images/eda/10_customers/c117_01_share_of_known_net_revenue_weighted_gross_margin.png)
- [Cell 118, figure 1 · RFM segments by known revenue share](../images/eda/10_customers/c118_01_rfm_segments_by_known_revenue_share.png)
- [Cell 119, figure 1 · Active share by cohort (%) / Weighted activity across eligible cohorts](../images/eda/10_customers/c119_01_active_share_by_cohort_weighted_activity_across_eligib.png)

### Discounts (4)

Compare order loss rates with aggregate margin. Break-even assumes fixed quantities and costs and excludes demand effects.

- [Cell 123, figure 1 · Weighted gross margin (%) / Share of orders with a loss (%)](../images/eda/11_discounts/c123_01_weighted_gross_margin_share_of_orders_with_a_loss.png)
- [Cell 124, figure 1 · Weighted gross margin (%) by category and discount](../images/eda/11_discounts/c124_01_weighted_gross_margin_by_category_and_discount.png)
- [Cell 125, figure 1 · Loss rate (%) by sales channel / Loss rate (%) by region](../images/eda/11_discounts/c125_01_loss_rate_by_sales_channel_loss_rate_by_region.png)
- [Cell 126, figure 1 · Sum of losses on negative-profit orders](../images/eda/11_discounts/c126_01_sum_of_losses_on_negative_profit_orders.png)

## Reproduction and validation

Use the project virtual environment. From the project root run `python scripts/export_eda_charts.py` with a saved, trusted notebook. The exporter executes the EDA code in a temporary working directory using a copy of the transformed CSV. It renders at 180 DPI, including figures missing from saved outputs. It skips customer and discount report exports.

Run Step 96 after the notebook setup cells. It reuses the existing inventory if present. To refresh after code or data changes, archive the existing images/eda directory first, then rerun Step 96. Generated gallery, guide and chart CSVs are refreshed from that inventory. The section mapping follows the original notebook order. Update it if cells move.

Cell indices start at zero. PNG paths in the CSV are relative to images/eda. Checks cover counts, source IDs, paths, file size, decoding, dimensions and pixel contrast. SHA-256 values support later file comparisons. These checks cannot detect every overlapping label or validate a business claim.

[Section totals](../reports/chart_export/chart_summary.csv) · [Validation](../reports/chart_export/chart_validation.csv) · [Notebook](../notebooks/06_exploratory_data_analysis.ipynb)
