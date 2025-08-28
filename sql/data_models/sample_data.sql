-- Sample Data for Marketing Analytics Project
-- This data demonstrates the capabilities of the SQL analytics queries

-- Insert sample customers (cohorts from different months)
INSERT INTO customers (email, first_name, last_name, registration_date, first_purchase_date, customer_segment, total_revenue) VALUES
('john.doe@email.com', 'John', 'Doe', '2024-01-15', '2024-01-20', 'Premium', 1250.00),
('jane.smith@email.com', 'Jane', 'Smith', '2024-01-18', '2024-01-25', 'Standard', 890.00),
('mike.johnson@email.com', 'Mike', 'Johnson', '2024-01-22', '2024-01-28', 'Premium', 2100.00),
('sarah.wilson@email.com', 'Sarah', 'Wilson', '2024-02-05', '2024-02-10', 'Standard', 650.00),
('david.brown@email.com', 'David', 'Brown', '2024-02-12', '2024-02-18', 'Premium', 1800.00),
('emma.davis@email.com', 'Emma', 'Davis', '2024-02-20', '2024-02-25', 'Standard', 720.00),
('alex.garcia@email.com', 'Alex', 'Garcia', '2024-03-01', '2024-03-05', 'Premium', 1950.00),
('lisa.martinez@email.com', 'Lisa', 'Martinez', '2024-03-08', '2024-03-12', 'Standard', 580.00),
('tom.anderson@email.com', 'Tom', 'Anderson', '2024-03-15', '2024-03-20', 'Premium', 2200.00),
('anna.taylor@email.com', 'Anna', 'Taylor', '2024-03-22', '2024-03-28', 'Standard', 810.00);

-- Insert sample purchases for LTV calculation
INSERT INTO customer_purchases (customer_id, purchase_date, amount, product_category, payment_method) VALUES
(1, '2024-01-20 10:30:00', 250.00, 'Electronics', 'Credit Card'),
(1, '2024-02-15 14:20:00', 500.00, 'Clothing', 'Credit Card'),
(1, '2024-03-10 16:45:00', 500.00, 'Home & Garden', 'PayPal'),
(2, '2024-01-25 11:15:00', 150.00, 'Books', 'Credit Card'),
(2, '2024-02-20 13:30:00', 300.00, 'Electronics', 'Credit Card'),
(2, '2024-03-15 15:20:00', 440.00, 'Clothing', 'PayPal'),
(3, '2024-01-28 09:45:00', 800.00, 'Electronics', 'Credit Card'),
(3, '2024-02-25 12:10:00', 700.00, 'Home & Garden', 'Credit Card'),
(3, '2024-03-20 14:30:00', 600.00, 'Clothing', 'PayPal'),
(4, '2024-02-10 10:20:00', 200.00, 'Books', 'Credit Card'),
(4, '2024-03-05 11:45:00', 450.00, 'Electronics', 'Credit Card'),
(5, '2024-02-18 13:15:00', 900.00, 'Electronics', 'Credit Card'),
(5, '2024-03-12 15:40:00', 900.00, 'Home & Garden', 'PayPal'),
(6, '2024-02-25 16:20:00', 320.00, 'Clothing', 'Credit Card'),
(6, '2024-03-18 17:30:00', 400.00, 'Books', 'PayPal'),
(7, '2024-03-05 08:30:00', 1200.00, 'Electronics', 'Credit Card'),
(7, '2024-03-25 10:15:00', 750.00, 'Clothing', 'PayPal'),
(8, '2024-03-12 12:45:00', 280.00, 'Books', 'Credit Card'),
(8, '2024-03-28 14:20:00', 300.00, 'Electronics', 'Credit Card'),
(9, '2024-03-20 09:20:00', 1500.00, 'Electronics', 'Credit Card'),
(9, '2024-03-30 11:30:00', 700.00, 'Home & Garden', 'PayPal'),
(10, '2024-03-28 13:10:00', 410.00, 'Clothing', 'Credit Card'),
(10, '2024-04-05 15:45:00', 400.00, 'Books', 'PayPal');

