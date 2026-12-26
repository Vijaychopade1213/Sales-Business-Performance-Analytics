USE sales_analytics;

WITH quarterly_sales AS (

    SELECT
        year AS sales_year,

        quarter AS sales_quarter,

        COUNT(*) AS total_orders,

        COUNT(DISTINCT customer_id)
            AS total_customers,

        SUM(quantity) AS total_quantity_sold,

        SUM(gross_revenue) AS gross_revenue,

        SUM(net_revenue) AS net_revenue,

        SUM(profit) AS gross_profit,

        COUNT(discount) AS known_discount_orders

    FROM retail_sales

    GROUP BY year, quarter

),

quarterly_comparison AS (

    SELECT
        *,

        LAG(net_revenue) OVER (
            ORDER BY sales_year, sales_quarter
        ) AS previous_quarter_revenue

    FROM quarterly_sales

)

SELECT
    sales_year,

    sales_quarter,

    total_orders,

    total_customers,

    total_quantity_sold,

    ROUND(gross_revenue, 2)
        AS gross_revenue,

    ROUND(net_revenue, 2)
        AS known_net_revenue,

    ROUND(gross_profit, 2)
        AS known_gross_profit,

    ROUND(
        gross_profit * 100.0 /
        NULLIF(net_revenue, 0),
        2
    ) AS profit_margin_percent,

    ROUND(previous_quarter_revenue, 2)
        AS previous_quarter_revenue,

    ROUND(
        (net_revenue - previous_quarter_revenue)
        * 100.0 /
        NULLIF(previous_quarter_revenue, 0),
        2
    ) AS qoq_growth_percent,

    ROUND(
        known_discount_orders * 100.0 /
        NULLIF(total_orders, 0),
        2
    ) AS financial_coverage_percent,

    CASE
        WHEN previous_quarter_revenue IS NULL
            THEN 'No Previous Data'
        WHEN net_revenue IS NULL
            THEN 'No Current Data'
        WHEN previous_quarter_revenue = 0
            THEN 'Zero Baseline'
        WHEN net_revenue > previous_quarter_revenue
            THEN 'Growth'
        WHEN net_revenue < previous_quarter_revenue
            THEN 'Decline'
        ELSE 'Stable'
    END AS performance_status

FROM quarterly_comparison

ORDER BY sales_year, sales_quarter;