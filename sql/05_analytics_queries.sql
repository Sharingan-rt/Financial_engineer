-- ============================================================================
-- FraudLens – Production Analytics Queries
-- 15+ optimized queries for dashboards and operational analytics
-- ============================================================================
USE fraudlens;

-- ============================================================================
-- Q1: Rolling 7-Day Transaction Volume & Revenue
-- Uses window function for rolling aggregation
-- ============================================================================
SELECT
    txn_date,
    daily_count,
    daily_volume,
    SUM(daily_count) OVER (ORDER BY txn_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS rolling_7d_count,
    SUM(daily_volume) OVER (ORDER BY txn_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS rolling_7d_volume,
    AVG(daily_volume) OVER (ORDER BY txn_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS rolling_7d_avg
FROM (
    SELECT DATE(created_at) AS txn_date,
           COUNT(*) AS daily_count,
           SUM(amount) AS daily_volume
    FROM transactions
    GROUP BY DATE(created_at)
) daily_stats
ORDER BY txn_date DESC;

-- ============================================================================
-- Q2: Top 10 Suspicious Customers by Composite Risk
-- ============================================================================
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.city,
    c.risk_rating,
    COUNT(DISTINCT t.transaction_id) AS total_txns,
    COALESCE(AVG(t.fraud_score), 0) AS avg_fraud_score,
    COALESCE(MAX(t.fraud_score), 0) AS max_fraud_score,
    COUNT(DISTINCT fa.alert_id) AS fraud_alert_count,
    SUM(CASE WHEN t.transaction_status = 'FAILED' THEN 1 ELSE 0 END) AS failed_txns,
    COALESCE(SUM(t.amount), 0) AS total_volume,
    COUNT(DISTINCT t.location_city) AS unique_locations
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
LEFT JOIN fraud_alerts fa ON c.customer_id = fa.customer_id
GROUP BY c.customer_id
HAVING fraud_alert_count > 0 OR avg_fraud_score > 30
ORDER BY fraud_alert_count DESC, avg_fraud_score DESC
LIMIT 10;

-- ============================================================================
-- Q3: Failed Transaction Trend Analysis (Hourly)
-- ============================================================================
SELECT
    DATE(created_at) AS txn_date,
    HOUR(created_at) AS txn_hour,
    COUNT(*) AS total_txns,
    SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END) AS failed_count,
    ROUND(SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS failure_rate_pct,
    SUM(CASE WHEN transaction_status = 'FAILED' THEN amount ELSE 0 END) AS failed_amount
FROM transactions
WHERE created_at >= NOW() - INTERVAL 7 DAY
GROUP BY DATE(created_at), HOUR(created_at)
ORDER BY txn_date DESC, txn_hour;

-- ============================================================================
-- Q4: City-wise Transaction Heatmap with Rankings
-- ============================================================================
SELECT
    location_city,
    location_state,
    COUNT(*) AS txn_count,
    SUM(amount) AS total_volume,
    AVG(amount) AS avg_amount,
    AVG(fraud_score) AS avg_fraud_score,
    COUNT(DISTINCT customer_id) AS unique_customers,
    RANK() OVER (ORDER BY COUNT(*) DESC) AS volume_rank,
    RANK() OVER (ORDER BY AVG(fraud_score) DESC) AS risk_rank
FROM transactions
WHERE location_city IS NOT NULL
GROUP BY location_city, location_state
ORDER BY txn_count DESC;

-- ============================================================================
-- Q5: Payment Method Distribution with Month-over-Month Growth
-- ============================================================================
SELECT
    payment_method,
    DATE_FORMAT(created_at, '%Y-%m') AS month,
    COUNT(*) AS txn_count,
    SUM(amount) AS total_volume,
    LAG(COUNT(*)) OVER (PARTITION BY payment_method ORDER BY DATE_FORMAT(created_at, '%Y-%m')) AS prev_month_count,
    ROUND((COUNT(*) - LAG(COUNT(*)) OVER (PARTITION BY payment_method ORDER BY DATE_FORMAT(created_at, '%Y-%m')))
        * 100.0 / NULLIF(LAG(COUNT(*)) OVER (PARTITION BY payment_method ORDER BY DATE_FORMAT(created_at, '%Y-%m')), 0), 2) AS growth_pct
FROM transactions
GROUP BY payment_method, DATE_FORMAT(created_at, '%Y-%m')
ORDER BY payment_method, month;

-- ============================================================================
-- Q6: Peak Hour Analysis (Day of Week × Hour Matrix)
-- ============================================================================
SELECT
    DAYNAME(created_at) AS day_of_week,
    DAYOFWEEK(created_at) AS day_num,
    HOUR(created_at) AS hour_of_day,
    COUNT(*) AS txn_count,
    SUM(amount) AS total_volume,
    AVG(fraud_score) AS avg_fraud_score
FROM transactions
GROUP BY DAYNAME(created_at), DAYOFWEEK(created_at), HOUR(created_at)
ORDER BY day_num, hour_of_day;

-- ============================================================================
-- Q7: Merchant Fraud Correlation Analysis
-- ============================================================================
SELECT
    m.merchant_name,
    m.merchant_category,
    m.risk_level,
    COUNT(t.transaction_id) AS total_txns,
    SUM(t.amount) AS total_volume,
    AVG(t.fraud_score) AS avg_fraud_score,
    SUM(CASE WHEN t.fraud_score > 50 THEN 1 ELSE 0 END) AS suspicious_txns,
    ROUND(SUM(CASE WHEN t.fraud_score > 50 THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS suspicious_pct,
    COUNT(DISTINCT fa.alert_id) AS fraud_alerts
FROM merchants m
LEFT JOIN transactions t ON m.merchant_id = t.merchant_id
LEFT JOIN fraud_alerts fa ON t.transaction_id = fa.transaction_id
GROUP BY m.merchant_id
HAVING total_txns > 0
ORDER BY suspicious_pct DESC, fraud_alerts DESC;

-- ============================================================================
-- Q8: Customer Spending Segmentation (RFM-style)
-- Recency, Frequency, Monetary analysis
-- ============================================================================
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    DATEDIFF(NOW(), MAX(t.created_at)) AS days_since_last_txn,
    COUNT(t.transaction_id) AS frequency,
    COALESCE(SUM(t.amount), 0) AS monetary_value,
    NTILE(4) OVER (ORDER BY DATEDIFF(NOW(), MAX(t.created_at)) ASC) AS recency_quartile,
    NTILE(4) OVER (ORDER BY COUNT(t.transaction_id) DESC) AS frequency_quartile,
    NTILE(4) OVER (ORDER BY COALESCE(SUM(t.amount), 0) DESC) AS monetary_quartile
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id
HAVING frequency > 0
ORDER BY monetary_value DESC;

-- ============================================================================
-- Q9: Real-Time Transaction Feed (Last 50)
-- Optimized for live dashboard refresh
-- ============================================================================
SELECT
    t.transaction_id,
    t.created_at,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    t.amount,
    t.transaction_type,
    t.payment_method,
    t.transaction_status,
    t.fraud_score,
    t.location_city,
    COALESCE(m.merchant_name, 'N/A') AS merchant_name,
    CASE WHEN t.fraud_score > 60 THEN 'HIGH RISK'
         WHEN t.fraud_score > 30 THEN 'MEDIUM RISK'
         ELSE 'LOW RISK' END AS risk_label
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
LEFT JOIN merchants m ON t.merchant_id = m.merchant_id
ORDER BY t.created_at DESC
LIMIT 50;

-- ============================================================================
-- Q10: Account Balance Movement Analysis
-- ============================================================================
SELECT
    a.account_id,
    a.account_number,
    a.account_type,
    a.balance AS current_balance,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(CASE WHEN t.transaction_type IN ('DEPOSIT') THEN t.amount ELSE 0 END) AS total_credits,
    SUM(CASE WHEN t.transaction_type IN ('WITHDRAWAL','CARD_PAYMENT','UPI_PAYMENT','TRANSFER') THEN t.amount ELSE 0 END) AS total_debits,
    COUNT(t.transaction_id) AS txn_count,
    MAX(t.created_at) AS last_activity
FROM accounts a
JOIN customers c ON a.customer_id = c.customer_id
LEFT JOIN transactions t ON a.account_id = t.account_id AND t.transaction_status = 'SUCCESS'
GROUP BY a.account_id
ORDER BY total_debits DESC;

-- ============================================================================
-- Q11: Fraud Alert Resolution Efficiency
-- ============================================================================
SELECT
    DATE(created_at) AS alert_date,
    COUNT(*) AS total_alerts,
    SUM(CASE WHEN status = 'RESOLVED' THEN 1 ELSE 0 END) AS resolved_count,
    SUM(CASE WHEN status = 'OPEN' THEN 1 ELSE 0 END) AS open_count,
    SUM(CASE WHEN status = 'FALSE_POSITIVE' THEN 1 ELSE 0 END) AS false_positive_count,
    ROUND(SUM(CASE WHEN status = 'RESOLVED' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS resolution_rate_pct,
    AVG(TIMESTAMPDIFF(MINUTE, created_at, COALESCE(resolved_at, NOW()))) AS avg_resolution_minutes
FROM fraud_alerts
GROUP BY DATE(created_at)
ORDER BY alert_date DESC;

-- ============================================================================
-- Q12: Device Anomaly Detection
-- Customers using multiple untrusted devices
-- ============================================================================
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.risk_rating,
    COUNT(DISTINCT d.device_id) AS total_devices,
    SUM(CASE WHEN d.is_trusted = FALSE THEN 1 ELSE 0 END) AS untrusted_devices,
    GROUP_CONCAT(DISTINCT d.device_type ORDER BY d.device_type) AS device_types,
    GROUP_CONCAT(DISTINCT d.os ORDER BY d.os) AS operating_systems
FROM customers c
JOIN devices d ON c.customer_id = d.customer_id
GROUP BY c.customer_id
HAVING untrusted_devices >= 2
ORDER BY untrusted_devices DESC;

-- ============================================================================
-- Q13: Midnight Activity Analysis (00:00 – 05:00)
-- ============================================================================
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(*) AS midnight_txn_count,
    SUM(t.amount) AS midnight_volume,
    AVG(t.fraud_score) AS avg_fraud_score,
    GROUP_CONCAT(DISTINCT t.transaction_type) AS txn_types,
    GROUP_CONCAT(DISTINCT t.location_city) AS cities
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
WHERE HOUR(t.created_at) BETWEEN 0 AND 4
GROUP BY c.customer_id
HAVING midnight_txn_count >= 3
ORDER BY midnight_txn_count DESC;

-- ============================================================================
-- Q14: Transaction Type Revenue Breakdown with Cumulative %
-- ============================================================================
SELECT
    transaction_type,
    COUNT(*) AS txn_count,
    SUM(amount) AS total_revenue,
    ROUND(SUM(amount) * 100.0 / SUM(SUM(amount)) OVER(), 2) AS revenue_pct,
    SUM(SUM(amount)) OVER (ORDER BY SUM(amount) DESC) AS cumulative_revenue,
    ROUND(SUM(SUM(amount)) OVER (ORDER BY SUM(amount) DESC) * 100.0 / SUM(SUM(amount)) OVER(), 2) AS cumulative_pct
FROM transactions
WHERE transaction_status = 'SUCCESS'
GROUP BY transaction_type
ORDER BY total_revenue DESC;

-- ============================================================================
-- Q15: Excessive Withdrawal Detection (24h Window)
-- ============================================================================
SELECT
    t.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(*) AS withdrawal_count,
    SUM(t.amount) AS total_withdrawn,
    a.daily_limit,
    ROUND(SUM(t.amount) / a.daily_limit * 100, 2) AS limit_usage_pct,
    MIN(t.created_at) AS first_withdrawal,
    MAX(t.created_at) AS last_withdrawal
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
JOIN accounts a ON t.account_id = a.account_id
WHERE t.transaction_type = 'WITHDRAWAL'
AND t.transaction_status = 'SUCCESS'
AND t.created_at >= NOW() - INTERVAL 24 HOUR
GROUP BY t.customer_id, t.account_id
HAVING total_withdrawn > a.daily_limit * 0.8
ORDER BY limit_usage_pct DESC;
