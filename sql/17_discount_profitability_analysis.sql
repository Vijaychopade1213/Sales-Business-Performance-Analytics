USE sales_analytics;

-- Discount Data Understanding

SELECT
    COUNT(*) AS total_orders,

    COUNT(discount) AS known_discount_orders,

    SUM(discount_missing_flag)
        AS missing_discount_orders,

    ROUND(MIN(discount) * 100, 2)
        AS minimum_discount_percent,

    ROUND(MAX(discount) * 100, 2)
        AS maximum_discount_percent,

    ROUND(AVG(discount) * 100, 2)
        AS average_discount_percent,

    SUM(
        CASE
            WHEN discount = 0 THEN 1
            ELSE 0
        END
    ) AS zero_discount_orders,

    SUM(
        CASE
            WHEN discount > 0 THEN 1
            ELSE 0
        END
    ) AS discounted_orders,

    SUM(
        CASE
            WHEN profit > 0 THEN 1
            ELSE 0
        END
    ) AS profitable_orders,

    SUM(
        CASE
            WHEN profit < 0 THEN 1
            ELSE 0
        END
    ) AS loss_making_orders,

    SUM(
        CASE
            WHEN profit = 0 THEN 1
            ELSE 0
        END
    ) AS break_even_orders,

    SUM(
        CASE
            WHEN profit IS NULL THEN 1
            ELSE 0
        END
    ) AS unknown_profit_orders

FROM retail_sales;

-- Discount Range Classification

WITH discount_classification AS (

    SELECT
        order_id,
        discount,
        profit,

        CASE

            WHEN discount IS NULL
                THEN 'Unknown Discount'

            WHEN discount = 0
                THEN 'No Discount'

            WHEN discount <= 0.05
                THEN 'Very Low Discount'

            WHEN discount <= 0.10
                THEN 'Low Discount'

            WHEN discount <= 0.15
                THEN 'Moderate Discount'

            WHEN discount <= 0.20
                THEN 'High Discount'

            WHEN discount <= 0.25
                THEN 'Very High Discount'

            WHEN discount <= 0.30
                THEN 'Maximum Discount'

            ELSE 'Out of Range'

        END AS discount_range

    FROM retail_sales

)

SELECT
    discount_range,

    COUNT(*) AS total_orders,

    ROUND(MIN(discount) * 100, 2)
        AS minimum_discount_percent,

    ROUND(MAX(discount) * 100, 2)
        AS maximum_discount_percent,

    ROUND(AVG(discount) * 100, 2)
        AS average_discount_percent,

    ROUND(
        COUNT(*) * 100.0 /
        NULLIF(SUM(COUNT(*)) OVER (), 0),
        2
    ) AS order_contribution_percent

FROM discount_classification

GROUP BY discount_range

ORDER BY
    CASE discount_range
        WHEN 'No Discount' THEN 1
        WHEN 'Very Low Discount' THEN 2
        WHEN 'Low Discount' THEN 3
        WHEN 'Moderate Discount' THEN 4
        WHEN 'High Discount' THEN 5
        WHEN 'Very High Discount' THEN 6
        WHEN 'Maximum Discount' THEN 7
        WHEN 'Unknown Discount' THEN 8
        ELSE 9
    END;



    -- Discount-wise Profitability Analysis

WITH discount_sales AS (

    SELECT
        discount,

        COUNT(*) AS total_orders,

        COUNT(discount) AS known_discount_orders,

        SUM(quantity) AS total_quantity_sold,

        SUM(gross_revenue) AS gross_revenue,

        SUM(discount_amount) AS total_discount,

        SUM(net_revenue) AS net_revenue,

        SUM(profit) AS gross_profit,

        AVG(net_revenue) AS average_order_value,

        SUM(
            CASE
                WHEN profit > 0 THEN 1
                ELSE 0
            END
        ) AS profitable_orders,

        SUM(
            CASE
                WHEN profit < 0 THEN 1
                ELSE 0
            END
        ) AS loss_making_orders,

        SUM(
            CASE
                WHEN profit = 0 THEN 1
                ELSE 0
            END
        ) AS break_even_orders,

        SUM(
            CASE
                WHEN profit IS NULL THEN 1
                ELSE 0
            END
        ) AS unknown_profit_orders

    FROM retail_sales

    GROUP BY discount

)

