USE sales_analytics;

WITH customer_sales AS (

    SELECT
        customer_id,
        customer_name,

        COUNT(*) AS total_orders,

        COUNT(DISTINCT product_id)
            AS unique_products_purchased,

        SUM(quantity) AS total_quantity_purchased,

        MIN(order_date) AS first_purchase_date,

        MAX(order_date) AS last_purchase_date,

        SUM(net_revenue) AS net_revenue,

        SUM(profit) AS gross_profit,

        AVG(net_revenue) AS average_order_value,

        COUNT(discount) AS known_discount_orders

    FROM retail_sales

    GROUP BY customer_id, customer_name

)

SELECT
    customer_id,
    customer_name,
    total_orders,
    unique_products_purchased,
    total_quantity_purchased,
    first_purchase_date,
    last_purchase_date,

    DATEDIFF(
        last_purchase_date,
        first_purchase_date
    ) AS customer_lifespan_days,

    ROUND(net_revenue, 2)
        AS customer_lifetime_revenue,

    ROUND(gross_profit, 2)
        AS customer_lifetime_profit,

    ROUND(average_order_value, 2)
        AS average_order_value,

    ROUND(
        gross_profit * 100.0 /
        NULLIF(net_revenue, 0),
        2
    ) AS profit_margin_percent,

    ROUND(
        known_discount_orders * 100.0 /
        NULLIF(total_orders, 0),
        2
    ) AS financial_coverage_percent,

    DENSE_RANK() OVER (
        ORDER BY net_revenue DESC
    ) AS customer_revenue_rank,

    DENSE_RANK() OVER (
        ORDER BY gross_profit DESC
    ) AS customer_profit_rank,

    CASE
        WHEN total_orders = 1
            THEN 'One-Time Customer'
        WHEN total_orders > 1
            THEN 'Repeat Customer'
    END AS customer_type

FROM customer_sales

ORDER BY customer_revenue_rank, customer_id;


WITH customer_orders AS (

    SELECT
        customer_id,

        COUNT(*) AS total_orders,

        SUM(net_revenue) AS net_revenue,

        SUM(profit) AS gross_profit

    FROM retail_sales

    GROUP BY customer_id

)

SELECT
    COUNT(*) AS total_customers,

    SUM(
        CASE WHEN total_orders = 1
            THEN 1 ELSE 0 END
    ) AS one_time_customers,

    SUM(
        CASE WHEN total_orders > 1
            THEN 1 ELSE 0 END
    ) AS repeat_customers,

    ROUND(
        SUM(
            CASE WHEN total_orders > 1
                THEN 1 ELSE 0 END
        ) * 100.0 /
        NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customer_rate,

    ROUND(AVG(total_orders), 2)
        AS average_orders_per_customer,

    ROUND(AVG(net_revenue), 2)
        AS average_revenue_per_customer,

    ROUND(AVG(gross_profit), 2)
        AS average_profit_per_customer,

    MAX(total_orders)
        AS highest_customer_order_count

FROM customer_orders;


