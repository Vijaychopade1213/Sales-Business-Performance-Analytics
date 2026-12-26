USE sales_analytics;

CREATE OR REPLACE VIEW vw_customer_rfm AS

WITH reference_date AS (

    SELECT
        DATE_ADD(
            MAX(order_date),
            INTERVAL 1 DAY
        ) AS analysis_date

    FROM retail_sales

),

customer_rfm AS (

    SELECT
        customer_id,
        customer_name,

        MAX(order_date) AS last_purchase_date,

        DATEDIFF(
            (SELECT analysis_date
             FROM reference_date),
            MAX(order_date)
        ) AS recency,

        COUNT(*) AS frequency,

        SUM(net_revenue) AS monetary,

        SUM(profit) AS gross_profit,

        COUNT(discount) AS known_discount_orders

    FROM retail_sales

    GROUP BY customer_id, customer_name

),

rfm_scores AS (

    SELECT
        *,

        NTILE(5) OVER (
            ORDER BY recency DESC, customer_id
        ) AS r_score,

        NTILE(5) OVER (
            ORDER BY frequency ASC, customer_id
        ) AS f_score,

        CASE
            WHEN monetary IS NOT NULL THEN
                NTILE(5) OVER (
                    ORDER BY monetary ASC, customer_id
                )
        END AS m_score

    FROM customer_rfm

),

rfm_segments AS (

    SELECT
        *,

        CONCAT(
            r_score,
            f_score,
            m_score
        ) AS rfm_code,

        r_score + f_score + m_score
            AS total_rfm_score,

        CASE

            WHEN m_score IS NULL
                THEN 'Insufficient Financial Data'

            WHEN r_score >= 4
                AND f_score >= 4
                AND m_score >= 4
                THEN 'Champions'

            WHEN f_score >= 4
                AND r_score >= 3
                THEN 'Loyal Customers'

            WHEN m_score >= 4
                AND r_score >= 3
                THEN 'High-Value Customers'

            WHEN r_score >= 4
                AND f_score <= 2
                THEN 'Recent Low-Frequency Customers'

            WHEN r_score <= 2
                AND (f_score >= 4 OR m_score >= 4)
                THEN 'At-Risk Customers'

            WHEN r_score <= 2
                AND f_score <= 2
                AND m_score <= 2
                THEN 'Hibernating Customers'

            WHEN r_score >= 3
                AND f_score >= 3
                THEN 'Potential Loyalists'

            ELSE 'Regular Customers'

        END AS customer_segment

    FROM rfm_scores

)

SELECT
    customer_id,
    customer_name,
    last_purchase_date,
    recency,
    frequency,

    ROUND(monetary, 2) AS monetary,

    ROUND(gross_profit, 2) AS gross_profit,

    ROUND(
        known_discount_orders * 100.0 /
        NULLIF(frequency, 0),
        2
    ) AS financial_coverage_percent,

    r_score,
    f_score,
    m_score,
    rfm_code,
    total_rfm_score,
    customer_segment

FROM rfm_segments;

-- RFM Segment Summary Report

WITH segment_summary AS (

    SELECT
        customer_segment,

        COUNT(*) AS total_customers,

        SUM(frequency) AS total_orders,

        AVG(recency) AS average_recency,

        AVG(frequency) AS average_frequency,

        AVG(monetary) AS average_monetary,

        SUM(monetary) AS total_revenue,

        SUM(gross_profit) AS total_profit,

        AVG(total_rfm_score) AS average_rfm_score

    FROM vw_customer_rfm

    GROUP BY customer_segment

)

SELECT
    customer_segment,
    total_customers,
    total_orders,

    ROUND(
        total_customers * 100.0 /
        NULLIF(SUM(total_customers) OVER (), 0),
        2
    ) AS customer_contribution_percent,

    ROUND(average_recency, 2)
        AS average_recency_days,

    ROUND(average_frequency, 2)
        AS average_orders_per_customer,

    ROUND(average_monetary, 2)
        AS average_customer_revenue,

    ROUND(total_revenue, 2)
        AS known_net_revenue,

    ROUND(total_profit, 2)
        AS known_gross_profit,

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

    ROUND(average_rfm_score, 2)
        AS average_rfm_score

FROM segment_summary

ORDER BY total_revenue DESC;





-- RFM Segment Validation

SELECT
    COUNT(*) AS total_customers,

    COUNT(DISTINCT customer_id)
        AS unique_customers,

    COUNT(DISTINCT customer_segment)
        AS total_segments,

    SUM(frequency) AS total_orders,

    ROUND(SUM(monetary), 2)
        AS total_known_revenue,

    ROUND(SUM(gross_profit), 2)
        AS total_known_profit,

    MIN(recency) AS minimum_recency,

    MAX(recency) AS maximum_recency,

    MIN(total_rfm_score)
        AS minimum_rfm_score,

    MAX(total_rfm_score)
        AS maximum_rfm_score,

    SUM(
        CASE
            WHEN r_score NOT BETWEEN 1 AND 5
            OR f_score NOT BETWEEN 1 AND 5
            OR m_score NOT BETWEEN 1 AND 5
            OR r_score IS NULL
            OR f_score IS NULL
            OR (
                monetary IS NOT NULL
                AND m_score IS NULL
            )
            THEN 1
            ELSE 0
        END
    ) AS invalid_score_count,

    SUM(
        CASE
            WHEN customer_segment IS NULL
            THEN 1
            ELSE 0
        END
    ) AS missing_segments,

    SUM(
        CASE
            WHEN monetary IS NULL
            THEN 1
            ELSE 0
        END
    ) AS customers_without_financial_data

FROM vw_customer_rfm;