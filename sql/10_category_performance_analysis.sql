USE sales_analytics;

WITH category_sales AS (

    SELECT
        category,

        COUNT(*) AS total_orders,

        COUNT(DISTINCT customer_id)
            AS total_customers,

        COUNT(DISTINCT product_id)
            AS total_products,

        SUM(quantity) AS total_quantity_sold,

        SUM(gross_revenue) AS gross_revenue,

        SUM(net_revenue) AS net_revenue,

        SUM(profit) AS gross_profit,

        COUNT(discount) AS known_discount_orders

    FROM retail_sales

    GROUP BY category

)

SELECT
    category,

    total_orders,

    total_customers,

    total_products,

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

    ROUND(
        net_revenue * 100.0 /
        NULLIF(SUM(net_revenue) OVER (), 0),
        2
    ) AS revenue_contribution_percent,

    ROUND(
        gross_profit * 100.0 /
        NULLIF(SUM(gross_profit) OVER (), 0),
        2
    ) AS profit_contribution_percent,

    ROUND(
        known_discount_orders * 100.0 /
        NULLIF(total_orders, 0),
        2
    ) AS financial_coverage_percent,

    DENSE_RANK() OVER (
        ORDER BY net_revenue DESC
    ) AS revenue_rank,

    DENSE_RANK() OVER (
        ORDER BY gross_profit DESC
    ) AS profit_rank

FROM category_sales

ORDER BY revenue_rank, category;