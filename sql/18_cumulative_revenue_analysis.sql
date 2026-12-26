USE sales_analytics;

-- Monthly Cumulative Revenue and Profit Analysis

WITH monthly_sales AS (

    SELECT
        year,
        month,
        month_name,
        `year_month`,

        COUNT(*) AS total_orders,

        COUNT(discount) AS known_discount_orders,

        SUM(net_revenue) AS monthly_revenue,

        SUM(profit) AS monthly_profit

    FROM retail_sales

    GROUP BY
        year,
        month,
        month_name,
        `year_month`

),

cumulative_sales AS (

    SELECT
        *,

        SUM(monthly_revenue) OVER (
            ORDER BY year, month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue,

        SUM(monthly_profit) OVER (
            ORDER BY year, month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_profit,

        SUM(total_orders) OVER (
            ORDER BY year, month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_orders

    FROM monthly_sales

)

SELECT
    year,
    month,
    month_name,
    `year_month`,

    total_orders,

    ROUND(monthly_revenue, 2)
        AS monthly_known_revenue,

    ROUND(monthly_profit, 2)
        AS monthly_known_profit,

    ROUND(cumulative_revenue, 2)
        AS cumulative_known_revenue,

    ROUND(cumulative_profit, 2)
        AS cumulative_known_profit,

    cumulative_orders,

    ROUND(
        cumulative_profit * 100.0 /
        NULLIF(cumulative_revenue, 0),
        2
    ) AS cumulative_profit_margin,

    ROUND(
        known_discount_orders * 100.0 /
        NULLIF(total_orders, 0),
        2
    ) AS financial_coverage_percent

FROM cumulative_sales

ORDER BY year, month;


-- Year-to-Date Revenue and Profit Analysis

WITH monthly_sales AS (

    SELECT
        year,
        month,
        month_name,
        `year_month`,

        COUNT(*) AS total_orders,

        SUM(net_revenue) AS monthly_revenue,

        SUM(profit) AS monthly_profit

    FROM retail_sales

    GROUP BY
        year,
        month,
        month_name,
        `year_month`

),

ytd_sales AS (

    SELECT
        *,

        SUM(monthly_revenue) OVER (
            PARTITION BY year
            ORDER BY month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS ytd_revenue,

        SUM(monthly_profit) OVER (
            PARTITION BY year
            ORDER BY month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS ytd_profit,

        SUM(total_orders) OVER (
            PARTITION BY year
            ORDER BY month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS ytd_orders

    FROM monthly_sales

)

SELECT
    year,
    month,
    month_name,
    `year_month`,

    total_orders,

    ROUND(monthly_revenue, 2)
        AS monthly_known_revenue,

    ROUND(monthly_profit, 2)
        AS monthly_known_profit,

    ROUND(ytd_revenue, 2)
        AS ytd_known_revenue,

    ROUND(ytd_profit, 2)
        AS ytd_known_profit,

    ytd_orders,

    ROUND(
        ytd_profit * 100.0 /
        NULLIF(ytd_revenue, 0),
        2
    ) AS ytd_profit_margin

FROM ytd_sales

ORDER BY year, month;





-- 3-Month Rolling Average Analysis

WITH monthly_sales AS (

    SELECT
        year,
        month,
        month_name,
        `year_month`,

        COUNT(*) AS total_orders,

        SUM(net_revenue) AS monthly_revenue,

        SUM(profit) AS monthly_profit

    FROM retail_sales

    GROUP BY
        year,
        month,
        month_name,
        `year_month`

),

rolling_sales AS (

    SELECT
        *,

        COUNT(*) OVER (
            ORDER BY year, month
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ) AS window_months,

        AVG(monthly_revenue) OVER (
            ORDER BY year, month
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ) AS rolling_avg_revenue,

        AVG(monthly_profit) OVER (
            ORDER BY year, month
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ) AS rolling_avg_profit,

        AVG(total_orders) OVER (
            ORDER BY year, month
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ) AS rolling_avg_orders

    FROM monthly_sales

)

SELECT
    year,
    month,
    month_name,
    `year_month`,

    total_orders,

    ROUND(monthly_revenue, 2)
        AS monthly_known_revenue,

    ROUND(monthly_profit, 2)
        AS monthly_known_profit,

    window_months,

    CASE
        WHEN window_months = 3
        THEN ROUND(rolling_avg_revenue, 2)
    END AS rolling_3_month_avg_revenue,

    CASE
        WHEN window_months = 3
        THEN ROUND(rolling_avg_profit, 2)
    END AS rolling_3_month_avg_profit,

    CASE
        WHEN window_months = 3
        THEN ROUND(rolling_avg_orders, 2)
    END AS rolling_3_month_avg_orders,

    CASE
        WHEN window_months = 3
        THEN ROUND(
            (monthly_revenue - rolling_avg_revenue)
            * 100.0 /
            NULLIF(rolling_avg_revenue, 0),
            2
        )
    END AS revenue_vs_rolling_avg_percent,

    CASE
        WHEN window_months < 3
            THEN 'Insufficient History'

        WHEN monthly_revenue > rolling_avg_revenue
            THEN 'Above Rolling Average'

        WHEN monthly_revenue < rolling_avg_revenue
            THEN 'Below Rolling Average'

        ELSE 'Equal to Rolling Average'

    END AS revenue_performance_status

FROM rolling_sales

ORDER BY year, month;




-- Final Cumulative, YTD and Rolling Average Validation

WITH monthly_sales AS (

    SELECT
        year,
        month,

        COUNT(*) AS total_orders,

        SUM(net_revenue) AS monthly_revenue,

        SUM(profit) AS monthly_profit

    FROM retail_sales

    GROUP BY year, month

),

window_validation AS (

    SELECT
        *,

        SUM(monthly_revenue) OVER (
            ORDER BY year, month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue,

        SUM(monthly_profit) OVER (
            ORDER BY year, month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_profit,

        SUM(total_orders) OVER (
            ORDER BY year, month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_orders,

        SUM(monthly_revenue) OVER (
            PARTITION BY year
            ORDER BY month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS ytd_revenue,

        SUM(monthly_profit) OVER (
            PARTITION BY year
            ORDER BY month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS ytd_profit,

        COUNT(*) OVER (
            ORDER BY year, month
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ) AS window_months,

        AVG(monthly_revenue) OVER (
            ORDER BY year, month
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ) AS rolling_avg_revenue,

        AVG(monthly_profit) OVER (
            ORDER BY year, month
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ) AS rolling_avg_profit,

        AVG(total_orders) OVER (
            ORDER BY year, month
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ) AS rolling_avg_orders

    FROM monthly_sales

)

SELECT
    COUNT(*) AS total_months,

    COUNT(DISTINCT year) AS total_years,

    SUM(total_orders) AS total_orders,

    ROUND(SUM(monthly_revenue), 2)
        AS total_known_revenue,

    ROUND(SUM(monthly_profit), 2)
        AS total_known_profit,

    ROUND(MAX(
        CASE WHEN year = 2025 AND month = 12
            THEN cumulative_revenue
        END
    ), 2) AS final_cumulative_revenue,

    ROUND(MAX(
        CASE WHEN year = 2025 AND month = 12
            THEN cumulative_profit
        END
    ), 2) AS final_cumulative_profit,

    MAX(
        CASE WHEN year = 2025 AND month = 12
            THEN cumulative_orders
        END
    ) AS final_cumulative_orders,

    ROUND(SUM(
        CASE WHEN month = 12
            THEN ytd_revenue ELSE 0
        END
    ), 2) AS total_year_end_ytd_revenue,

    ROUND(SUM(
        CASE WHEN month = 12
            THEN ytd_profit ELSE 0
        END
    ), 2) AS total_year_end_ytd_profit,

    SUM(
        CASE WHEN month = 1
             AND NOT (
                 ytd_revenue <=> monthly_revenue
             )
            THEN 1 ELSE 0
        END
    ) AS ytd_reset_mismatches,

    SUM(
        CASE WHEN window_months < 3
            THEN 1 ELSE 0
        END
    ) AS incomplete_rolling_windows,

    SUM(
        CASE WHEN window_months = 3
            THEN 1 ELSE 0
        END
    ) AS complete_rolling_windows,

    ROUND(MAX(
        CASE WHEN year = 2025 AND month = 12
            THEN rolling_avg_revenue
        END
    ), 2) AS final_rolling_avg_revenue,

    ROUND(MAX(
        CASE WHEN year = 2025 AND month = 12
            THEN rolling_avg_profit
        END
    ), 2) AS final_rolling_avg_profit,

    ROUND(MAX(
        CASE WHEN year = 2025 AND month = 12
            THEN rolling_avg_orders
        END
    ), 2) AS final_rolling_avg_orders

FROM window_validation;