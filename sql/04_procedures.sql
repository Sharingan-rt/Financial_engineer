-- FraudLens – Stored Procedures
USE fraudlens;

DELIMITER //

-- ============================================================================
-- SP 1: Detect Rapid Location Switching
-- Flags customers who transacted from different cities within 30 minutes
-- ============================================================================
CREATE PROCEDURE sp_detect_rapid_location_switch(IN lookback_minutes INT)
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_txn_id BIGINT;
    DECLARE v_cust_id BIGINT;
    DECLARE v_acct_id BIGINT;
    DECLARE v_score DECIMAL(5,2);
    DECLARE v_city1 VARCHAR(100);
    DECLARE v_city2 VARCHAR(100);

    DECLARE cur CURSOR FOR
        SELECT t1.transaction_id, t1.customer_id, t1.account_id,
               t1.fraud_score, t1.location_city, t2.location_city
        FROM transactions t1
        JOIN transactions t2 ON t1.customer_id = t2.customer_id
            AND t1.transaction_id != t2.transaction_id
            AND ABS(TIMESTAMPDIFF(MINUTE, t1.created_at, t2.created_at)) <= lookback_minutes
            AND t1.location_city != t2.location_city
            AND t1.created_at > t2.created_at
        WHERE t1.created_at >= NOW() - INTERVAL lookback_minutes MINUTE
        AND NOT EXISTS (
            SELECT 1 FROM fraud_alerts fa
            WHERE fa.transaction_id = t1.transaction_id
            AND fa.rule_triggered = 'RAPID_LOCATION_SWITCH'
        );

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_txn_id, v_cust_id, v_acct_id, v_score, v_city1, v_city2;
        IF done THEN LEAVE read_loop; END IF;

        INSERT INTO fraud_alerts (transaction_id, customer_id, account_id, rule_triggered,
            severity, fraud_score, description, status)
        VALUES (v_txn_id, v_cust_id, v_acct_id, 'RAPID_LOCATION_SWITCH',
            CASE WHEN v_score > 60 THEN 'CRITICAL'
                 WHEN v_score > 40 THEN 'HIGH'
                 WHEN v_score > 20 THEN 'MEDIUM'
                 ELSE 'LOW' END,
            LEAST(v_score + 30, 100),
            CONCAT('Location switch detected: ', v_city1, ' -> ', v_city2, ' within ', lookback_minutes, ' minutes'),
            'OPEN');

        UPDATE transactions SET fraud_score = LEAST(fraud_score + 30, 100) WHERE transaction_id = v_txn_id;
    END LOOP;
    CLOSE cur;

    SELECT ROW_COUNT() AS alerts_generated;
END //

-- ============================================================================
-- SP 2: Detect Velocity Anomaly
-- Flags accounts with transaction count exceeding threshold in time window
-- ============================================================================
CREATE PROCEDURE sp_detect_velocity_anomaly(IN time_window_minutes INT, IN threshold INT)
BEGIN
    INSERT INTO fraud_alerts (transaction_id, customer_id, account_id, rule_triggered,
        severity, fraud_score, description, status)
    SELECT
        MAX(t.transaction_id),
        t.customer_id,
        t.account_id,
        'VELOCITY_ANOMALY',
        CASE WHEN COUNT(*) > threshold * 3 THEN 'CRITICAL'
             WHEN COUNT(*) > threshold * 2 THEN 'HIGH'
             ELSE 'MEDIUM' END,
        LEAST(COUNT(*) * 10, 100),
        CONCAT(COUNT(*), ' transactions in ', time_window_minutes, ' minutes (threshold: ', threshold, ')'),
        'OPEN'
    FROM transactions t
    WHERE t.created_at >= NOW() - INTERVAL time_window_minutes MINUTE
    AND t.transaction_status IN ('SUCCESS', 'PENDING')
    GROUP BY t.customer_id, t.account_id
    HAVING COUNT(*) >= threshold
    AND NOT EXISTS (
        SELECT 1 FROM fraud_alerts fa
        WHERE fa.customer_id = t.customer_id
        AND fa.rule_triggered = 'VELOCITY_ANOMALY'
        AND fa.created_at >= NOW() - INTERVAL time_window_minutes MINUTE
    );

    SELECT ROW_COUNT() AS alerts_generated;
END //

