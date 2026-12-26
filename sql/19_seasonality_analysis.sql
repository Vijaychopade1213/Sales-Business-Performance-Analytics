USE sales_analytics;

-- Month-wise Seasonality Analysis

WITH monthly_sales AS (

    SELECT
        year,
        month,
        month_name,

        COUNT(*) AS total_orders,

        COUNT(discount) AS known_discount_orders,

        SUM(quantity) AS total_quantity,

        SUM(net_revenue) AS monthly_revenue,

        SUM(profit) AS monthly_profit

    FROM retail_sales

    GROUP BY
        year,
        month,
        month_name

),

seasonal_sales AS (

    SELECT
        month,
        month_name,

        COUNT(*) AS years_observed,

        SUM(total_orders) AS total_orders,

        SUM(known_discount_orders)
            AS known_discount_orders,

        SUM(total_quantity) AS total_quantity,

        SUM(monthly_revenue) AS total_revenue,

        SUM(monthly_profit) AS total_profit,

        AVG(monthly_revenue) AS average_monthly_revenue,

        AVG(monthly_profit) AS average_monthly_profit,

        AVG(total_orders) AS average_monthly_orders

    FROM monthly_sales

    GROUP BY
        month,
        month_name

)

SELECT
    month,
    month_name,
    years_observed,
    total_orders,
    total_quantity,

    ROUND(total_revenue, 2)
        AS total_known_revenue,

    ROUND(total_profit, 2)
        AS total_known_profit,

    ROUND(average_monthly_revenue, 2)
        AS average_monthly_revenue,

    ROUND(average_monthly_profit, 2)
        AS average_monthly_profit,

    ROUND(average_monthly_orders, 2)
        AS average_monthly_orders,

    ROUND(
        total_profit * 100.0 /
        NULLIF(total_revenue, 0),
        2
    ) AS profit_margin_percent,

    ROUND(
        total_revenue * 100.0 /
        NULLIF(SUM(total_revenue) OVER (), 0),
        2
    ) AS revenue_contribution_percent,

    ROUND(
        known_discount_orders * 100.0 /
        NULLIF(total_orders, 0),
        2
    ) AS financial_coverage_percent,

    DENSE_RANK() OVER (
        ORDER BY average_monthly_revenue DESC
    ) AS revenue_rank

FROM seasonal_sales

ORDER BY month;



-- Monthly Seasonal Index Calculation

WITH monthly_sales AS (

    SELECT
        year,
        month,
        month_name,

        SUM(net_revenue) AS monthly_revenue,

        SUM(profit) AS monthly_profit,

        COUNT(*) AS total_orders

    FROM retail_sales

    GROUP BY year, month, month_name

),

seasonal_average AS (

    SELECT
        month,
        month_name,

        COUNT(*) AS years_observed,

        AVG(monthly_revenue)
            AS average_monthly_revenue,

        AVG(monthly_profit)
            AS average_monthly_profit,

        AVG(total_orders)
            AS average_monthly_orders

    FROM monthly_sales

    GROUP BY month, month_name

),

seasonal_index AS (

    SELECT
        *,

        AVG(average_monthly_revenue) OVER ()
            AS overall_average_revenue,

        average_monthly_revenue * 100.0 /
        NULLIF(
            AVG(average_monthly_revenue) OVER (),
            0
        ) AS revenue_seasonal_index

    FROM seasonal_average

)

SELECT
    month,
    month_name,
    years_observed,

    ROUND(average_monthly_revenue, 2)
        AS average_monthly_revenue,

    ROUND(overall_average_revenue, 2)
        AS overall_average_revenue,

    ROUND(average_monthly_profit, 2)
        AS average_monthly_profit,

    ROUND(average_monthly_orders, 2)
        AS average_monthly_orders,

    ROUND(revenue_seasonal_index, 2)
        AS revenue_seasonal_index,

    ROUND(revenue_seasonal_index - 100, 2)
        AS deviation_from_average_percent,

    CASE
        WHEN revenue_seasonal_index >= 120
            THEN 'Peak Season'

        WHEN revenue_seasonal_index >= 100
            THEN 'Above Average Season'

        WHEN revenue_seasonal_index >= 80
            THEN 'Below Average Season'

        ELSE 'Low Season'

    END AS seasonal_status,

    DENSE_RANK() OVER (
        ORDER BY revenue_seasonal_index DESC
    ) AS seasonal_rank

FROM seasonal_index

