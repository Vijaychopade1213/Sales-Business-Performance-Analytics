# Sales and Business Performance Analytics

## 1. Executive Summary

This project analyzes synthetic retail sales transactions from January 2023 to December 2025 using Python, SQL, and MySQL. The objective is to evaluate sales performance, profitability, customer behavior, regional performance, and seasonal trends to support data-driven business decisions.

## 2. Dataset Overview

- Original records: 100,000
- Duplicate records removed: 500
- Invalid transactions rejected: 349
- Final analytical records: 99,151
- Unique customers: 5,000
- Unique products: 200
- Product categories: 5
- Sales regions: 5
- Analysis period: 36 months
- Financial data coverage: 99.60%

## 3. Key Business Performance Indicators

| KPI | Value |
|---|---:|
| Gross Revenue | INR 189.94 Crore |
| Known Net Revenue | INR 170.23 Crore |
| Known Gross Profit | INR 36.92 Crore |
| Gross Profit Margin | 21.69% |
| Total Orders | 99,151 |
| Total Quantity Sold | 239,894 |
| Average Order Value | INR 17,238.01 |
| Profitable Orders | 93,351 |
| Loss-Making Orders | 5,402 |
| Unknown Profit Orders | 398 |

## 4. Annual Sales Performance

| Year | Known Net Revenue | Known Gross Profit | Orders |
|---|---:|---:|---:|
| 2023 | INR 49.44 Cr | INR 10.68 Cr | 29,294 |
| 2024 | INR 56.82 Cr | INR 12.22 Cr | 33,119 |
| 2025 | INR 63.98 Cr | INR 14.02 Cr | 36,738 |

Revenue and gross profit increased consistently throughout the three-year analysis period.

## 5. Seasonality Analysis

- October to December represents the peak sales season in the simulated dataset.
- December 2025 recorded the highest monthly revenue of approximately INR 7.87 crore.
- March 2023 recorded the lowest monthly revenue of approximately INR 3.35 crore.
- Cumulative revenue, year-to-date performance, and three-month rolling averages were analyzed to monitor business growth.

## 6. Sales Channel Performance

- Online sales contributed 54.70% of known net revenue.
- Retail store sales contributed 45.30%.
- Online sales generated 54,444 orders.
- Retail stores generated 44,707 orders.
- Retail stores achieved a slightly higher gross profit margin than online sales.

## 7. Customer Segmentation

RFM analysis was performed using recency, frequency, and monetary value.

- Total customer segments: 8
- Champions: 521 customers
- Loyal Customers: 837 customers
- High-Value Customers: 497 customers
- At-Risk Customers: 1,037 customers

The At-Risk segment contributed approximately 27.69% of known net revenue, highlighting a potential opportunity to test customer retention strategies.

## 8. Discount and Profitability Analysis

- A total of 5,402 transactions generated negative gross profit.
- Transactions with discounts between 0% and 15% remained profitable in this dataset.
- Transactions with a 30% discount recorded an aggregate negative gross profit margin.
- Electronics contributed approximately 59.28% of total gross losses from loss-making transactions.

Discount strategies should be evaluated using product-level costs and profitability rather than revenue alone.

## 9. Business Recommendations

1. Plan inventory availability before peak sales periods.
2. Monitor product-level profitability and discount thresholds.
3. Test targeted retention campaigns for at-risk customers.
4. Evaluate online and retail channel performance independently.
5. Monitor monthly revenue, gross profit, and rolling averages.
6. Prioritize high-performing products and investigate loss-making transactions.
7. Improve financial data completeness through validation controls.

## 10. Technical Implementation

The project includes:

- Data profiling and quality assessment
- Data cleaning and transformation
- MySQL database integration
- Advanced SQL queries
- Common Table Expressions
- Window functions
- Ranking functions
- RFM customer segmentation
- Month-over-month and year-over-year growth analysis
- Cumulative revenue and rolling average analysis
- Database indexing and query performance evaluation
- Python-based SQL reporting and CSV export

## 11. Data Quality and Limitations

The dataset is synthetically generated for portfolio and educational purposes and does not represent actual company transactions.

Financial metrics exclude 398 transactions with missing discount information wherever net revenue and gross profit cannot be calculated reliably.

Gross profit represents net revenue minus product cost. Operating expenses, taxes, and returns are not included.

Seasonal patterns were intentionally incorporated into the dataset generation process. Business recommendations are illustrative and require validation against real-world business data before implementation.

## 12. Conclusion

The analysis demonstrates an end-to-end data analytics workflow covering data preparation, database management, advanced SQL analysis, customer segmentation, profitability assessment, and business reporting.