-- Insert sample marketing touches for attribution modeling
INSERT INTO marketing_touches (customer_id, channel, campaign_name, touch_date, touch_type, conversion, conversion_value, position_in_journey) VALUES
(1, 'Google Ads', 'Q1 Electronics Campaign', '2024-01-15 08:00:00', 'Paid Search', FALSE, 0.00, 1),
(1, 'Facebook', 'Q1 Electronics Campaign', '2024-01-18 14:30:00', 'Social Media', FALSE, 0.00, 2),
(1, 'Email', 'Welcome Series', '2024-01-19 10:00:00', 'Email Marketing', TRUE, 250.00, 3),
(2, 'Google Ads', 'Q1 Electronics Campaign', '2024-01-18 09:15:00', 'Paid Search', FALSE, 0.00, 1),
(2, 'Email', 'Welcome Series', '2024-01-24 11:00:00', 'Email Marketing', TRUE, 150.00, 2),
(3, 'Facebook', 'Q1 Electronics Campaign', '2024-01-20 16:45:00', 'Social Media', FALSE, 0.00, 1),
(3, 'Google Ads', 'Q1 Electronics Campaign', '2024-01-25 12:20:00', 'Paid Search', FALSE, 0.00, 2),
(3, 'Email', 'Welcome Series', '2024-01-27 14:00:00', 'Email Marketing', TRUE, 800.00, 3),
(4, 'Google Ads', 'Q1 Electronics Campaign', '2024-02-03 10:30:00', 'Paid Search', FALSE, 0.00, 1),
(4, 'Facebook', 'Q1 Electronics Campaign', '2024-02-07 15:20:00', 'Social Media', FALSE, 0.00, 2),
(4, 'Email', 'Welcome Series', '2024-02-09 09:00:00', 'Email Marketing', TRUE, 200.00, 3),
(5, 'Facebook', 'Q1 Electronics Campaign', '2024-02-10 11:45:00', 'Social Media', FALSE, 0.00, 1),
(5, 'Google Ads', 'Q1 Electronics Campaign', '2024-02-15 13:30:00', 'Paid Search', FALSE, 0.00, 2),
(5, 'Email', 'Welcome Series', '2024-02-17 16:00:00', 'Email Marketing', TRUE, 900.00, 3),
(6, 'Google Ads', 'Q1 Electronics Campaign', '2024-02-18 08:20:00', 'Paid Search', FALSE, 0.00, 1),
(6, 'Email', 'Welcome Series', '2024-02-24 10:15:00', 'Email Marketing', TRUE, 320.00, 2),
(7, 'Facebook', 'Q1 Electronics Campaign', '2024-03-01 12:40:00', 'Social Media', FALSE, 0.00, 1),
(7, 'Google Ads', 'Q1 Electronics Campaign', '2024-03-03 14:25:00', 'Paid Search', FALSE, 0.00, 2),
(7, 'Email', 'Welcome Series', '2024-03-04 09:30:00', 'Email Marketing', TRUE, 1200.00, 3),
(8, 'Google Ads', 'Q1 Electronics Campaign', '2024-03-08 11:10:00', 'Paid Search', FALSE, 0.00, 1),
(8, 'Email', 'Welcome Series', '2024-03-11 13:45:00', 'Email Marketing', TRUE, 280.00, 2),
(9, 'Facebook', 'Q1 Electronics Campaign', '2024-03-15 15:20:00', 'Social Media', FALSE, 0.00, 1),
(9, 'Google Ads', 'Q1 Electronics Campaign', '2024-03-18 17:30:00', 'Paid Search', FALSE, 0.00, 2),
(9, 'Email', 'Welcome Series', '2024-03-19 10:00:00', 'Email Marketing', TRUE, 1500.00, 3),
(10, 'Google Ads', 'Q1 Electronics Campaign', '2024-03-22 08:45:00', 'Paid Search', FALSE, 0.00, 1),
(10, 'Email', 'Welcome Series', '2024-03-27 12:30:00', 'Email Marketing', TRUE, 410.00, 2);

