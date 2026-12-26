USE sales_analytics;

-- 1. Record count validation
SELECT COUNT(*) AS total_records
FROM retail_sales;

-- 2. Unique order validation
SELECT
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) - COUNT(DISTINCT order_id)
        AS duplicate_orders
FROM retail_sales;

-- 3. Missing financial values
SELECT
    SUM(discount IS NULL) AS missing_discounts,
    SUM(discount_amount IS NULL) AS missing_discount_amount,
    SUM(net_revenue IS NULL) AS missing_net_revenue,
    SUM(profit IS NULL) AS missing_profit,
    SUM(profit_margin IS NULL) AS missing_profit_margin
FROM retail_sales;

-- 4. Invalid numerical values
SELECT
    SUM(quantity <= 0) AS invalid_quantity,
    SUM(unit_price <= 0) AS invalid_unit_price,
    SUM(cost_price <= 0) AS invalid_cost_price,
    SUM(discount < 0 OR discount > 1) AS invalid_discount,
    SUM(cost_price > unit_price) AS invalid_cost
FROM retail_sales;

-- 5. Missing discount flag validation
SELECT COUNT(*) AS flag_mismatches
FROM retail_sales
WHERE discount_missing_flag <> (discount IS NULL);

-- 6. Date range validation
SELECT
    MIN(order_date) AS earliest_order,
    MAX(order_date) AS latest_order,
    COUNT(DISTINCT year) AS total_years,
    COUNT(DISTINCT `year_month`) AS total_months
FROM retail_sales;

-- 7. Customer and product validation
SELECT
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT product_id) AS total_products,
    COUNT(DISTINCT category) AS total_categories,
    COUNT(DISTINCT region) AS total_regions
FROM retail_sales;

-- 8. Profit classification
SELECT
    SUM(profit > 0) AS profitable_orders,
    SUM(profit < 0) AS loss_making_orders,
    SUM(profit = 0) AS break_even_orders,
    SUM(profit IS NULL) AS unknown_profit_orders
FROM retail_sales;

-- 9. Financial formula validation
SELECT
    SUM(gross_revenue <> quantity * unit_price)
        AS gross_revenue_mismatches,
    SUM(total_cost <> quantity * cost_price)
        AS total_cost_mismatches,
    SUM(net_revenue <> gross_revenue - discount_amount)
        AS net_revenue_mismatches,
    SUM(profit <> net_revenue - total_cost)
        AS profit_mismatches
FROM retail_sales;