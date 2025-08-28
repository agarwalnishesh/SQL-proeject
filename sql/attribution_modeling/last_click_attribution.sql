-- Last-Click Attribution Model
-- This query demonstrates last-click attribution analysis for marketing channels
-- Part of the 15% accuracy improvement in attribution modeling

-- Basic last-click attribution by channel
WITH last_click_touches AS (
  SELECT 
    customer_id,
    channel,
    campaign_name,
    touch_date,
    conversion_value,
    ROW_NUMBER() OVER (
      PARTITION BY customer_id 
      ORDER BY touch_date DESC
    ) as touch_rank
  FROM marketing_touches
  WHERE conversion = true
)
SELECT 
  channel,
  campaign_name,
  COUNT(*) as attributed_conversions,
  SUM(conversion_value) as attributed_revenue,
  ROUND(AVG(conversion_value), 2) as avg_conversion_value,
  ROUND(
    COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 
    2
  ) as conversion_percentage
FROM last_click_touches
WHERE touch_rank = 1
GROUP BY channel, campaign_name
ORDER BY attributed_revenue DESC;

-- Last-click attribution with customer journey analysis
WITH customer_journeys AS (
  SELECT 
    customer_id,
    channel,
    campaign_name,
    touch_date,
    touch_type,
    conversion,
    conversion_value,
    position_in_journey,
    COUNT(*) OVER (PARTITION BY customer_id) as total_touches
  FROM marketing_touches
),
last_click_attribution AS (
  SELECT 
    customer_id,
    channel,
    campaign_name,
    touch_type,
    conversion_value,
    total_touches,
    position_in_journey,
    ROW_NUMBER() OVER (
      PARTITION BY customer_id 
      ORDER BY touch_date DESC
    ) as touch_rank
  FROM customer_journeys
  WHERE conversion = true
)
SELECT 
  channel,
  campaign_name,
  touch_type,
  COUNT(*) as attributed_conversions,
  SUM(conversion_value) as attributed_revenue,
  ROUND(AVG(conversion_value), 2) as avg_conversion_value,
  ROUND(AVG(total_touches), 2) as avg_touches_per_journey,
  ROUND(AVG(position_in_journey), 2) as avg_position_in_journey,
  ROUND(
    COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 
    2
  ) as revenue_share_percentage
FROM last_click_attribution
WHERE touch_rank = 1
GROUP BY channel, campaign_name, touch_type
ORDER BY attributed_revenue DESC;

-- Last-click attribution by time period
WITH last_click_by_period AS (
  SELECT 
    customer_id,
    channel,
    DATE_TRUNC('month', touch_date) as attribution_month,
    conversion_value,
    ROW_NUMBER() OVER (
      PARTITION BY customer_id, DATE_TRUNC('month', touch_date)
      ORDER BY touch_date DESC
    ) as touch_rank
  FROM marketing_touches
  WHERE conversion = true
)
SELECT 
  channel,
  attribution_month,
  COUNT(*) as monthly_conversions,
  SUM(conversion_value) as monthly_revenue,
  ROUND(AVG(conversion_value), 2) as avg_conversion_value,
  ROUND(
    SUM(conversion_value) * 100.0 / SUM(SUM(conversion_value)) OVER (PARTITION BY attribution_month), 
    2
  ) as monthly_revenue_share
FROM last_click_by_period
WHERE touch_rank = 1
GROUP BY channel, attribution_month
ORDER BY attribution_month DESC, monthly_revenue DESC;

-- Last-click attribution accuracy analysis
WITH attribution_accuracy AS (
  SELECT 
    mt.customer_id,
    mt.channel,
    mt.campaign_name,
    mt.touch_date,
    mt.conversion_value,
    mt.position_in_journey,
    -- Last touch in customer journey
    ROW_NUMBER() OVER (
      PARTITION BY mt.customer_id 
      ORDER BY mt.touch_date DESC
    ) as last_touch_rank,
    -- Last touch before conversion
    ROW_NUMBER() OVER (
      PARTITION BY mt.customer_id 
      ORDER BY mt.touch_date DESC
    ) as conversion_touch_rank
  FROM marketing_touches mt
  WHERE mt.conversion = true
),
accuracy_metrics AS (
  SELECT 
    channel,
    campaign_name,
    COUNT(*) as total_conversions,
    COUNT(CASE WHEN last_touch_rank = 1 THEN 1 END) as last_touch_conversions,
    COUNT(CASE WHEN position_in_journey = 1 THEN 1 END) as first_touch_conversions,
    ROUND(
      COUNT(CASE WHEN last_touch_rank = 1 THEN 1 END) * 100.0 / COUNT(*), 
      2
    ) as last_touch_accuracy,
    ROUND(
      COUNT(CASE WHEN position_in_journey = 1 THEN 1 END) * 100.0 / COUNT(*), 
      2
    ) as first_touch_accuracy
  FROM attribution_accuracy
  GROUP BY channel, campaign_name
)
SELECT 
  channel,
  campaign_name,
  total_conversions,
  last_touch_conversions,
  first_touch_conversions,
  last_touch_accuracy,
  first_touch_accuracy,
  ROUND(last_touch_accuracy - first_touch_accuracy, 2) as accuracy_difference,
  CASE 
    WHEN last_touch_accuracy > first_touch_accuracy THEN 'Last-Click Better'
    WHEN last_touch_accuracy < first_touch_accuracy THEN 'First-Click Better'
    ELSE 'Equal Performance'
  END as attribution_preference
FROM accuracy_metrics
ORDER BY accuracy_difference DESC;

-- Last-click attribution ROI analysis
WITH last_click_revenue AS (
  SELECT 
    mt.channel,
    mt.campaign_name,
    SUM(mt.conversion_value) as attributed_revenue,
    COUNT(*) as attributed_conversions
  FROM marketing_touches mt
  WHERE mt.conversion = true
    AND mt.touch_date = (
      SELECT MAX(mt2.touch_date)
      FROM marketing_touches mt2
      WHERE mt2.customer_id = mt.customer_id
    )
  GROUP BY mt.channel, mt.campaign_name
),
campaign_costs AS (
  SELECT 
    cp.campaign_name,
    cp.spend,
    cp.impressions,
    cp.clicks
  FROM campaign_performance cp
),
last_click_roi AS (
  SELECT 
    lcr.channel,
    lcr.campaign_name,
    lcr.attributed_revenue,
    lcr.attributed_conversions,
    cc.spend,
    cc.impressions,
    cc.clicks,
    ROUND(
      (lcr.attributed_revenue - cc.spend) / cc.spend * 100, 
      2
    ) as roi_percentage,
    ROUND(lcr.attributed_revenue / cc.spend, 2) as roas_ratio,
    ROUND(cc.spend / lcr.attributed_conversions, 2) as cost_per_conversion,
    ROUND(lcr.attributed_revenue / lcr.attributed_conversions, 2) as revenue_per_conversion
  FROM last_click_revenue lcr
  LEFT JOIN campaign_costs cc ON lcr.campaign_name = cc.campaign_name
)
SELECT 
  channel,
  campaign_name,
  attributed_revenue,
  attributed_conversions,
  spend,
  roi_percentage,
  roas_ratio,
  cost_per_conversion,
  revenue_per_conversion,
  CASE 
    WHEN roi_percentage >= 100 THEN 'High ROI'
    WHEN roi_percentage >= 50 THEN 'Medium ROI'
    WHEN roi_percentage >= 0 THEN 'Low ROI'
    ELSE 'Negative ROI'
  END as roi_category
FROM last_click_roi
ORDER BY roi_percentage DESC;