-- Insert sample funnel events for conversion funnel analysis
INSERT INTO funnel_events (customer_id, event_type, event_date, session_id, page_url, time_spent_seconds) VALUES
(1, 'Page View', '2024-01-15 08:00:00', 'sess_001', '/homepage', 45),
(1, 'Product View', '2024-01-15 08:02:00', 'sess_001', '/product/electronics/laptop', 120),
(1, 'Add to Cart', '2024-01-15 08:05:00', 'sess_001', '/cart', 30),
(1, 'Checkout Start', '2024-01-15 08:06:00', 'sess_001', '/checkout', 60),
(1, 'Purchase Complete', '2024-01-15 08:08:00', 'sess_001', '/confirmation', 15),
(2, 'Page View', '2024-01-18 09:15:00', 'sess_002', '/homepage', 30),
(2, 'Product View', '2024-01-18 09:16:00', 'sess_002', '/product/books/novel', 90),
(2, 'Add to Cart', '2024-01-18 09:18:00', 'sess_002', '/cart', 25),
(2, 'Checkout Start', '2024-01-18 09:19:00', 'sess_002', '/checkout', 45),
(2, 'Purchase Complete', '2024-01-18 09:20:00', 'sess_002', '/confirmation', 10),
(3, 'Page View', '2024-01-20 16:45:00', 'sess_003', '/homepage', 60),
(3, 'Product View', '2024-01-20 16:47:00', 'sess_003', '/product/electronics/phone', 180),
(3, 'Add to Cart', '2024-01-20 16:50:00', 'sess_003', '/cart', 40),
(3, 'Checkout Start', '2024-01-20 16:51:00', 'sess_003', '/checkout', 75),
(3, 'Purchase Complete', '2024-01-20 16:53:00', 'sess_003', '/confirmation', 20),
(4, 'Page View', '2024-02-03 10:30:00', 'sess_004', '/homepage', 35),
(4, 'Product View', '2024-02-03 10:31:00', 'sess_004', '/product/books/novel', 85),
(4, 'Add to Cart', '2024-02-03 10:33:00', 'sess_004', '/cart', 30),
(4, 'Checkout Start', '2024-02-03 10:34:00', 'sess_004', '/checkout', 50),
(4, 'Purchase Complete', '2024-02-03 10:35:00', 'sess_004', '/confirmation', 15),
(5, 'Page View', '2024-02-10 11:45:00', 'sess_005', '/homepage', 50),
(5, 'Product View', '2024-02-10 11:47:00', 'sess_005', '/product/electronics/tablet', 150),
(5, 'Add to Cart', '2024-02-10 11:50:00', 'sess_005', '/cart', 35),
(5, 'Checkout Start', '2024-02-10 11:51:00', 'sess_005', '/checkout', 65),
(5, 'Purchase Complete', '2024-02-10 11:53:00', 'sess_005', '/confirmation', 18);

-- Insert sample campaign performance data
INSERT INTO campaign_performance (campaign_name, start_date, end_date, budget, spend, impressions, clicks, conversions, revenue) VALUES
('Q1 Electronics Campaign', '2024-01-01', '2024-03-31', 50000.00, 48500.00, 250000, 12500, 1250, 187500.00),
('Welcome Series Email', '2024-01-01', '2024-03-31', 5000.00, 4800.00, 50000, 15000, 3000, 450000.00),
('Q1 Social Media', '2024-01-01', '2024-03-31', 30000.00, 29500.00, 500000, 8000, 800, 120000.00),
('Retargeting Campaign', '2024-02-01', '2024-03-31', 20000.00, 19500.00, 100000, 6000, 600, 90000.00);

-- Update customer total revenue based on purchases
UPDATE customers 
SET total_revenue = (
    SELECT COALESCE(SUM(amount), 0.00) 
    FROM customer_purchases 
    WHERE customer_purchases.customer_id = customers.customer_id
);
