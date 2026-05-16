package com.fraudlens.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fraudlens.entity.FraudAlert;
import com.fraudlens.entity.Transaction;
import com.fraudlens.enums.FraudSeverity;
import com.fraudlens.repository.DeviceRepository;
import com.fraudlens.repository.FraudAlertRepository;
import com.fraudlens.repository.TransactionRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Slf4j
public class FraudDetectionService {

    private final TransactionRepository transactionRepository;
    private final FraudAlertRepository fraudAlertRepository;
    private final DeviceRepository deviceRepository;
    private final ObjectMapper objectMapper;

    @Value("${fraudlens.fraud-detection.high-value-threshold:50000}")
    private BigDecimal highValueThreshold;

    @Value("${fraudlens.fraud-detection.midnight-start-hour:0}")
    private int midnightStartHour;

    @Value("${fraudlens.fraud-detection.midnight-end-hour:5}")
    private int midnightEndHour;

    @Value("${fraudlens.fraud-detection.location-switch-window-minutes:30}")
    private int locationSwitchWindowMinutes;

    @Value("${fraudlens.fraud-detection.velocity-window-minutes:60}")
    private int velocityWindowMinutes;

    @Value("${fraudlens.fraud-detection.velocity-threshold:15}")
    private int velocityThreshold;

    @Value("${fraudlens.fraud-detection.excessive-withdrawal-limit:200000}")
    private BigDecimal excessiveWithdrawalLimit;

    @Value("${fraudlens.fraud-detection.score-threshold-low:15}")
    private int scoreThresholdLow;

    @Value("${fraudlens.fraud-detection.score-threshold-medium:30}")
    private int scoreThresholdMedium;

    @Value("${fraudlens.fraud-detection.score-threshold-high:60}")
    private int scoreThresholdHigh;

