package com.fraudlens.repository;

import com.fraudlens.entity.FraudAlert;
import com.fraudlens.enums.FraudSeverity;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface FraudAlertRepository extends JpaRepository<FraudAlert, Long> {

    Page<FraudAlert> findByStatusIn(List<FraudAlert.AlertStatus> statuses, Pageable pageable);

    List<FraudAlert> findByCustomer_CustomerId(Long customerId);

    List<FraudAlert> findBySeverityAndStatus(FraudSeverity severity, FraudAlert.AlertStatus status);

    long countByStatus(FraudAlert.AlertStatus status);

    long countBySeverity(FraudSeverity severity);

    @Query("SELECT fa FROM FraudAlert fa WHERE fa.status IN ('OPEN', 'INVESTIGATING') " +
           "ORDER BY fa.severity DESC, fa.createdAt DESC")
    List<FraudAlert> findActiveAlerts();

    @Query("SELECT fa FROM FraudAlert fa WHERE fa.customer.customerId = :customerId " +
           "AND fa.ruleTriggered = :rule AND fa.createdAt >= :since")
    List<FraudAlert> findRecentAlertsByRule(@Param("customerId") Long customerId,
                                            @Param("rule") String rule,
                                            @Param("since") LocalDateTime since);

    long countByCreatedAtAfter(LocalDateTime since);
}
