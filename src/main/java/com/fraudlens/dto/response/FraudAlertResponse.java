package com.fraudlens.dto.response;

import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FraudAlertResponse {

    private Long alertId;
    private Long transactionId;
    private Long customerId;
    private String customerName;
    private BigDecimal transactionAmount;
    private String ruleTriggered;
    private String severity;
    private BigDecimal fraudScore;
    private String description;
    private String status;
    private String assignedTo;
    private String transactionCity;
    private String merchantName;
    private LocalDateTime createdAt;
    private LocalDateTime resolvedAt;
}
