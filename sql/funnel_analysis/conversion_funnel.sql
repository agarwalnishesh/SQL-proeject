-- Conversion Funnel Analysis
-- Automated analysis of 50,000+ ad interactions using PostgreSQL
-- Tracks user journey from initial touch to conversion

-- Basic conversion funnel by event type
WITH funnel_stages AS (
  SELECT 
    event_type,
    COUNT(*) as event_count,
    COUNT(DISTINCT customer_id) as unique_users,
    COUNT(DISTINCT session_id) as unique_sessions
  FROM funnel_events
  GROUP BY event_type
),
funnel_conversion AS (
  SELECT 
    event_type,
    event_count,
    unique_users,
    unique_sessions,
    LAG(event_count) OVER (ORDER BY 
      CASE event_type
        WHEN 'Page View' THEN 1
        WHEN 'Product View' THEN 2
        WHEN 'Add to Cart' THEN 3
        WHEN 'Checkout Start' THEN 4
        WHEN 'Purchase Complete' THEN 5
        ELSE 6
      END
    ) as previous_stage_count
  FROM funnel_stages
)
SELECT 
  event_type,
  event_count,
  unique_users,
  unique_sessions,
  previous_stage_count,
  ROUND(
    event_count * 100.0 / COALESCE(previous_stage_count, event_count), 
    2
  ) as conversion_rate_percentage,
  ROUND(
    unique_users * 100.0 / LAG(unique_users) OVER (ORDER BY 
      CASE event_type
        WHEN 'Page View' THEN 1
        WHEN 'Product View' THEN 2
        WHEN 'Add to Cart' THEN 3
        WHEN 'Checkout Start' THEN 4
        WHEN 'Purchase Complete' THEN 5
        ELSE 6
      END
    ), 2
  ) as user_conversion_rate
FROM funnel_conversion
ORDER BY 
  CASE event_type
    WHEN 'Page View' THEN 1
    WHEN 'Product View' THEN 2
    WHEN 'Add to Cart' THEN 3
    WHEN 'Checkout Start' THEN 4
    WHEN 'Purchase Complete' THEN 5
    ELSE 6
  END;

-- Session-based funnel analysis
WITH session_funnel AS (
  SELECT 
    session_id,
    customer_id,
    COUNT(*) as total_events,
    COUNT(CASE WHEN event_type = 'Page View' THEN 1 END) as page_views,
    COUNT(CASE WHEN event_type = 'Product View' THEN 1 END) as product_views,
    COUNT(CASE WHEN event_type = 'Add to Cart' THEN 1 END) as cart_adds,
    COUNT(CASE WHEN event_type = 'Checkout Start' THEN 1 END) as checkout_starts,
    COUNT(CASE WHEN event_type = 'Purchase Complete' THEN 1 END) as purchases,
    MAX(CASE WHEN event_type = 'Purchase Complete' THEN 1 ELSE 0 END) as converted
  FROM funnel_events
  GROUP BY session_id, customer_id
),
funnel_metrics AS (
  SELECT 
    COUNT(*) as total_sessions,
    COUNT(CASE WHEN page_views > 0 THEN 1 END) as sessions_with_page_views,
    COUNT(CASE WHEN product_views > 0 THEN 1 END) as sessions_with_product_views,
    COUNT(CASE WHEN cart_adds > 0 THEN 1 END) as sessions_with_cart_adds,
    COUNT(CASE WHEN checkout_starts > 0 THEN 1 END) as sessions_with_checkout,
    COUNT(CASE WHEN purchases > 0 THEN 1 END) as sessions_with_purchases,
    SUM(converted) as total_conversions
  FROM session_funnel
)
SELECT 
  'Page View to Product View' as funnel_stage,
  sessions_with_page_views as stage_entries,
  sessions_with_product_views as stage_exits,
  ROUND(
    sessions_with_product_views * 100.0 / sessions_with_page_views, 
    2
  ) as conversion_rate
FROM funnel_metrics
UNION ALL
SELECT 
  'Product View to Add to Cart' as funnel_stage,
  sessions_with_product_views as stage_entries,
  sessions_with_cart_adds as stage_exits,
  ROUND(
    sessions_with_cart_adds * 100.0 / sessions_with_product_views, 
    2
  ) as conversion_rate
FROM funnel_metrics
UNION ALL
SELECT 
  'Add to Cart to Checkout' as funnel_stage,
  sessions_with_cart_adds as stage_entries,
  sessions_with_checkout as stage_exits,
  ROUND(
    sessions_with_checkout * 100.0 / sessions_with_cart_adds, 
    2
  ) as conversion_rate
FROM funnel_metrics
UNION ALL
SELECT 
  'Checkout to Purchase' as funnel_stage,
  sessions_with_checkout as stage_entries,
  sessions_with_purchases as stage_exits,
  ROUND(
    sessions_with_purchases * 100.0 / sessions_with_checkout, 
    2
  ) as conversion_rate
FROM funnel_metrics
UNION ALL
SELECT 
  'Overall Funnel' as funnel_stage,
  sessions_with_page_views as stage_entries,
  sessions_with_purchases as stage_exits,
  ROUND(
    sessions_with_purchases * 100.0 / sessions_with_page_views, 
    2
  ) as conversion_rate
FROM funnel_metrics;

