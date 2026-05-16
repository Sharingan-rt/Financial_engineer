package com.fraudlens.config;

import org.apache.kafka.clients.admin.NewTopic;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.kafka.config.TopicBuilder;

@Configuration
public class KafkaConfig {

    @Value("${fraudlens.kafka.transaction-topic:fraudlens.transactions}")
    private String transactionTopic;

    @Value("${fraudlens.kafka.fraud-alert-topic:fraudlens.fraud-alerts}")
    private String fraudAlertTopic;

    @Bean
    public NewTopic transactionTopic() {
        return TopicBuilder.name(transactionTopic)
                .partitions(3)
                .replicas(1)
                .build();
    }

    @Bean
    public NewTopic fraudAlertTopic() {
        return TopicBuilder.name(fraudAlertTopic)
                .partitions(3)
                .replicas(1)
                .build();
    }
}
