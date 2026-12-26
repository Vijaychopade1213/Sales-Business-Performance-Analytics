USE sales_analytics;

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

FROM rfm_segments

ORDER BY
    total_rfm_score DESC,
    monetary DESC,
    customer_id;