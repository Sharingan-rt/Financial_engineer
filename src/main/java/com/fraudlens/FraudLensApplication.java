package com.fraudlens;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class FraudLensApplication {

    public static void main(String[] args) {
        SpringApplication.run(FraudLensApplication.class, args);
    }
}
