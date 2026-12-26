USE sales_analytics;

WITH yearly_sales AS (

    SELECT
        year AS sales_year,

        COUNT(*) AS total_orders,

        COUNT(DISTINCT customer_id)
            AS total_customers,

        SUM(net_revenue) AS net_revenue,

        SUM(profit) AS gross_profit

    FROM retail_sales

    GROUP BY year

),

yearly_comparison AS (

    SELECT
        *,

        LAG(net_revenue) OVER (
            ORDER BY sales_year
        ) AS previous_year_revenue,

        LAG(gross_profit) OVER (
            ORDER BY sales_year
        ) AS previous_year_profit,

        LAG(total_orders) OVER (
            ORDER BY sales_year
        ) AS previous_year_orders,

        LAG(total_customers) OVER (
            ORDER BY sales_year
        ) AS previous_year_customers

    FROM yearly_sales

)

SELECT
    sales_year,

    total_orders,

    total_customers,

    ROUND(net_revenue, 2)
        AS current_revenue,

    ROUND(previous_year_revenue, 2)
        AS previous_revenue,

    ROUND(
        (net_revenue - previous_year_revenue)
        * 100.0 /
        NULLIF(previous_year_revenue, 0),
        2
    ) AS revenue_yoy_growth_percent,

    ROUND(gross_profit, 2)
        AS current_profit,

    ROUND(previous_year_profit, 2)
        AS previous_profit,

    ROUND(
        (gross_profit - previous_year_profit)
        * 100.0 /
        NULLIF(previous_year_profit, 0),
        2
    ) AS profit_yoy_growth_percent,

    ROUND(
        (total_orders - previous_year_orders)
        * 100.0 /
        NULLIF(previous_year_orders, 0),
        2
    ) AS orders_yoy_growth_percent,

    ROUND(
        (total_customers - previous_year_customers)
        * 100.0 /
        NULLIF(previous_year_customers, 0),
        2
    ) AS customers_yoy_growth_percent

FROM yearly_comparison

ORDER BY sales_year;