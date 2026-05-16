-- ============================================================================
-- FraudLens – Fraud Detection SQL Queries
-- Rule-based fraud detection queries for the engine and dashboards
-- ============================================================================
USE fraudlens;

-- ============================================================================
-- RULE 1: Multiple Failed Transactions within 5 Minutes
-- ============================================================================
SELECT
    customer_id,
    account_id,
    COUNT(*) AS failed_count,
    MIN(created_at) AS first_failure,
    MAX(created_at) AS last_failure,
    TIMESTAMPDIFF(MINUTE, MIN(created_at), MAX(created_at)) AS window_minutes,
    GROUP_CONCAT(transaction_id ORDER BY created_at) AS txn_ids
FROM transactions
WHERE transaction_status = 'FAILED'
AND created_at >= NOW() - INTERVAL 5 MINUTE
GROUP BY customer_id, account_id
HAVING failed_count >= 3;

-- ============================================================================
-- RULE 2: High-Value Transactions (> ₹50,000)
-- ============================================================================
SELECT
    t.transaction_id,
    t.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    t.amount,
    t.transaction_type,
    t.payment_method,
    t.location_city,
    c.risk_rating,
    c.annual_income,
    ROUND(t.amount / NULLIF(c.annual_income, 0) * 100, 2) AS income_pct
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
WHERE t.amount > 50000
AND t.created_at >= NOW() - INTERVAL 1 HOUR
ORDER BY t.amount DESC;

-- ============================================================================
-- RULE 3: Unusual Midnight Activity (00:00 – 05:00)
-- ============================================================================
SELECT
    t.transaction_id,
    t.customer_id,
    t.amount,
    t.transaction_type,
    t.location_city,
    t.created_at,
    t.fraud_score,
    HOUR(t.created_at) AS txn_hour,
    (SELECT COUNT(*) FROM transactions t2
     WHERE t2.customer_id = t.customer_id
     AND HOUR(t2.created_at) BETWEEN 0 AND 4
     AND t2.created_at >= NOW() - INTERVAL 30 DAY) AS midnight_txn_30d
FROM transactions t
WHERE HOUR(t.created_at) BETWEEN 0 AND 4
AND t.created_at >= NOW() - INTERVAL 24 HOUR
ORDER BY t.created_at DESC;

-- ============================================================================
-- RULE 4: Rapid Location Switching (Different city within 30 min)
-- ============================================================================
SELECT
    t1.transaction_id AS current_txn,
    t1.customer_id,
    t1.location_city AS current_city,
    t2.location_city AS previous_city,
    t1.created_at AS current_time,
    t2.created_at AS previous_time,
    TIMESTAMPDIFF(MINUTE, t2.created_at, t1.created_at) AS minutes_apart,
    t1.amount,
    t1.fraud_score
FROM transactions t1
JOIN transactions t2
    ON t1.customer_id = t2.customer_id
    AND t1.transaction_id != t2.transaction_id
    AND t1.created_at > t2.created_at
    AND TIMESTAMPDIFF(MINUTE, t2.created_at, t1.created_at) <= 30
    AND t1.location_city != t2.location_city
WHERE t1.created_at >= NOW() - INTERVAL 1 HOUR
ORDER BY minutes_apart ASC;

-- ============================================================================
-- RULE 5: Abnormal Transaction Spike (5x average daily volume)
-- ============================================================================
WITH daily_avg AS (
    SELECT customer_id,
           AVG(daily_count) AS avg_daily_txns
    FROM (
        SELECT customer_id, DATE(created_at) AS txn_date, COUNT(*) AS daily_count
        FROM transactions
        WHERE created_at >= NOW() - INTERVAL 30 DAY
        GROUP BY customer_id, DATE(created_at)
    ) daily_counts
    GROUP BY customer_id
),
today_counts AS (
    SELECT customer_id, COUNT(*) AS today_txns
    FROM transactions
    WHERE DATE(created_at) = CURDATE()
    GROUP BY customer_id
)
SELECT
    tc.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    tc.today_txns,
    ROUND(da.avg_daily_txns, 2) AS avg_daily_txns,
    ROUND(tc.today_txns / NULLIF(da.avg_daily_txns, 0), 2) AS spike_multiplier