ORDER BY month;


-- Quarterly Seasonality Analysis

WITH quarterly_sales AS (

    SELECT
        year,
        quarter,

        COUNT(*) AS total_orders,

        COUNT(discount) AS known_discount_orders,

        SUM(quantity) AS total_quantity,

        SUM(net_revenue) AS quarterly_revenue,

        SUM(profit) AS quarterly_profit

    FROM retail_sales

    GROUP BY year, quarter

),

quarterly_seasonality AS (

    SELECT
        quarter,

        COUNT(*) AS years_observed,

        SUM(total_orders) AS total_orders,

        SUM(known_discount_orders)
            AS known_discount_orders,

        SUM(total_quantity) AS total_quantity,

        SUM(quarterly_revenue) AS total_revenue,

        SUM(quarterly_profit) AS total_profit,

        AVG(quarterly_revenue)
            AS average_quarterly_revenue,

        AVG(quarterly_profit)
            AS average_quarterly_profit

    FROM quarterly_sales

    GROUP BY quarter

)

SELECT
    quarter,
    years_observed,
    total_orders,
    total_quantity,

    ROUND(total_revenue, 2)
        AS total_known_revenue,

    ROUND(total_profit, 2)
        AS total_known_profit,

    ROUND(average_quarterly_revenue, 2)
        AS average_quarterly_revenue,

    ROUND(average_quarterly_profit, 2)
        AS average_quarterly_profit,

    ROUND(
        total_profit * 100.0 /
        NULLIF(total_revenue, 0),
        2
    ) AS profit_margin_percent,

    ROUND(
        total_revenue * 100.0 /
        NULLIF(SUM(total_revenue) OVER (), 0),
        2
    ) AS revenue_contribution_percent,

    ROUND(
        average_quarterly_revenue * 100.0 /
        NULLIF(
            AVG(average_quarterly_revenue) OVER (),
            0
        ),
        2
    ) AS quarterly_seasonal_index,

    ROUND(
        known_discount_orders * 100.0 /
        NULLIF(total_orders, 0),
        2
    ) AS financial_coverage_percent,

    DENSE_RANK() OVER (
        ORDER BY average_quarterly_revenue DESC
    ) AS revenue_rank

FROM quarterly_seasonality

ORDER BY quarter;

-- Weekday Sales Performance Analysis

WITH weekday_sales AS (

    SELECT
        WEEKDAY(order_date) + 1 AS day_number,

        day_name,

        COUNT(DISTINCT order_date)
            AS observed_days,

        COUNT(*) AS total_orders,

        COUNT(discount) AS known_discount_orders,

        SUM(quantity) AS total_quantity,

        SUM(net_revenue) AS total_revenue,

        SUM(profit) AS total_profit

    FROM retail_sales

    GROUP BY
        WEEKDAY(order_date) + 1,
        day_name

)

SELECT
    day_number,
    day_name,

    CASE
        WHEN day_number IN (6, 7)
            THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,

    observed_days,
    total_orders,
    total_quantity,

    ROUND(total_revenue, 2)
        AS total_known_revenue,

    ROUND(total_profit, 2)
        AS total_known_profit,

    ROUND(
        total_revenue /
        NULLIF(observed_days, 0),
        2
    ) AS average_daily_revenue,

    ROUND(
        total_orders /
        NULLIF(observed_days, 0),
        2
    ) AS average_daily_orders,

    ROUND(
        total_profit * 100.0 /
        NULLIF(total_revenue, 0),
        2
    ) AS profit_margin_percent,

    ROUND(
        total_revenue * 100.0 /
        NULLIF(SUM(total_revenue) OVER (), 0),
        2
    ) AS revenue_contribution_percent,

    ROUND(
        known_discount_orders * 100.0 /
        NULLIF(total_orders, 0),
        2
    ) AS financial_coverage_percent,

    DENSE_RANK() OVER (
        ORDER BY
            total_revenue /
            NULLIF(observed_days, 0) DESC
    ) AS daily_revenue_rank

FROM weekday_sales

ORDER BY day_number;

-- Peak and Low Sales Periods Analysis

WITH monthly_sales AS (

    SELECT
        year,
        month,
        month_name,
        `year_month`,

        COUNT(*) AS total_orders,

        SUM(quantity) AS total_quantity,

        SUM(net_revenue) AS monthly_revenue,

        SUM(profit) AS monthly_profit,

        AVG(net_revenue) AS average_order_value

    FROM retail_sales

    GROUP BY
        year,
        month,
        month_name,
        `year_month`

),

