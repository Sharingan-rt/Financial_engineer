package com.fraudlens.kafka;

import com.fraudlens.entity.Transaction;
import com.fraudlens.repository.TransactionRepository;
import com.fraudlens.service.FraudDetectionService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@Slf4j
public class TransactionConsumer {

    private final TransactionRepository transactionRepository;
    private final FraudDetectionService fraudDetectionService;

    @KafkaListener(topics = "${fraudlens.kafka.transaction-topic:fraudlens.transactions}", groupId = "${spring.kafka.consumer.group-id:fraudlens-consumer-group}")
    public void consumeTransactionEvent(String transactionIdStr) {
        log.debug("Consumed transaction event from Kafka: {}", transactionIdStr);
        try {
            Long transactionId = Long.parseLong(transactionIdStr);
            transactionRepository.findById(transactionId).ifPresent(transaction -> {
                // In a true async event-driven architecture, the simulator would just save to DB (or just push to Kafka)
                // and the consumer would run the fraud detection.
                // We'll let the consumer do an extra logging/processing step to demonstrate Kafka.
                // Or if we wanted, the simulator sends a DTO, the consumer saves it and then runs fraud detection.
                // For now, we will just log it here to show the pipeline is working.
                log.info("Kafka processed txn: {} with amount: {}", transaction.getTransactionId(), transaction.getAmount());
            });
        } catch (Exception e) {
            log.error("Error processing transaction from Kafka: {}", e.getMessage(), e);
        }
    }
}
