package com.fraudlens.service;

import com.fraudlens.dto.response.TransactionResponse;
import com.fraudlens.entity.Transaction;
import com.fraudlens.exception.ResourceNotFoundException;
import com.fraudlens.repository.TransactionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class TransactionService {

    private final TransactionRepository transactionRepository;

    @Transactional(readOnly = true)
    public Page<TransactionResponse> getTransactions(Pageable pageable) {
        return transactionRepository.findAll(pageable).map(this::mapToResponse);
    }

    @Transactional(readOnly = true)
    public TransactionResponse getTransaction(Long id) {
        Transaction transaction = transactionRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Transaction", "id", id));
        return mapToResponse(transaction);
    }

    @Transactional(readOnly = true)
    public List<TransactionResponse> getRecentTransactions() {
        return transactionRepository.findTop50ByOrderByCreatedAtDesc().stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    private TransactionResponse mapToResponse(Transaction txn) {
        String riskLabel = "LOW RISK";
        if (txn.getFraudScore() != null) {
            if (txn.getFraudScore().doubleValue() > 60) riskLabel = "HIGH RISK";
            else if (txn.getFraudScore().doubleValue() > 30) riskLabel = "MEDIUM RISK";
        }

        return TransactionResponse.builder()
                .transactionId(txn.getTransactionId())
                .customerId(txn.getCustomer().getCustomerId())
                .customerName(txn.getCustomer().getFirstName() + " " + txn.getCustomer().getLastName())
                .accountId(txn.getAccount().getAccountId())
                .accountNumber(txn.getAccount().getAccountNumber())
                .amount(txn.getAmount())
                .transactionType(txn.getTransactionType().name())
                .paymentMethod(txn.getPaymentMethod().name())
                .transactionStatus(txn.getTransactionStatus().name())
                .fraudScore(txn.getFraudScore())
                .riskLabel(riskLabel)
                .merchantName(txn.getMerchant() != null ? txn.getMerchant().getMerchantName() : "N/A")
                .merchantCategory(txn.getMerchant() != null ? txn.getMerchant().getMerchantCategory() : "N/A")
                .locationCity(txn.getLocationCity())
                .locationState(txn.getLocationState())
                .channel(txn.getChannel().name())
                .deviceType(txn.getDevice() != null ? txn.getDevice().getDeviceType().name() : "N/A")
                .ipAddress(txn.getIpAddress())
                .referenceId(txn.getReferenceId())
                .description(txn.getDescription())
                .createdAt(txn.getCreatedAt())
                .build();
    }
}
