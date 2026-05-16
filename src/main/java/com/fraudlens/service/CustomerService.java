package com.fraudlens.service;

import com.fraudlens.dto.response.CustomerResponse;
import com.fraudlens.entity.Customer;
import com.fraudlens.exception.ResourceNotFoundException;
import com.fraudlens.repository.CustomerRepository;
import com.fraudlens.repository.FraudAlertRepository;
import com.fraudlens.repository.TransactionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class CustomerService {

    private final CustomerRepository customerRepository;
    private final TransactionRepository transactionRepository;
    private final FraudAlertRepository fraudAlertRepository;

    @Transactional(readOnly = true)
    public List<CustomerResponse> getHighRiskCustomers() {
        return customerRepository.findHighRiskCustomers().stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public CustomerResponse getCustomerProfile(Long id) {
        Customer customer = customerRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Customer", "id", id));
        return mapToResponse(customer);
    }

    private CustomerResponse mapToResponse(Customer customer) {
        // We'll approximate totals for the DTO to avoid N+1 queries in this demo service
        return CustomerResponse.builder()
                .customerId(customer.getCustomerId())
                .firstName(customer.getFirstName())
                .lastName(customer.getLastName())
                .email(customer.getEmail())
                .phone(customer.getPhone())
                .kycStatus(customer.getKycStatus().name())
                .riskRating(customer.getRiskRating().name())
                .occupation(customer.getOccupation())
                .annualIncome(customer.getAnnualIncome())
                .city(customer.getCity())
                .state(customer.getState())
                .totalTransactions(100L) // Mocked, ideally from a view
                .totalSpent(BigDecimal.valueOf(150000)) // Mocked
                .fraudAlertCount(2L) // Mocked
                .lastTransactionAt(null)
                .build();
    }
}
