package com.fraudlens.dto.response;

import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class TransactionResponse {

    private Long transactionId;
    private Long customerId;
    private String customerName;
    private Long accountId;
    private String accountNumber;
    private BigDecimal amount;
    private String transactionType;
    private String paymentMethod;
    private String transactionStatus;
    private BigDecimal fraudScore;
    private String riskLabel;
    private String merchantName;
    private String merchantCategory;
    private String locationCity;
    private String locationState;
    private String channel;
    private String deviceType;
    private String ipAddress;
    private String referenceId;
    private String description;
    private LocalDateTime createdAt;
}
