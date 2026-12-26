USE sales_analytics;

WITH product_sales AS (

    SELECT
        product_id,
        product_name,
        category,
        sub_category,

        COUNT(*) AS total_orders,

        COUNT(DISTINCT customer_id)
            AS total_customers,

        SUM(quantity) AS total_quantity_sold,

        SUM(gross_revenue) AS gross_revenue,

        SUM(net_revenue) AS net_revenue,

        SUM(profit) AS gross_profit,

        COUNT(discount) AS known_discount_orders

    FROM retail_sales

    GROUP BY
        product_id,
        product_name,
        category,
        sub_category

),

product_ranking AS (

    SELECT
        *,

        RANK() OVER (
            ORDER BY net_revenue DESC
        ) AS overall_revenue_rank,

        DENSE_RANK() OVER (
            ORDER BY gross_profit DESC
        ) AS overall_profit_rank,

        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY net_revenue DESC, product_id
        ) AS category_product_rank

    FROM product_sales

)

SELECT
    product_id,
    product_name,
    category,
    sub_category,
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

    ROUND(
        net_revenue * 100.0 /
        NULLIF(SUM(net_revenue) OVER (), 0),
        2
    ) AS revenue_contribution_percent,

    ROUND(
        known_discount_orders * 100.0 /
        NULLIF(total_orders, 0),
        2
    ) AS financial_coverage_percent,

    overall_revenue_rank,
    overall_profit_rank,
    category_product_rank,

    CASE
        WHEN category_product_rank <= 5
            THEN 'Top 5 in Category'
        WHEN category_product_rank <= 10
            THEN 'Top 10 in Category'
        ELSE 'Outside Top 10'
    END AS performance_status

FROM product_ranking

ORDER BY overall_revenue_rank, product_id;