-- Marketing Analytics Database Schema
-- This schema supports cohort analysis, attribution modeling, and funnel analysis

-- Customer table for cohort analysis
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    registration_date DATE NOT NULL,
    first_purchase_date DATE,
    customer_segment VARCHAR(50),
    total_revenue DECIMAL(10,2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Customer purchases for LTV calculation
CREATE TABLE customer_purchases (
    purchase_id SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(customer_id),
    purchase_date TIMESTAMP NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    product_category VARCHAR(100),
    payment_method VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Marketing touches for attribution modeling
CREATE TABLE marketing_touches (
    touch_id SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(customer_id),
    channel VARCHAR(100) NOT NULL,
    campaign_name VARCHAR(200),
    touch_date TIMESTAMP NOT NULL,
    touch_type VARCHAR(50),
    conversion BOOLEAN DEFAULT FALSE,
    conversion_value DECIMAL(10,2) DEFAULT 0.00,
    position_in_journey INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Conversion funnel events
CREATE TABLE funnel_events (
    event_id SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(customer_id),
    event_type VARCHAR(100) NOT NULL,
    event_date TIMESTAMP NOT NULL,
    session_id VARCHAR(100),
    page_url VARCHAR(500),
    time_spent_seconds INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Campaign performance metrics
CREATE TABLE campaign_performance (
    campaign_id SERIAL PRIMARY KEY,
    campaign_name VARCHAR(200) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    budget DECIMAL(10,2),
    spend DECIMAL(10,2),
    impressions INTEGER,
    clicks INTEGER,
    conversions INTEGER,
    revenue DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for performance optimization
CREATE INDEX idx_customers_registration_date ON customers(registration_date);
CREATE INDEX idx_customers_first_purchase_date ON customers(first_purchase_date);
CREATE INDEX idx_purchases_customer_date ON customer_purchases(customer_id, purchase_date);
CREATE INDEX idx_touches_customer_channel ON marketing_touches(customer_id, channel);
CREATE INDEX idx_touches_conversion ON marketing_touches(conversion);
CREATE INDEX idx_funnel_customer_session ON funnel_events(customer_id, session_id);
CREATE INDEX idx_campaign_dates ON campaign_performance(start_date, end_date);

-- Comments for documentation
COMMENT ON TABLE customers IS 'Customer master data for cohort analysis and LTV calculation';
COMMENT ON TABLE customer_purchases IS 'Individual purchase transactions for revenue tracking';
COMMENT ON TABLE marketing_touches IS 'Marketing touchpoints for attribution modeling';
COMMENT ON TABLE funnel_events IS 'User journey events for conversion funnel analysis';
COMMENT ON TABLE campaign_performance IS 'Campaign-level performance metrics and KPIs';