-- ============================================================================
-- SP 3: Calculate Customer Risk Score
-- Recalculates risk rating based on transaction history and fraud alerts
-- ============================================================================
CREATE PROCEDURE sp_calculate_customer_risk_score(IN p_customer_id BIGINT)
BEGIN
    DECLARE v_total_txns INT DEFAULT 0;
    DECLARE v_failed_txns INT DEFAULT 0;
    DECLARE v_fraud_alerts INT DEFAULT 0;
    DECLARE v_critical_alerts INT DEFAULT 0;
    DECLARE v_avg_fraud_score DECIMAL(5,2) DEFAULT 0;
    DECLARE v_risk_score INT DEFAULT 0;
    DECLARE v_new_rating VARCHAR(10);

    SELECT COUNT(*), SUM(CASE WHEN transaction_status='FAILED' THEN 1 ELSE 0 END),
           COALESCE(AVG(fraud_score), 0)
    INTO v_total_txns, v_failed_txns, v_avg_fraud_score
    FROM transactions WHERE customer_id = p_customer_id;

    SELECT COUNT(*), SUM(CASE WHEN severity IN ('HIGH','CRITICAL') THEN 1 ELSE 0 END)
    INTO v_fraud_alerts, v_critical_alerts
    FROM fraud_alerts WHERE customer_id = p_customer_id AND status != 'FALSE_POSITIVE';

    SET v_risk_score = 0;
    SET v_risk_score = v_risk_score + LEAST(v_fraud_alerts * 15, 40);
    SET v_risk_score = v_risk_score + LEAST(v_critical_alerts * 20, 30);
    SET v_risk_score = v_risk_score + LEAST(ROUND(v_avg_fraud_score / 5), 20);
    IF v_total_txns > 0 THEN
        SET v_risk_score = v_risk_score + LEAST(ROUND(v_failed_txns * 100.0 / v_total_txns), 10);
    END IF;

    SET v_new_rating = CASE
        WHEN v_risk_score >= 70 THEN 'CRITICAL'
        WHEN v_risk_score >= 40 THEN 'HIGH'
        WHEN v_risk_score >= 20 THEN 'MEDIUM'
        ELSE 'LOW' END;

    UPDATE customers SET risk_rating = v_new_rating WHERE customer_id = p_customer_id;

    SELECT p_customer_id AS customer_id, v_risk_score AS computed_score,
           v_new_rating AS new_rating, v_fraud_alerts AS total_alerts,
           v_critical_alerts AS critical_alerts;
END //

-- ============================================================================
-- SP 4: Generate Daily Fraud Report
-- ============================================================================
CREATE PROCEDURE sp_generate_daily_fraud_report(IN report_date DATE)
BEGIN
    SELECT
        report_date AS report_for_date,
        COUNT(*) AS total_alerts,
        SUM(CASE WHEN severity = 'CRITICAL' THEN 1 ELSE 0 END) AS critical_alerts,
        SUM(CASE WHEN severity = 'HIGH' THEN 1 ELSE 0 END) AS high_alerts,
        SUM(CASE WHEN severity = 'MEDIUM' THEN 1 ELSE 0 END) AS medium_alerts,
        SUM(CASE WHEN severity = 'LOW' THEN 1 ELSE 0 END) AS low_alerts,
        SUM(CASE WHEN status = 'RESOLVED' THEN 1 ELSE 0 END) AS resolved,
        SUM(CASE WHEN status = 'OPEN' THEN 1 ELSE 0 END) AS still_open,
        COUNT(DISTINCT customer_id) AS affected_customers,
        AVG(fraud_score) AS avg_fraud_score,
        GROUP_CONCAT(DISTINCT rule_triggered ORDER BY rule_triggered) AS rules_triggered
    FROM fraud_alerts
    WHERE DATE(created_at) = report_date;

    SELECT rule_triggered, COUNT(*) AS trigger_count,
           AVG(fraud_score) AS avg_score
    FROM fraud_alerts
    WHERE DATE(created_at) = report_date
    GROUP BY rule_triggered
    ORDER BY trigger_count DESC;
END //

-- ============================================================================
-- SP 5: Archive Old Transactions
-- Moves transactions older than N days to archive pattern (soft delete)
-- ============================================================================
CREATE PROCEDURE sp_archive_old_transactions(IN retention_days INT)
BEGIN
    DECLARE v_cutoff TIMESTAMP;
    DECLARE v_archived_count INT DEFAULT 0;

    SET v_cutoff = NOW() - INTERVAL retention_days DAY;

    -- In production, this would INSERT INTO transactions_archive SELECT ...
    -- For demo, we just count and report what would be archived
    SELECT COUNT(*) INTO v_archived_count
    FROM transactions
    WHERE created_at < v_cutoff;

    SELECT v_archived_count AS records_to_archive,
           v_cutoff AS cutoff_date,
           retention_days AS retention_days,
           'DRY_RUN - No data moved. In production, records would be moved to transactions_archive table.' AS note;
END //

DELIMITER ;