    /**
     * Analyzes a transaction against 7 rules to determine fraud risk.
     * Generates alerts if the composite score crosses thresholds.
     */
    @Transactional
    public void analyzeTransaction(Transaction txn) {
        BigDecimal totalScore = BigDecimal.ZERO;
        Map<String, Object> triggeredRules = new HashMap<>();

        try {
            // Rule 1: Multiple Failed Transactions (Wait, this requires checking past txns, let's simplify for real-time)
            // If the current txn is failed, check if there are 2 more failed in last 5 mins
            if ("FAILED".equals(txn.getTransactionStatus().name())) {
                LocalDateTime fiveMinsAgo = txn.getCreatedAt().minusMinutes(5);
                List<Transaction> recentFailed = transactionRepository.findRecentFailedTransactions(
                        txn.getCustomer().getCustomerId(), fiveMinsAgo);
                if (recentFailed.size() >= 3) {
                    totalScore = totalScore.add(BigDecimal.valueOf(25));
                    triggeredRules.put("MULTIPLE_FAILED_TXNS", "3+ failed transactions in 5 minutes");
                }
            }

            // Rule 2: High Value Transaction
            if (txn.getAmount().compareTo(highValueThreshold) > 0) {
                totalScore = totalScore.add(BigDecimal.valueOf(20));
                triggeredRules.put("HIGH_VALUE_TXN", "Amount " + txn.getAmount() + " > " + highValueThreshold);
            }

            // Rule 3: Midnight Activity
            int hour = txn.getCreatedAt().getHour();
            if (hour >= midnightStartHour && hour <= midnightEndHour) {
                totalScore = totalScore.add(BigDecimal.valueOf(15));
                triggeredRules.put("MIDNIGHT_ACTIVITY", "Transaction at " + hour + "h");
            }

            // Rule 4: Rapid Location Switch
            LocalDateTime locationWindow = txn.getCreatedAt().minusMinutes(locationSwitchWindowMinutes);
            List<Transaction> recentTxns = transactionRepository.findRecentByCustomer(
                    txn.getCustomer().getCustomerId(), locationWindow);

            for (Transaction pastTxn : recentTxns) {
                if (!pastTxn.getTransactionId().equals(txn.getTransactionId()) &&
                    pastTxn.getLocationCity() != null && txn.getLocationCity() != null &&
                    !pastTxn.getLocationCity().equals(txn.getLocationCity())) {
                    totalScore = totalScore.add(BigDecimal.valueOf(30));
                    triggeredRules.put("RAPID_LOCATION_SWITCH", "Switch from " + pastTxn.getLocationCity() + " to " + txn.getLocationCity());
                    break; // Count once
                }
            }

            // Rule 5: Abnormal Spike (Velocity)
            LocalDateTime velocityWindow = txn.getCreatedAt().minusMinutes(velocityWindowMinutes);
            long recentCount = recentTxns.stream()
                    .filter(t -> t.getCreatedAt().isAfter(velocityWindow))
                    .count();
            if (recentCount > velocityThreshold) {
                totalScore = totalScore.add(BigDecimal.valueOf(20));
                triggeredRules.put("VELOCITY_ANOMALY", recentCount + " txns in " + velocityWindowMinutes + " mins");
            }

            // Rule 6: Excessive Withdrawals
            if ("WITHDRAWAL".equals(txn.getTransactionType().name()) && "SUCCESS".equals(txn.getTransactionStatus().name())) {
                LocalDateTime withdrawalWindow = txn.getCreatedAt().minusHours(24);
                BigDecimal withdrawn24h = transactionRepository.sumWithdrawalsByAccount(
                        txn.getAccount().getAccountId(), withdrawalWindow);
                // Add current txn amount as it might not be committed/summed yet if we use read uncommitted, but JPA usually hasn't flushed
                withdrawn24h = withdrawn24h.add(txn.getAmount());

                if (withdrawn24h.compareTo(excessiveWithdrawalLimit) > 0) {
                    totalScore = totalScore.add(BigDecimal.valueOf(25));
                    triggeredRules.put("EXCESSIVE_WITHDRAWAL", "Withdrawn " + withdrawn24h + " in 24h > " + excessiveWithdrawalLimit);
                }
            }

            // Rule 7: Suspicious Device
            if (txn.getDevice() != null && !txn.getDevice().getIsTrusted()) {
                long untrustedCount = deviceRepository.countByCustomer_CustomerIdAndIsTrustedFalse(txn.getCustomer().getCustomerId());
                if (untrustedCount > 1 || txn.getAmount().compareTo(BigDecimal.valueOf(10000)) > 0) {
                    totalScore = totalScore.add(BigDecimal.valueOf(15));
                    triggeredRules.put("SUSPICIOUS_DEVICE", "Untrusted device used for txn");
                }
            }

            // Also consider the base simulator score if we injected fraud
            if (txn.getFraudScore() != null && txn.getFraudScore().compareTo(BigDecimal.ZERO) > 0) {
                 totalScore = totalScore.add(txn.getFraudScore());
            }

            // Cap score at 100
            totalScore = totalScore.min(BigDecimal.valueOf(100));

            // Update transaction with final score
            txn.setFraudScore(totalScore);
            transactionRepository.save(txn);

            // Generate Alert if necessary
            if (!triggeredRules.isEmpty() && totalScore.compareTo(BigDecimal.valueOf(scoreThresholdLow)) >= 0) {
                createAlert(txn, totalScore, triggeredRules);
            }

        } catch (Exception e) {
            log.error("Error analyzing transaction {}: {}", txn.getTransactionId(), e.getMessage(), e);
        }
    }

    private void createAlert(Transaction txn, BigDecimal score, Map<String, Object> rules) throws Exception {
        FraudSeverity severity = FraudSeverity.LOW;
        if (score.compareTo(BigDecimal.valueOf(scoreThresholdHigh)) >= 0) {
            severity = FraudSeverity.CRITICAL;
        } else if (score.compareTo(BigDecimal.valueOf(scoreThresholdMedium)) >= 0) {
            severity = FraudSeverity.HIGH;
        } else if (score.compareTo(BigDecimal.valueOf(20)) >= 0) {
            severity = FraudSeverity.MEDIUM;
        }

        // Just take the first rule as the primary triggered rule name for the column
        String primaryRule = rules.keySet().iterator().next();

        FraudAlert alert = FraudAlert.builder()
                .transaction(txn)
                .customer(txn.getCustomer())
                .account(txn.getAccount())
                .ruleTriggered(primaryRule)
                .severity(severity)
                .fraudScore(score)
                .description("Triggered rules: " + String.join(", ", rules.keySet()))
                .alertDetails(objectMapper.writeValueAsString(rules))
                .status(FraudAlert.AlertStatus.OPEN)
                .build();

        fraudAlertRepository.save(alert);
        log.warn("🚨 FRAUD ALERT GENERATED: Customer {}, Txn {}, Score {}, Severity {}, Rules: {}",
                txn.getCustomer().getCustomerId(), txn.getTransactionId(), score, severity, rules.keySet());
    }
}
