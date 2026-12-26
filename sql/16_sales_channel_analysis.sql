USE sales_analytics;

-- Sales Channel Data Understanding

SELECT
    sales_channel,

    COUNT(*) AS total_orders,

    COUNT(DISTINCT customer_id)
        AS total_customers,

    SUM(quantity) AS total_quantity_sold,

    COUNT(discount)
        AS known_discount_orders,

    SUM(discount_missing_flag)
        AS missing_discount_orders

FROM retail_sales

GROUP BY sales_channel

ORDER BY total_orders DESC;



-- Sales Channel Revenue and Profitability Analysis

WITH channel_sales AS (

    SELECT
        sales_channel,

        COUNT(*) AS total_orders,

        COUNT(DISTINCT customer_id)
            AS total_customers,

        SUM(quantity) AS total_quantity_sold,

        SUM(gross_revenue) AS gross_revenue,

        SUM(discount_amount) AS known_discount,

        SUM(net_revenue) AS known_net_revenue,

        SUM(profit) AS known_gross_profit,

        AVG(net_revenue) AS average_order_value,

        COUNT(discount) AS known_discount_orders

    FROM retail_sales

    GROUP BY sales_channel

)

SELECT
    sales_channel,
    total_orders,
    total_customers,
    total_quantity_sold,

    ROUND(gross_revenue, 2)
        AS gross_revenue,

    ROUND(known_discount, 2)
        AS known_discount,

    ROUND(known_net_revenue, 2)
        AS known_net_revenue,

    ROUND(known_gross_profit, 2)
        AS known_gross_profit,

    ROUND(
        known_gross_profit * 100.0 /
        NULLIF(known_net_revenue, 0),
        2
    ) AS profit_margin_percent,

    ROUND(average_order_value, 2)
        AS average_order_value,

    ROUND(
        total_orders * 100.0 /
        NULLIF(SUM(total_orders) OVER (), 0),
        2
    ) AS order_contribution_percent,

    ROUND(
        known_net_revenue * 100.0 /
        NULLIF(SUM(known_net_revenue) OVER (), 0),
        2
    ) AS revenue_contribution_percent,

    ROUND(
        known_gross_profit * 100.0 /
        NULLIF(SUM(known_gross_profit) OVER (), 0),
        2
    ) AS profit_contribution_percent,

    ROUND(
        known_discount_orders * 100.0 /
        NULLIF(total_orders, 0),
        2
    ) AS financial_coverage_percent,

    DENSE_RANK() OVER (
        ORDER BY known_net_revenue DESC
    ) AS revenue_rank,

    DENSE_RANK() OVER (
        ORDER BY known_gross_profit DESC
    ) AS profit_rank

FROM channel_sales

ORDER BY known_net_revenue DESC;