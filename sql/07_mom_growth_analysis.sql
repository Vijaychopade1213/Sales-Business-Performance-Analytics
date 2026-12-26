USE sales_analytics;

WITH monthly_sales AS (

    SELECT
        year AS sales_year,
        month AS sales_month,
        `year_month` AS sales_period,

        COUNT(*) AS total_orders,

        SUM(net_revenue) AS net_revenue,

        SUM(profit) AS gross_profit

    FROM retail_sales

    GROUP BY
        year,
        month,
        `year_month`

),

monthly_comparison AS (

    SELECT
        *,

        LAG(net_revenue) OVER (
            ORDER BY sales_year, sales_month
        ) AS previous_month_revenue,

        LAG(gross_profit) OVER (
            ORDER BY sales_year, sales_month
        ) AS previous_month_profit,

        LAG(total_orders) OVER (
            ORDER BY sales_year, sales_month
        ) AS previous_month_orders

    FROM monthly_sales

)

SELECT
    sales_period,

    total_orders,

    ROUND(net_revenue, 2)
        AS current_revenue,

    ROUND(previous_month_revenue, 2)
        AS previous_revenue,

    ROUND(
        (net_revenue - previous_month_revenue)
        * 100.0 /
        NULLIF(previous_month_revenue, 0),
        2
    ) AS revenue_mom_growth_percent,

    ROUND(gross_profit, 2)
        AS current_profit,

    ROUND(previous_month_profit, 2)
        AS previous_profit,

    ROUND(
        (gross_profit - previous_month_profit)
        * 100.0 /
        NULLIF(previous_month_profit, 0),
        2
    ) AS profit_mom_growth_percent,

    ROUND(
        (total_orders - previous_month_orders)
        * 100.0 /
        NULLIF(previous_month_orders, 0),
        2
    ) AS orders_mom_growth_percent

FROM monthly_comparison

ORDER BY sales_year, sales_month;