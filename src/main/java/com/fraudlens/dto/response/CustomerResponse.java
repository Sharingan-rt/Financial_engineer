package com.fraudlens.dto.response;

import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CustomerResponse {

    private Long customerId;
    private String firstName;
    private String lastName;
    private String email;
    private String phone;
    private String kycStatus;
    private String riskRating;
    private String occupation;
    private BigDecimal annualIncome;
    private String city;
    private String state;
    private Long totalTransactions;
    private BigDecimal totalSpent;
    private Long fraudAlertCount;
    private LocalDateTime lastTransactionAt;
}
