USE sales_analytics;

CREATE INDEX idx_order_date
ON retail_sales (order_date);

CREATE INDEX idx_customer_id
ON retail_sales (customer_id);

CREATE INDEX idx_product_id
ON retail_sales (product_id);

CREATE INDEX idx_category
ON retail_sales (category);

CREATE INDEX idx_region
ON retail_sales (region);

CREATE INDEX idx_region_date
ON retail_sales (region, order_date);