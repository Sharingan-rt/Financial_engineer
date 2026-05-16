package com.fraudlens.dto.response;

import lombok.*;
import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AnalyticsSummaryResponse {

    private long totalTransactions;
    private long totalTransactionsToday;
    private BigDecimal totalRevenue;
    private BigDecimal todayRevenue;
    private long failedTransactions;
    private double failedPercentage;
    private long activeFraudAlerts;
    private long totalFraudAlerts;
    private long criticalAlerts;
    private long highRiskCustomers;
    private long totalCustomers;
    private long totalAccounts;
    private double avgFraudScore;
    private long transactionsLastHour;
}
