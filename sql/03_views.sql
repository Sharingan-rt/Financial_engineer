-- FraudLens – Analytical Views
USE fraudlens;

-- ============================================================================
-- VIEW 1: Daily Transaction Summary
-- ============================================================================
CREATE OR REPLACE VIEW vw_transaction_summary AS
SELECT
    DATE(t.created_at) AS txn_date,
    t.transaction_type,
    t.payment_method,
    t.transaction_status,
    COUNT(*) AS txn_count,
    SUM(t.amount) AS total_amount,
    AVG(t.amount) AS avg_amount,
    MIN(t.amount) AS min_amount,
    MAX(t.amount) AS max_amount,
    SUM(CASE WHEN t.transaction_status = 'FAILED' THEN 1 ELSE 0 END) AS failed_count,
    SUM(CASE WHEN t.fraud_score > 50 THEN 1 ELSE 0 END) AS suspicious_count,
    AVG(t.fraud_score) AS avg_fraud_score
FROM transactions t
GROUP BY DATE(t.created_at), t.transaction_type, t.payment_method, t.transaction_status;

-- ============================================================================
-- VIEW 2: Customer Risk Profile
-- ============================================================================
CREATE OR REPLACE VIEW vw_customer_risk_profile AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.city,
    c.state,
    c.risk_rating,
    c.kyc_status,
    COUNT(t.transaction_id) AS total_transactions,
    COALESCE(SUM(t.amount), 0) AS total_spent,
    COALESCE(AVG(t.amount), 0) AS avg_transaction_amount,
    COALESCE(MAX(t.amount), 0) AS max_transaction_amount,
    COALESCE(AVG(t.fraud_score), 0) AS avg_fraud_score,
    COALESCE(MAX(t.fraud_score), 0) AS max_fraud_score,
    SUM(CASE WHEN t.transaction_status = 'FAILED' THEN 1 ELSE 0 END) AS failed_transactions,
    COUNT(DISTINCT t.location_city) AS unique_cities,
    COUNT(DISTINCT t.device_id) AS unique_devices,
    (SELECT COUNT(*) FROM fraud_alerts fa WHERE fa.customer_id = c.customer_id) AS total_fraud_alerts,
    MAX(t.created_at) AS last_transaction_at
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id;

-- ============================================================================
-- VIEW 3: Fraud Dashboard
-- ============================================================================
CREATE OR REPLACE VIEW vw_fraud_dashboard AS
SELECT
    fa.alert_id,
    fa.created_at AS alert_time,
    fa.severity,
    fa.status AS alert_status,
    fa.rule_triggered,
    fa.fraud_score,
    fa.description AS alert_description,
    fa.assigned_to,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.risk_rating AS customer_risk,
    c.city AS customer_city,
    t.transaction_id,
    t.amount AS txn_amount,
    t.transaction_type AS txn_type,
    t.payment_method,
    t.location_city AS txn_city,
    t.location_state AS txn_state,
    m.merchant_name,
    m.merchant_category,
    m.risk_level AS merchant_risk
FROM fraud_alerts fa
JOIN customers c ON fa.customer_id = c.customer_id
JOIN transactions t ON fa.transaction_id = t.transaction_id
LEFT JOIN merchants m ON t.merchant_id = m.merchant_id;

-- ============================================================================
-- VIEW 4: Merchant Risk Analysis
-- ============================================================================
CREATE OR REPLACE VIEW vw_merchant_risk_analysis AS
SELECT
    m.merchant_id,
    m.merchant_name,
    m.merchant_category,
    m.mcc_code,
    m.city,
    m.risk_level,
    COUNT(t.transaction_id) AS total_transactions,
    COALESCE(SUM(t.amount), 0) AS total_volume,
    COALESCE(AVG(t.amount), 0) AS avg_txn_amount,
    SUM(CASE WHEN t.transaction_status = 'FAILED' THEN 1 ELSE 0 END) AS failed_count,
    SUM(CASE WHEN t.fraud_score > 50 THEN 1 ELSE 0 END) AS flagged_count,
    COALESCE(AVG(t.fraud_score), 0) AS avg_fraud_score,
    ROUND(SUM(CASE WHEN t.transaction_status = 'FAILED' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0), 2) AS failure_rate_pct
FROM merchants m
LEFT JOIN transactions t ON m.merchant_id = t.merchant_id
GROUP BY m.merchant_id;

-- ============================================================================
-- VIEW 5: Hourly Transaction Volume
-- ============================================================================
CREATE OR REPLACE VIEW vw_hourly_transaction_volume AS
SELECT
    DATE(created_at) AS txn_date,
    HOUR(created_at) AS txn_hour,
    COUNT(*) AS txn_count,
    SUM(amount) AS total_amount,
    AVG(amount) AS avg_amount,
    SUM(CASE WHEN transaction_status = 'SUCCESS' THEN 1 ELSE 0 END) AS success_count,
    SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END) AS failed_count,
    SUM(CASE WHEN fraud_score > 50 THEN 1 ELSE 0 END) AS suspicious_count
FROM transactions
GROUP BY DATE(created_at), HOUR(created_at);

-- ============================================================================
-- VIEW 6: City-wise Transaction Heatmap
-- ============================================================================
CREATE OR REPLACE VIEW vw_city_transaction_heatmap AS
SELECT
    location_city AS city,
    location_state AS state,
    COUNT(*) AS txn_count,
    SUM(amount) AS total_volume,
    AVG(amount) AS avg_amount,
    SUM(CASE WHEN transaction_status = 'FAILED' THEN 1 ELSE 0 END) AS failed_count,
    SUM(CASE WHEN fraud_score > 50 THEN 1 ELSE 0 END) AS flagged_count,
    AVG(fraud_score) AS avg_fraud_score,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM transactions
WHERE location_city IS NOT NULL
GROUP BY location_city, location_state;