ranked_months AS (

    SELECT
        *,

        ROW_NUMBER() OVER (
            ORDER BY monthly_revenue DESC,
                     year, month
        ) AS highest_revenue_rank,

        ROW_NUMBER() OVER (
            ORDER BY monthly_revenue ASC,
                     year, month
        ) AS lowest_revenue_rank

    FROM monthly_sales

)

SELECT
    year,
    month_name,
    `year_month`,
    total_orders,
    total_quantity,

    ROUND(monthly_revenue, 2)
        AS monthly_known_revenue,

    ROUND(monthly_profit, 2)
        AS monthly_known_profit,

    ROUND(average_order_value, 2)
        AS average_order_value,

    ROUND(
        monthly_profit * 100.0 /
        NULLIF(monthly_revenue, 0),
        2
    ) AS profit_margin_percent,

    highest_revenue_rank,

    lowest_revenue_rank,

    CASE
        WHEN highest_revenue_rank <= 5
            THEN 'Top 5 Sales Period'

        WHEN lowest_revenue_rank <= 5
            THEN 'Bottom 5 Sales Period'

        ELSE 'Regular Sales Period'

    END AS performance_status

FROM ranked_months

WHERE highest_revenue_rank <= 5
   OR lowest_revenue_rank <= 5

ORDER BY monthly_revenue DESC;


-- Final Seasonality Analysis Validation

WITH monthly_sales AS (

    SELECT
        year,
        month,

        COUNT(*) AS total_orders,

        SUM(quantity) AS total_quantity,

        SUM(net_revenue) AS monthly_revenue,

        SUM(profit) AS monthly_profit

    FROM retail_sales

    GROUP BY year, month

),

seasonal_average AS (

    SELECT
        month,

        COUNT(*) AS years_observed,

        AVG(monthly_revenue)
            AS average_monthly_revenue

    FROM monthly_sales

    GROUP BY month

),

seasonal_index AS (

    SELECT
        *,

        average_monthly_revenue * 100.0 /
        NULLIF(
            AVG(average_monthly_revenue) OVER (),
            0
        ) AS revenue_seasonal_index

    FROM seasonal_average

)

SELECT

    (SELECT COUNT(*)
     FROM monthly_sales)
        AS total_monthly_records,

    (SELECT COUNT(DISTINCT year)
     FROM monthly_sales)
        AS total_years,

    (SELECT COUNT(*)
     FROM seasonal_index)
        AS seasonal_months,

    (SELECT COUNT(DISTINCT quarter)
     FROM retail_sales)
        AS total_quarters,

    (SELECT COUNT(DISTINCT day_name)
     FROM retail_sales)
        AS total_weekdays,

    (SELECT COUNT(DISTINCT order_date)
     FROM retail_sales)
        AS observed_sales_days,

    (SELECT SUM(total_orders)
     FROM monthly_sales)
        AS total_orders,

    (SELECT SUM(total_quantity)
     FROM monthly_sales)
        AS total_quantity,

    (SELECT ROUND(SUM(monthly_revenue), 2)
     FROM monthly_sales)
        AS total_known_revenue,

    (SELECT ROUND(SUM(monthly_profit), 2)
     FROM monthly_sales)
        AS total_known_profit,

    (SELECT ROUND(AVG(monthly_revenue), 2)
     FROM monthly_sales)
        AS overall_average_monthly_revenue,

    (SELECT ROUND(AVG(revenue_seasonal_index), 2)
     FROM seasonal_index)
        AS average_seasonal_index,

    (SELECT ROUND(SUM(revenue_seasonal_index), 2)
     FROM seasonal_index)
        AS total_seasonal_index,

    (SELECT COUNT(*)
     FROM seasonal_index
     WHERE revenue_seasonal_index >= 120)
        AS peak_season_months,

    (SELECT COUNT(*)
     FROM seasonal_index
     WHERE revenue_seasonal_index < 100)
        AS below_average_months,

    (SELECT COUNT(*)
     FROM seasonal_index
     WHERE years_observed <> 3)
        AS incomplete_seasonal_months,

    (SELECT ROUND(MAX(monthly_revenue), 2)
     FROM monthly_sales)
        AS highest_monthly_revenue,

    (SELECT ROUND(MIN(monthly_revenue), 2)
     FROM monthly_sales)
        AS lowest_monthly_revenue;