SELECT
    CASE
        WHEN discount IS NULL
            THEN 'Unknown Discount'
        ELSE CONCAT(
            ROUND(discount * 100, 0),
            '%'
        )
    END AS discount_percentage,

    total_orders,
    total_quantity_sold,

    ROUND(gross_revenue, 2)
        AS gross_revenue,

    ROUND(total_discount, 2)
        AS total_discount,

    ROUND(net_revenue, 2)
        AS known_net_revenue,

    ROUND(gross_profit, 2)
        AS known_gross_profit,

    ROUND(
        gross_profit * 100.0 /
        NULLIF(net_revenue, 0),
        2
    ) AS profit_margin_percent,

    ROUND(average_order_value, 2)
        AS average_order_value,

    profitable_orders,
    loss_making_orders,
    break_even_orders,
    unknown_profit_orders,

    ROUND(
        loss_making_orders * 100.0 /
        NULLIF(known_discount_orders, 0),
        2
    ) AS loss_rate_percent,

    ROUND(
        net_revenue * 100.0 /
        NULLIF(SUM(net_revenue) OVER (), 0),
        2
    ) AS revenue_contribution_percent,

    ROUND(
        gross_profit * 100.0 /
        NULLIF(SUM(gross_profit) OVER (), 0),
        2
    ) AS profit_contribution_percent

FROM discount_sales

ORDER BY
    discount IS NULL,
    discount ASC;


    -- Category-wise Discount and Profitability Analysis

WITH category_discount_sales AS (

    SELECT
        category,

        discount,

        COUNT(*) AS total_orders,

        COUNT(discount) AS known_discount_orders,

        SUM(gross_revenue) AS gross_revenue,

        SUM(discount_amount) AS total_discount,

        SUM(net_revenue) AS net_revenue,

        SUM(profit) AS gross_profit,

        SUM(
            CASE
                WHEN profit > 0 THEN 1
                ELSE 0
            END
        ) AS profitable_orders,

        SUM(
            CASE
                WHEN profit < 0 THEN 1
                ELSE 0
            END
        ) AS loss_making_orders,

        SUM(
            CASE
                WHEN profit IS NULL THEN 1
                ELSE 0
            END
        ) AS unknown_profit_orders

    FROM retail_sales

    GROUP BY category, discount

)

SELECT
    category,

    CASE
        WHEN discount IS NULL
            THEN 'Unknown Discount'
        ELSE CONCAT(
            ROUND(discount * 100, 0),
            '%'
        )
    END AS discount_percentage,

    total_orders,

    ROUND(gross_revenue, 2)
        AS gross_revenue,

    ROUND(total_discount, 2)
        AS total_discount,

    ROUND(net_revenue, 2)
        AS known_net_revenue,

    ROUND(gross_profit, 2)
        AS known_gross_profit,

    ROUND(
        gross_profit * 100.0 /
        NULLIF(net_revenue, 0),
        2
    ) AS profit_margin_percent,

    profitable_orders,

    loss_making_orders,

    unknown_profit_orders,

    ROUND(
        loss_making_orders * 100.0 /
        NULLIF(known_discount_orders, 0),
        2
    ) AS loss_rate_percent,

    CASE

        WHEN discount IS NULL
            THEN 'Insufficient Financial Data'

        WHEN gross_profit < 0
            THEN 'Loss-Making'

        WHEN gross_profit = 0
            THEN 'Break-Even'

        WHEN loss_making_orders > 0
            THEN 'Profitable with Loss-Making Orders'

        ELSE 'Fully Profitable'

    END AS profitability_status

FROM category_discount_sales

ORDER BY
    category,
    discount IS NULL,
    discount ASC;




    -- Loss-Making Order Analysis

