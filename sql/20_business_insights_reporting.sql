USE sales_analytics;

-- Executive Business KPI Report

SELECT

    MIN(order_date) AS analysis_start_date,

    MAX(order_date) AS analysis_end_date,

    COUNT(DISTINCT order_id)
        AS total_orders,

    COUNT(DISTINCT customer_id)
        AS total_customers,

    COUNT(DISTINCT product_id)
        AS total_products,

    COUNT(DISTINCT category)
        AS total_categories,

    COUNT(DISTINCT region)
        AS total_regions,

    SUM(quantity)
        AS total_quantity_sold,

    ROUND(SUM(gross_revenue), 2)
        AS total_gross_revenue,

    ROUND(SUM(discount_amount), 2)
        AS total_known_discount,

    ROUND(SUM(net_revenue), 2)
        AS total_known_net_revenue,

    ROUND(SUM(total_cost), 2)
        AS total_product_cost,

    ROUND(
        SUM(
            CASE
                WHEN discount IS NOT NULL
                    THEN total_cost
                ELSE 0
            END
        ), 2
    ) AS known_discount_product_cost,

    ROUND(SUM(profit), 2)
        AS total_known_gross_profit,

    ROUND(
        SUM(profit) * 100.0 /
        NULLIF(SUM(net_revenue), 0),
        2
    ) AS overall_profit_margin_percent,

    ROUND(AVG(net_revenue), 2)
        AS average_order_value,

    SUM(CASE WHEN profit > 0
        THEN 1 ELSE 0 END)
        AS profitable_orders,

    SUM(CASE WHEN profit < 0
        THEN 1 ELSE 0 END)
        AS loss_making_orders,

    SUM(CASE WHEN profit = 0
        THEN 1 ELSE 0 END)
        AS break_even_orders,

    SUM(CASE WHEN profit IS NULL
        THEN 1 ELSE 0 END)
        AS unknown_profit_orders,

    ROUND(
        COUNT(discount) * 100.0 /
        NULLIF(COUNT(*), 0),
        2
    ) AS financial_data_coverage_percent

FROM retail_sales;