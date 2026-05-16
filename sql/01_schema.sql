-- ============================================================================
-- FraudLens – Database Schema
-- Real-Time Banking Transaction Intelligence & Fraud Monitoring Platform
-- ============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

CREATE DATABASE IF NOT EXISTS fraudlens
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE fraudlens;

-- ============================================================================
-- 1. BRANCHES
-- ============================================================================

CREATE TABLE IF NOT EXISTS branches (
    branch_id       BIGINT          AUTO_INCREMENT PRIMARY KEY,
    branch_name     VARCHAR(255)    NOT NULL,
    branch_code     VARCHAR(20)     NOT NULL UNIQUE,
    city            VARCHAR(100)    NOT NULL,
    state           VARCHAR(100)    NOT NULL,
    ifsc_code       VARCHAR(11)     NOT NULL UNIQUE,
    manager_name    VARCHAR(200),
    contact_phone   VARCHAR(20),
    is_active       BOOLEAN         DEFAULT TRUE,
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_branch_city (city),
    INDEX idx_branch_state (state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 2. CUSTOMERS
-- ============================================================================

CREATE TABLE IF NOT EXISTS customers (
    customer_id     BIGINT          AUTO_INCREMENT PRIMARY KEY,
    first_name      VARCHAR(100)    NOT NULL,
    last_name       VARCHAR(100)    NOT NULL,
    email           VARCHAR(255)    NOT NULL UNIQUE,
    phone           VARCHAR(20),
    date_of_birth   DATE,
    gender          ENUM('MALE','FEMALE','OTHER') DEFAULT 'MALE',
    pan_number      VARCHAR(10)     UNIQUE,
    aadhar_hash     VARCHAR(64),
    kyc_status      ENUM('VERIFIED','PENDING','REJECTED') DEFAULT 'PENDING',
    risk_rating     ENUM('LOW','MEDIUM','HIGH','CRITICAL') DEFAULT 'LOW',
    occupation      VARCHAR(100),
    annual_income   DECIMAL(15,2),
    city            VARCHAR(100),
    state           VARCHAR(100),
    country         VARCHAR(100)    DEFAULT 'India',
    pin_code        VARCHAR(10),
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_customer_name (last_name, first_name),
    INDEX idx_customer_city (city),
    INDEX idx_customer_risk (risk_rating),
    INDEX idx_customer_kyc (kyc_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 3. ACCOUNTS
-- ============================================================================

CREATE TABLE IF NOT EXISTS accounts (
    account_id      BIGINT          AUTO_INCREMENT PRIMARY KEY,
    customer_id     BIGINT          NOT NULL,
    account_number  VARCHAR(20)     NOT NULL UNIQUE,
    account_type    ENUM('SAVINGS','CURRENT','CREDIT_CARD','LOAN','SALARY') NOT NULL,
    balance         DECIMAL(15,2)   DEFAULT 0.00,
    currency        VARCHAR(3)      DEFAULT 'INR',
    branch_id       BIGINT          NOT NULL,
    status          ENUM('ACTIVE','FROZEN','CLOSED','DORMANT') DEFAULT 'ACTIVE',
    daily_limit     DECIMAL(15,2)   DEFAULT 200000.00,
    opened_at       TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_account_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_account_branch FOREIGN KEY (branch_id) REFERENCES branches(branch_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_account_customer (customer_id),
    INDEX idx_account_type (account_type),
    INDEX idx_account_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 4. MERCHANTS
-- ============================================================================

CREATE TABLE IF NOT EXISTS merchants (
    merchant_id         BIGINT          AUTO_INCREMENT PRIMARY KEY,
    merchant_name       VARCHAR(255)    NOT NULL,
    merchant_category   VARCHAR(100)    NOT NULL,
    mcc_code            VARCHAR(10)     NOT NULL,
    city                VARCHAR(100),
    state               VARCHAR(100),
    risk_level          ENUM('LOW','MEDIUM','HIGH') DEFAULT 'LOW',
    total_transactions  BIGINT          DEFAULT 0,
    total_fraud_flags   BIGINT          DEFAULT 0,
    is_active           BOOLEAN         DEFAULT TRUE,
    registered_at       TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_merchant_category (merchant_category),
    INDEX idx_merchant_mcc (mcc_code),
    INDEX idx_merchant_risk (risk_level),
    INDEX idx_merchant_city (city)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 5. DEVICES
-- ============================================================================

CREATE TABLE IF NOT EXISTS devices (
    device_id           BIGINT          AUTO_INCREMENT PRIMARY KEY,
    customer_id         BIGINT          NOT NULL,
    device_type         ENUM('MOBILE','DESKTOP','TABLET','ATM','POS') NOT NULL,
    device_fingerprint  VARCHAR(255)    NOT NULL,
    device_model        VARCHAR(100),
    os                  VARCHAR(50),
    browser             VARCHAR(50),
    is_trusted          BOOLEAN         DEFAULT FALSE,
    first_seen_at       TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    last_seen_at        TIMESTAMP       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_device_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_device_customer (customer_id),
    INDEX idx_device_fingerprint (device_fingerprint),
    UNIQUE INDEX idx_device_unique (customer_id, device_fingerprint)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 6. TRANSACTIONS (highest-volume table)
-- ============================================================================

CREATE TABLE IF NOT EXISTS transactions (
    transaction_id      BIGINT          AUTO_INCREMENT PRIMARY KEY,
    customer_id         BIGINT          NOT NULL,
    account_id          BIGINT          NOT NULL,
    merchant_id         BIGINT          NULL,
    amount              DECIMAL(15,2)   NOT NULL,
    transaction_type    ENUM('DEPOSIT','WITHDRAWAL','TRANSFER','CARD_PAYMENT','UPI_PAYMENT') NOT NULL,
    payment_method      ENUM('DEBIT_CARD','CREDIT_CARD','UPI','NEFT','IMPS','RTGS','CASH','NET_BANKING') NOT NULL,
    transaction_status  ENUM('SUCCESS','FAILED','PENDING','REVERSED') DEFAULT 'PENDING',
    fraud_score         DECIMAL(5,2)    DEFAULT 0.00,
    device_id           BIGINT          NULL,
    ip_address          VARCHAR(45),
    location_city       VARCHAR(100),
    location_state      VARCHAR(100),
    latitude            DECIMAL(10,7),
    longitude           DECIMAL(10,7),
    channel             ENUM('MOBILE_APP','WEB','ATM','POS','BRANCH') DEFAULT 'MOBILE_APP',
    reference_id        VARCHAR(50),
    description         VARCHAR(500),
    created_at          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_txn_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_txn_account FOREIGN KEY (account_id) REFERENCES accounts(account_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_txn_merchant FOREIGN KEY (merchant_id) REFERENCES merchants(merchant_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_txn_device FOREIGN KEY (device_id) REFERENCES devices(device_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_txn_customer_date (customer_id, created_at DESC),
    INDEX idx_txn_account_date (account_id, created_at DESC),
    INDEX idx_txn_status (transaction_status),
    INDEX idx_txn_fraud_score (fraud_score DESC),
    INDEX idx_txn_type_date (transaction_type, created_at),
    INDEX idx_txn_location (location_city, location_state),
    INDEX idx_txn_payment_method (payment_method),
    INDEX idx_txn_created_at (created_at DESC),
    INDEX idx_txn_merchant (merchant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 7. FRAUD ALERTS
-- ============================================================================

CREATE TABLE IF NOT EXISTS fraud_alerts (
    alert_id            BIGINT          AUTO_INCREMENT PRIMARY KEY,
    transaction_id      BIGINT          NOT NULL,
    customer_id         BIGINT          NOT NULL,
    account_id          BIGINT          NOT NULL,
    rule_triggered      VARCHAR(255)    NOT NULL,
    severity            ENUM('LOW','MEDIUM','HIGH','CRITICAL') NOT NULL,
    fraud_score         DECIMAL(5,2)    NOT NULL,
    description         TEXT,
    alert_details       JSON,
    status              ENUM('OPEN','INVESTIGATING','RESOLVED','FALSE_POSITIVE','ESCALATED') DEFAULT 'OPEN',
    assigned_to         VARCHAR(100),
    resolution_notes    TEXT,
    created_at          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    resolved_at         TIMESTAMP       NULL,
    updated_at          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_alert_transaction FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_alert_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_alert_account FOREIGN KEY (account_id) REFERENCES accounts(account_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_alert_customer_date (customer_id, created_at DESC),
    INDEX idx_alert_severity (severity),
    INDEX idx_alert_status (status),
    INDEX idx_alert_rule (rule_triggered),
    INDEX idx_alert_severity_status (severity, status),
    INDEX idx_alert_created_at (created_at DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
