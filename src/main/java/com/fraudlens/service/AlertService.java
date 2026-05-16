package com.fraudlens.service;

import com.fraudlens.dto.response.FraudAlertResponse;
import com.fraudlens.entity.FraudAlert;
import com.fraudlens.exception.ResourceNotFoundException;
import com.fraudlens.repository.FraudAlertRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class AlertService {

    private final FraudAlertRepository fraudAlertRepository;

    @Transactional(readOnly = true)
    public Page<FraudAlertResponse> getAlerts(Pageable pageable) {
        return fraudAlertRepository.findAll(pageable).map(this::mapToResponse);
    }

    @Transactional(readOnly = true)
    public List<FraudAlertResponse> getActiveAlerts() {
        return fraudAlertRepository.findActiveAlerts().stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    @Transactional
    public FraudAlertResponse resolveAlert(Long id, String notes) {
        FraudAlert alert = fraudAlertRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("FraudAlert", "id", id));
        
        alert.setStatus(FraudAlert.AlertStatus.RESOLVED);
        alert.setResolutionNotes(notes);
        alert.setResolvedAt(LocalDateTime.now());
        
        alert = fraudAlertRepository.save(alert);
        return mapToResponse(alert);
    }

    private FraudAlertResponse mapToResponse(FraudAlert alert) {
        return FraudAlertResponse.builder()
                .alertId(alert.getAlertId())
                .transactionId(alert.getTransaction().getTransactionId())
                .customerId(alert.getCustomer().getCustomerId())
                .customerName(alert.getCustomer().getFirstName() + " " + alert.getCustomer().getLastName())
                .transactionAmount(alert.getTransaction().getAmount())
                .ruleTriggered(alert.getRuleTriggered())
                .severity(alert.getSeverity().name())
                .fraudScore(alert.getFraudScore())
                .description(alert.getDescription())
                .status(alert.getStatus().name())
                .assignedTo(alert.getAssignedTo())
                .transactionCity(alert.getTransaction().getLocationCity())
                .merchantName(alert.getTransaction().getMerchant() != null ? 
                        alert.getTransaction().getMerchant().getMerchantName() : "N/A")
                .createdAt(alert.getCreatedAt())
                .resolvedAt(alert.getResolvedAt())
                .build();
    }
}