-- Time-based funnel analysis
WITH time_based_funnel AS (
  SELECT 
    customer_id,
    session_id,
    event_type,
    event_date,
    LAG(event_date) OVER (
      PARTITION BY session_id 
      ORDER BY event_date
    ) as previous_event_time,
    EXTRACT(EPOCH FROM (
      event_date - LAG(event_date) OVER (
        PARTITION BY session_id 
        ORDER BY event_date
      )
    )) / 60 as minutes_between_events
  FROM funnel_events
),
funnel_timing AS (
  SELECT 
    event_type,
    COUNT(*) as event_count,
    ROUND(AVG(minutes_between_events), 2) as avg_minutes_to_next_stage,
    ROUND(MIN(minutes_between_events), 2) as min_minutes_to_next_stage,
    ROUND(MAX(minutes_between_events), 2) as max_minutes_to_next_stage,
    ROUND(STDDEV(minutes_between_events), 2) as stddev_minutes_to_next_stage
  FROM time_based_funnel
  WHERE minutes_between_events IS NOT NULL
  GROUP BY event_type
)
SELECT 
  event_type,
  event_count,
  avg_minutes_to_next_stage,
  min_minutes_to_next_stage,
  max_minutes_to_next_stage,
  stddev_minutes_to_next_stage,
  CASE 
    WHEN avg_minutes_to_next_stage <= 5 THEN 'Fast Conversion'
    WHEN avg_minutes_to_next_stage <= 15 THEN 'Medium Conversion'
    ELSE 'Slow Conversion'
  END as conversion_speed_category
FROM funnel_timing
ORDER BY avg_minutes_to_next_stage;

-- Customer segment funnel analysis
WITH customer_funnel AS (
  SELECT 
    c.customer_segment,
    fe.event_type,
    COUNT(*) as event_count,
    COUNT(DISTINCT fe.customer_id) as unique_customers,
    COUNT(DISTINCT fe.session_id) as unique_sessions
  FROM funnel_events fe
  JOIN customers c ON fe.customer_id = c.customer_id
  GROUP BY c.customer_segment, fe.event_type
),
segment_funnel_rates AS (
  SELECT 
    customer_segment,
    event_type,
    event_count,
    unique_customers,
    unique_sessions,
    ROUND(
      event_count * 100.0 / SUM(event_count) OVER (PARTITION BY customer_segment), 
      2
  ) as segment_event_share,
    ROUND(
      unique_customers * 100.0 / SUM(unique_customers) OVER (PARTITION BY customer_segment), 
      2
  ) as segment_customer_share
  FROM customer_funnel
)
SELECT 
  customer_segment,
  event_type,
  event_count,
  unique_customers,
  unique_sessions,
  segment_event_share,
  segment_customer_share,
  CASE 
    WHEN segment_customer_share >= 80 THEN 'High Engagement'
    WHEN segment_customer_share >= 50 THEN 'Medium Engagement'
    ELSE 'Low Engagement'
  END as engagement_level
FROM segment_funnel_rates
ORDER BY customer_segment, 
  CASE event_type
    WHEN 'Page View' THEN 1
    WHEN 'Product View' THEN 2
    WHEN 'Add to Cart' THEN 3
    WHEN 'Checkout Start' THEN 4
    WHEN 'Purchase Complete' THEN 5
    ELSE 6
  END;

-- Automated funnel performance dashboard
WITH funnel_performance AS (
  SELECT 
    DATE_TRUNC('day', event_date) as funnel_date,
    event_type,
    COUNT(*) as daily_events,
    COUNT(DISTINCT customer_id) as daily_unique_users,
    COUNT(DISTINCT session_id) as daily_unique_sessions
  FROM funnel_events
  GROUP BY DATE_TRUNC('day', event_date), event_type
),
daily_conversion_rates AS (
  SELECT 
    funnel_date,
    SUM(CASE WHEN event_type = 'Page View' THEN daily_events END) as page_views,
    SUM(CASE WHEN event_type = 'Product View' THEN daily_events END) as product_views,
    SUM(CASE WHEN event_type = 'Add to Cart' THEN daily_events END) as cart_adds,
    SUM(CASE WHEN event_type = 'Checkout Start' THEN daily_events END) as checkout_starts,
    SUM(CASE WHEN event_type = 'Purchase Complete' THEN daily_events END) as purchases,
    SUM(CASE WHEN event_type = 'Page View' THEN daily_unique_users END) as unique_page_viewers,
    SUM(CASE WHEN event_type = 'Purchase Complete' THEN daily_unique_users END) as unique_buyers
  FROM funnel_performance
  GROUP BY funnel_date
)
SELECT 
  funnel_date,
  page_views,
  product_views,
  cart_adds,
  checkout_starts,
  purchases,
  unique_page_viewers,
  unique_buyers,
  ROUND(
    (product_views * 100.0 / NULLIF(page_views, 0)), 
    2
  ) as pv_to_pv_rate,
  ROUND(
    (cart_adds * 100.0 / NULLIF(product_views, 0)), 
    2
  ) as pv_to_cart_rate,
  ROUND(
    (checkout_starts * 100.0 / NULLIF(cart_adds, 0)), 
    2
  ) as cart_to_checkout_rate,
  ROUND(
    (purchases * 100.0 / NULLIF(checkout_starts, 0)), 
    2
  ) as checkout_to_purchase_rate,
  ROUND(
    (purchases * 100.0 / NULLIF(page_views, 0)), 
    2
  ) as overall_conversion_rate,
  ROUND(
    (unique_buyers * 100.0 / NULLIF(unique_page_viewers, 0)), 
    2
  ) as user_conversion_rate
FROM daily_conversion_rates
ORDER BY funnel_date DESC;