FROM today_counts tc
JOIN daily_avg da ON tc.customer_id = da.customer_id
JOIN customers c ON tc.customer_id = c.customer_id
WHERE tc.today_txns >= da.avg_daily_txns * 5
ORDER BY spike_multiplier DESC;

-- ============================================================================
-- RULE 6: Excessive Withdrawals (> ₹2,00,000 in 24h)
-- ============================================================================
SELECT
    t.customer_id,
    t.account_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(*) AS withdrawal_count,
    SUM(t.amount) AS total_withdrawn,
    a.balance AS current_balance,
    a.daily_limit,
    GROUP_CONCAT(t.location_city ORDER BY t.created_at) AS withdrawal_locations
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
JOIN accounts a ON t.account_id = a.account_id
WHERE t.transaction_type = 'WITHDRAWAL'
AND t.transaction_status = 'SUCCESS'
AND t.created_at >= NOW() - INTERVAL 24 HOUR
GROUP BY t.customer_id, t.account_id
HAVING total_withdrawn > 200000
ORDER BY total_withdrawn DESC;

-- ============================================================================
-- RULE 7: Suspicious Device Changes
-- New/untrusted device used for high-value transaction
-- ============================================================================
SELECT
    t.transaction_id,
    t.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    t.amount,
    d.device_type,
    d.device_fingerprint,
    d.os,
    d.is_trusted,
    d.first_seen_at,
    TIMESTAMPDIFF(HOUR, d.first_seen_at, NOW()) AS device_age_hours,
    (SELECT COUNT(DISTINCT device_id) FROM devices WHERE customer_id = t.customer_id) AS total_devices
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
JOIN devices d ON t.device_id = d.device_id
WHERE d.is_trusted = FALSE
AND t.amount > 10000
AND t.created_at >= NOW() - INTERVAL 24 HOUR
ORDER BY t.amount DESC;

-- ============================================================================
-- COMPOSITE: Fraud Risk Score Calculation Query
-- Combines all rules into a weighted score
-- ============================================================================
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.risk_rating AS current_rating,
    -- Rule weights
    COALESCE(failed.score, 0) AS failed_txn_score,
    COALESCE(highval.score, 0) AS high_value_score,
    COALESCE(midnight.score, 0) AS midnight_score,
    COALESCE(velocity.score, 0) AS velocity_score,
    -- Composite
    LEAST(
        COALESCE(failed.score, 0) +
        COALESCE(highval.score, 0) +
        COALESCE(midnight.score, 0) +
        COALESCE(velocity.score, 0), 100
    ) AS composite_fraud_score
FROM customers c
LEFT JOIN (
    SELECT customer_id, LEAST(COUNT(*) * 8, 25) AS score
    FROM transactions WHERE transaction_status = 'FAILED'
    AND created_at >= NOW() - INTERVAL 24 HOUR
    GROUP BY customer_id
) failed ON c.customer_id = failed.customer_id
LEFT JOIN (
    SELECT customer_id, LEAST(COUNT(*) * 10, 20) AS score
    FROM transactions WHERE amount > 50000
    AND created_at >= NOW() - INTERVAL 24 HOUR
    GROUP BY customer_id
) highval ON c.customer_id = highval.customer_id
LEFT JOIN (
    SELECT customer_id, LEAST(COUNT(*) * 5, 15) AS score
    FROM transactions WHERE HOUR(created_at) BETWEEN 0 AND 4
    AND created_at >= NOW() - INTERVAL 7 DAY
    GROUP BY customer_id
) midnight ON c.customer_id = midnight.customer_id
LEFT JOIN (
    SELECT customer_id, LEAST(COUNT(*) * 4, 20) AS score
    FROM transactions WHERE created_at >= NOW() - INTERVAL 1 HOUR
    GROUP BY customer_id HAVING COUNT(*) > 10
) velocity ON c.customer_id = velocity.customer_id
HAVING composite_fraud_score > 0
ORDER BY composite_fraud_score DESC;