WITH category_sales AS (

    SELECT
        category,

        COUNT(*) AS total_orders,

        COUNT(profit) AS known_profit_orders,

        SUM(
            CASE
                WHEN profit < 0 THEN 1
                ELSE 0
            END
        ) AS loss_making_orders,

        SUM(
            CASE
                WHEN profit < 0 THEN net_revenue
                ELSE 0
            END
        ) AS loss_order_revenue,

        SUM(
            CASE
                WHEN profit < 0 THEN total_cost
                ELSE 0
            END
        ) AS loss_order_cost,

        SUM(
            CASE
                WHEN profit < 0 THEN ABS(profit)
                ELSE 0
            END
        ) AS total_gross_loss,

        AVG(
            CASE
                WHEN profit < 0 THEN ABS(profit)
            END
        ) AS average_loss_per_order,

        MAX(
            CASE
                WHEN profit < 0 THEN ABS(profit)
            END
        ) AS maximum_single_order_loss,

        AVG(
            CASE
                WHEN profit < 0 THEN discount
            END
        ) AS average_loss_order_discount

    FROM retail_sales

    GROUP BY category

)

SELECT
    category,
    total_orders,
    known_profit_orders,
    loss_making_orders,

    ROUND(
        loss_making_orders * 100.0 /
        NULLIF(known_profit_orders, 0),
        2
    ) AS loss_rate_percent,

    ROUND(loss_order_revenue, 2)
        AS loss_order_revenue,

    ROUND(loss_order_cost, 2)
        AS loss_order_cost,

    ROUND(total_gross_loss, 2)
        AS total_gross_loss,

    ROUND(average_loss_per_order, 2)
        AS average_loss_per_order,

    ROUND(maximum_single_order_loss, 2)
        AS maximum_single_order_loss,

    ROUND(average_loss_order_discount * 100, 2)
        AS average_loss_order_discount_percent,

    ROUND(
        total_gross_loss * 100.0 /
        NULLIF(SUM(total_gross_loss) OVER (), 0),
        2
    ) AS loss_contribution_percent,

    DENSE_RANK() OVER (
        ORDER BY total_gross_loss DESC
    ) AS loss_rank

FROM category_sales

ORDER BY total_gross_loss DESC;


-- Final Discount and Profitability Validation

SELECT
    COUNT(*) AS total_orders,

    COUNT(discount) AS known_discount_orders,

    SUM(discount_missing_flag)
        AS missing_discount_orders,

    ROUND(SUM(gross_revenue), 2)
        AS total_gross_revenue,

    ROUND(SUM(discount_amount), 2)
        AS total_known_discount,

    ROUND(SUM(net_revenue), 2)
        AS total_known_net_revenue,

    ROUND(SUM(profit), 2)
        AS total_known_gross_profit,

    ROUND(
        SUM(profit) * 100.0 /
        NULLIF(SUM(net_revenue), 0),
        2
    ) AS overall_profit_margin,

    SUM(
        CASE WHEN profit > 0
            THEN 1 ELSE 0
        END
    ) AS profitable_orders,

    SUM(
        CASE WHEN profit < 0
            THEN 1 ELSE 0
        END
    ) AS loss_making_orders,

    SUM(
        CASE WHEN profit = 0
            THEN 1 ELSE 0
        END
    ) AS break_even_orders,

    SUM(
        CASE WHEN profit IS NULL
            THEN 1 ELSE 0
        END
    ) AS unknown_profit_orders,

    ROUND(
        SUM(
            CASE WHEN profit < 0
                THEN ABS(profit) ELSE 0
            END
        ), 2
    ) AS total_gross_loss,

    SUM(
        CASE WHEN discount < 0
               OR discount > 0.30
            THEN 1 ELSE 0
        END
    ) AS invalid_discount_orders,

    SUM(
        CASE WHEN discount <= 0.15
               AND profit < 0
            THEN 1 ELSE 0
        END
    ) AS losses_at_low_discount,

    SUM(
        CASE
            WHEN discount IS NOT NULL
             AND NOT (
                profit <=>
                ROUND(net_revenue - total_cost, 2)
             )
            THEN 1 ELSE 0
        END
    ) AS profit_calculation_mismatches,

    SUM(
        CASE
            WHEN discount IS NULL
             AND (
                profit IS NOT NULL
                OR net_revenue IS NOT NULL
                OR discount_amount IS NOT NULL
                OR profit_margin IS NOT NULL
             )
            THEN 1 ELSE 0
        END
    ) AS missing_discount_financial_mismatches

FROM retail_sales;