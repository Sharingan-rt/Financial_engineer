package com.fraudlens.kafka;

import com.fraudlens.entity.Transaction;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@Slf4j
public class TransactionProducer {

    private final KafkaTemplate<String, Object> kafkaTemplate;

    @Value("${fraudlens.kafka.transaction-topic:fraudlens.transactions}")
    private String transactionTopic;

    public void sendTransaction(Transaction transaction) {
        log.debug("Producing transaction to Kafka: {}", transaction.getTransactionId());
        // For simplicity we could send the entity directly if it is properly serializable,
        // but typically a DTO is sent. We will stick to the DTO for kafka.
        // Actually, to keep it simple, if we just want to show Kafka integration,
        // we can send the transaction ID, and the consumer fetches it.
        kafkaTemplate.send(transactionTopic, transaction.getTransactionId().toString(), transaction.getTransactionId().toString());
    }
}
