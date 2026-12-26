USE sales_analytics;

WITH regional_sales AS (

    SELECT
        region,

        COUNT(*) AS total_orders,

        COUNT(DISTINCT customer_id)
            AS total_customers,

        SUM(quantity) AS total_quantity_sold,

        SUM(net_revenue) AS net_revenue,

        SUM(profit) AS gross_profit,

        COUNT(discount) AS known_discount_orders

    FROM retail_sales

    GROUP BY region

)

SELECT
    region,
    total_orders,
    total_customers,
    total_quantity_sold,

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

    DENSE_RANK() OVER (
        ORDER BY net_revenue DESC
    ) AS revenue_rank,

    DENSE_RANK() OVER (
        ORDER BY gross_profit DESC
    ) AS profit_rank

FROM regional_sales

ORDER BY revenue_rank, region;


WITH state_sales AS (

    SELECT
        region,
        state,

        COUNT(*) AS total_orders,

        COUNT(DISTINCT customer_id)
            AS total_customers,

        SUM(net_revenue) AS net_revenue,

        SUM(profit) AS gross_profit,

        COUNT(discount) AS known_discount_orders

    FROM retail_sales

    GROUP BY region, state

)

SELECT
    region,
    state,
    total_orders,
    total_customers,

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
        NULLIF(
            SUM(net_revenue) OVER (
                PARTITION BY region
            ), 0
        ),
        2
    ) AS regional_revenue_contribution,

    ROUND(
        known_discount_orders * 100.0 /
        NULLIF(total_orders, 0),
        2
    ) AS financial_coverage_percent,

    DENSE_RANK() OVER (
        ORDER BY net_revenue DESC
    ) AS national_state_rank,

    DENSE_RANK() OVER (
        PARTITION BY region
        ORDER BY net_revenue DESC
    ) AS regional_state_rank

FROM state_sales

ORDER BY region, regional_state_rank, state;


WITH city_sales AS (

    SELECT
        region,
        state,
        city,

        COUNT(*) AS total_orders,

        COUNT(DISTINCT customer_id)
            AS total_customers,

        SUM(quantity) AS total_quantity_sold,

        SUM(net_revenue) AS net_revenue,

        SUM(profit) AS gross_profit,

        COUNT(discount) AS known_discount_orders

    FROM retail_sales

    GROUP BY region, state, city

),

city_ranking AS (

    SELECT
        *,

        DENSE_RANK() OVER (
            ORDER BY net_revenue DESC
        ) AS national_city_rank,

        ROW_NUMBER() OVER (
            PARTITION BY region
            ORDER BY net_revenue DESC, state, city
        ) AS regional_city_rank

    FROM city_sales

)

SELECT
    region,
    state,
    city,
    total_orders,
    total_customers,
    total_quantity_sold,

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
    ) AS national_revenue_contribution,

    ROUND(
        net_revenue * 100.0 /
        NULLIF(
            SUM(net_revenue) OVER (
                PARTITION BY region
            ), 0
        ),
        2
    ) AS regional_revenue_contribution,

    ROUND(
        known_discount_orders * 100.0 /
        NULLIF(total_orders, 0),
        2
    ) AS financial_coverage_percent,

    national_city_rank,
    regional_city_rank,

    CASE
        WHEN regional_city_rank = 1
            THEN 'Regional Revenue Leader'
        ELSE 'Other Regional Market'
    END AS performance_status

FROM city_ranking

ORDER BY national_city_rank, state, city;