USE sales_analytics;

CREATE TABLE IF NOT EXISTS retail_sales (

    -- Order information
    order_id VARCHAR(15) PRIMARY KEY,
    order_date DATE NOT NULL,

    -- Customer information
    customer_id VARCHAR(15) NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    segment VARCHAR(30) NOT NULL,

    -- Location information
    region VARCHAR(20) NOT NULL,
    state VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,

    -- Product information
    product_id VARCHAR(15) NOT NULL,
    product_name VARCHAR(150) NOT NULL,
    category VARCHAR(50) NOT NULL,
    sub_category VARCHAR(50) NOT NULL,

    -- Transaction information
    quantity INT NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,
    discount DECIMAL(5,4) NULL,
    cost_price DECIMAL(12,2) NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    sales_channel VARCHAR(30) NOT NULL,
    discount_missing_flag TINYINT NOT NULL,

    -- Financial metrics
    gross_revenue DECIMAL(14,2) NOT NULL,
    discount_amount DECIMAL(14,2) NULL,
    net_revenue DECIMAL(14,2) NULL,
    total_cost DECIMAL(14,2) NOT NULL,
    profit DECIMAL(14,2) NULL,
    profit_margin DECIMAL(8,2) NULL,

    -- Date features
    year SMALLINT NOT NULL,
    month TINYINT NOT NULL,
    month_name VARCHAR(15) NOT NULL,
    quarter CHAR(2) NOT NULL,
    `year_month` CHAR(7) NOT NULL,
    day_name VARCHAR(15) NOT NULL,

    -- Data quality constraints
    CHECK (quantity > 0),
    CHECK (unit_price > 0),
    CHECK (cost_price > 0),
    CHECK (discount BETWEEN 0 AND 1),
    CHECK (discount_missing_flag IN (0, 1)),
    CHECK (month BETWEEN 1 AND 12),
    CHECK (quarter IN ('Q1', 'Q2', 'Q3', 'Q4')),
    CHECK (cost_price <= unit_price),
    CHECK (
        (discount IS NULL AND discount_missing_flag = 1)
        OR
        (discount IS NOT NULL AND discount_missing_flag = 0)
    )

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;