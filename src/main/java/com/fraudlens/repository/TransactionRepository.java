package com.fraudlens.repository;

import com.fraudlens.entity.Transaction;
import com.fraudlens.enums.TransactionStatus;
import com.fraudlens.enums.TransactionType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface TransactionRepository extends JpaRepository<Transaction, Long> {

    Page<Transaction> findByCustomer_CustomerId(Long customerId, Pageable pageable);

    Page<Transaction> findByTransactionStatus(TransactionStatus status, Pageable pageable);

    List<Transaction> findByCustomer_CustomerIdAndCreatedAtAfter(Long customerId, LocalDateTime after);

    // Failed transactions in time window for a customer
    @Query("SELECT t FROM Transaction t WHERE t.customer.customerId = :customerId " +
           "AND t.transactionStatus = 'FAILED' AND t.createdAt >= :since ORDER BY t.createdAt DESC")
    List<Transaction> findRecentFailedTransactions(@Param("customerId") Long customerId,
                                                    @Param("since") LocalDateTime since);

    // High-value transactions in time window
    @Query("SELECT t FROM Transaction t WHERE t.amount > :threshold AND t.createdAt >= :since")
    List<Transaction> findHighValueTransactions(@Param("threshold") BigDecimal threshold,
                                                @Param("since") LocalDateTime since);

    // Count by status since time
    long countByTransactionStatusAndCreatedAtAfter(TransactionStatus status, LocalDateTime since);

    // Total amount since time
    @Query("SELECT COALESCE(SUM(t.amount), 0) FROM Transaction t WHERE t.transactionStatus = 'SUCCESS' AND t.createdAt >= :since")
    BigDecimal sumSuccessfulAmountSince(@Param("since") LocalDateTime since);

    // Last N transactions
    List<Transaction> findTop50ByOrderByCreatedAtDesc();

    // Customer transactions in a city within time window
    @Query("SELECT t FROM Transaction t WHERE t.customer.customerId = :customerId " +
           "AND t.createdAt >= :since ORDER BY t.createdAt DESC")
    List<Transaction> findRecentByCustomer(@Param("customerId") Long customerId,
                                           @Param("since") LocalDateTime since);

    // Count total transactions
    long countByCreatedAtAfter(LocalDateTime since);

    // Withdrawals by account in time window
    @Query("SELECT COALESCE(SUM(t.amount), 0) FROM Transaction t WHERE t.account.accountId = :accountId " +
           "AND t.transactionType = 'WITHDRAWAL' AND t.transactionStatus = 'SUCCESS' AND t.createdAt >= :since")
    BigDecimal sumWithdrawalsByAccount(@Param("accountId") Long accountId,
                                       @Param("since") LocalDateTime since);
}
