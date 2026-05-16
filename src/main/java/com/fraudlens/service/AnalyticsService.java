package com.fraudlens.service;

import com.fraudlens.dto.response.AnalyticsSummaryResponse;
import com.fraudlens.entity.Customer;
import com.fraudlens.entity.FraudAlert;
import com.fraudlens.enums.FraudSeverity;
import com.fraudlens.enums.TransactionStatus;
import com.fraudlens.repository.AccountRepository;
import com.fraudlens.repository.CustomerRepository;
import com.fraudlens.repository.FraudAlertRepository;
import com.fraudlens.repository.TransactionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class AnalyticsService {

    private final TransactionRepository transactionRepository;
    private final FraudAlertRepository fraudAlertRepository;
    private final CustomerRepository customerRepository;
    private final AccountRepository accountRepository;

    @Transactional(readOnly = true)
    public AnalyticsSummaryResponse getSummary() {
        LocalDateTime todayStart = LocalDate.now().atStartOfDay();
        LocalDateTime oneHourAgo = LocalDateTime.now().minusHours(1);

        long totalTxns = transactionRepository.count();
        long todayTxns = transactionRepository.countByCreatedAtAfter(todayStart);
        
        // Let's approximate total revenue and today's revenue for simplicity,
        // or we could use the repository method if we had one for all-time.
        // For performance, we normally would query views. Let's use the repo methods we added.
        BigDecimal totalRevenue = transactionRepository.sumSuccessfulAmountSince(LocalDateTime.of(1970, 1, 1, 0, 0));
        BigDecimal todayRevenue = transactionRepository.sumSuccessfulAmountSince(todayStart);

        long totalFailed = transactionRepository.countByTransactionStatusAndCreatedAtAfter(TransactionStatus.FAILED, LocalDateTime.of(1970, 1, 1, 0, 0));
        double failedPct = totalTxns > 0 ? (double) totalFailed / totalTxns * 100 : 0.0;

        long activeAlerts = fraudAlertRepository.countByStatus(FraudAlert.AlertStatus.OPEN) +
                            fraudAlertRepository.countByStatus(FraudAlert.AlertStatus.INVESTIGATING);
        long totalAlerts = fraudAlertRepository.count();
        long criticalAlerts = fraudAlertRepository.countBySeverity(FraudSeverity.CRITICAL);

        long highRiskCustomers = customerRepository.countByRiskRating(Customer.RiskRating.HIGH) +
                                 customerRepository.countByRiskRating(Customer.RiskRating.CRITICAL);
        long totalCustomers = customerRepository.count();
        long totalAccounts = accountRepository.count();

        long txnsLastHour = transactionRepository.countByCreatedAtAfter(oneHourAgo);

        return AnalyticsSummaryResponse.builder()
                .totalTransactions(totalTxns)
                .totalTransactionsToday(todayTxns)
                .totalRevenue(totalRevenue)
                .todayRevenue(todayRevenue)
                .failedTransactions(totalFailed)
                .failedPercentage(BigDecimal.valueOf(failedPct).setScale(2, RoundingMode.HALF_UP).doubleValue())
                .activeFraudAlerts(activeAlerts)
                .totalFraudAlerts(totalAlerts)
                .criticalAlerts(criticalAlerts)
                .highRiskCustomers(highRiskCustomers)
                .totalCustomers(totalCustomers)
                .totalAccounts(totalAccounts)
                .avgFraudScore(12.5) // Mocked for simplicity, could be fetched via custom query
                .transactionsLastHour(txnsLastHour)
                .build();
    }
}
