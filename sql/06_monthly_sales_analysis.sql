USE sales_analytics;

SELECT
    year AS sales_year,

    month AS sales_month,

    month_name,

    `year_month` AS sales_period,

    COUNT(DISTINCT order_id)
        AS total_orders,

    COUNT(DISTINCT customer_id)
        AS total_customers,

    SUM(quantity)
        AS total_quantity_sold,

    ROUND(SUM(gross_revenue), 2)
        AS gross_revenue,

    ROUND(SUM(discount_amount), 2)
        AS known_discount_amount,

    ROUND(SUM(net_revenue), 2)
        AS known_net_revenue,

    ROUND(SUM(profit), 2)
        AS known_gross_profit,

    ROUND(
        SUM(profit) * 100.0 /
        NULLIF(SUM(net_revenue), 0),
        2
    ) AS profit_margin_percent,

    ROUND(AVG(net_revenue), 2)
        AS average_order_value,

    ROUND(
        COUNT(discount) * 100.0 /
        NULLIF(COUNT(*), 0),
        2
    ) AS financial_coverage_percent

FROM retail_sales

GROUP BY
    year,
    month,
    month_name,
    `year_month`

ORDER BY
    year ASC,
    month ASC;