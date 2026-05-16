package com.fraudlens.simulator;

import com.fraudlens.entity.*;
import com.fraudlens.enums.*;
import com.fraudlens.repository.*;
import com.fraudlens.service.FraudDetectionService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.concurrent.ThreadLocalRandom;

/**
 * Simulates live banking transactions every few seconds.
 * Generates realistic transaction data and feeds it into the fraud detection pipeline.
 */
@Component
@RequiredArgsConstructor
@Slf4j
@ConditionalOnProperty(name = "fraudlens.simulation.enabled", havingValue = "true", matchIfMissing = true)
public class TransactionSimulator {

    private final DataGenerator dataGenerator;
    private final CustomerRepository customerRepository;
    private final AccountRepository accountRepository;
    private final MerchantRepository merchantRepository;
    private final DeviceRepository deviceRepository;
    private final TransactionRepository transactionRepository;
    private final FraudDetectionService fraudDetectionService;

    @Value("${fraudlens.simulation.batch-size-min:1}")
    private int batchSizeMin;

    @Value("${fraudlens.simulation.batch-size-max:5}")
    private int batchSizeMax;

    @Value("${fraudlens.simulation.fraud-injection-rate:0.03}")
    private double fraudInjectionRate;

    @Value("${fraudlens.simulation.failure-rate:0.05}")
    private double failureRate;

    private long transactionCount = 0;

    @Scheduled(fixedDelayString = "${fraudlens.simulation.interval-ms:3000}")
    @Transactional
    public void simulateTransactions() {
        try {
            List<Customer> customers = customerRepository.findAll();
            List<Account> accounts = accountRepository.findAll();
            List<Merchant> merchants = merchantRepository.findAll();

            if (customers.isEmpty() || accounts.isEmpty()) {
                log.warn("No customers or accounts found. Skipping simulation cycle.");
                return;
            }

            int batchSize = ThreadLocalRandom.current().nextInt(batchSizeMin, batchSizeMax + 1);

            for (int i = 0; i < batchSize; i++) {
                Transaction txn = generateTransaction(customers, accounts, merchants);
                txn = transactionRepository.save(txn);

                // Run fraud detection on each transaction
                fraudDetectionService.analyzeTransaction(txn);

                transactionCount++;
                if (transactionCount % 100 == 0) {
                    log.info("📊 Simulation milestone: {} transactions generated", transactionCount);
                }
            }

            log.debug("✅ Generated {} transactions (total: {})", batchSize, transactionCount);

        } catch (Exception e) {
            log.error("❌ Transaction simulation error: {}", e.getMessage(), e);
        }
    }

    private Transaction generateTransaction(List<Customer> customers, List<Account> accounts,
                                             List<Merchant> merchants) {
        // Pick random customer and their account
        Customer customer = customers.get(ThreadLocalRandom.current().nextInt(customers.size()));
        List<Account> customerAccounts = accounts.stream()
                .filter(a -> a.getCustomer().getCustomerId().equals(customer.getCustomerId()))
                .toList();

        Account account;
        if (customerAccounts.isEmpty()) {
            account = accounts.get(ThreadLocalRandom.current().nextInt(accounts.size()));
        } else {
            account = customerAccounts.get(ThreadLocalRandom.current().nextInt(customerAccounts.size()));
        }

        TransactionType type = dataGenerator.randomTransactionType();
        PaymentMethod method = dataGenerator.randomPaymentMethod(type);
        BigDecimal amount = dataGenerator.randomAmount(type);
        boolean isFraudulent = dataGenerator.shouldInjectFraud(fraudInjectionRate);
        TransactionStatus status = dataGenerator.randomStatus(failureRate);

        // For fraudulent transactions, sometimes make them high-value
        if (isFraudulent && ThreadLocalRandom.current().nextDouble() < 0.5) {
            amount = amount.multiply(BigDecimal.valueOf(5));
        }

        String city = dataGenerator.randomCity();
        String state = dataGenerator.getStateForCity(city);
        BigDecimal[] coords = dataGenerator.getCoordsForCity(city);

        // Pick merchant for payment types
        Merchant merchant = null;
        if (type == TransactionType.CARD_PAYMENT || type == TransactionType.UPI_PAYMENT) {
            merchant = merchants.get(ThreadLocalRandom.current().nextInt(merchants.size()));
        }

        // Get or create device
        Transaction.Channel channel = dataGenerator.randomChannel();
        Device.DeviceType deviceType = dataGenerator.randomDeviceType(channel);
        String fingerprint = dataGenerator.generateDeviceFingerprint();
        Device device = deviceRepository.findByCustomer_CustomerIdAndDeviceFingerprint(
                customer.getCustomerId(), fingerprint).orElse(null);

        if (device == null) {
            device = Device.builder()
                    .customer(customer)
                    .deviceType(deviceType)
                    .deviceFingerprint(fingerprint)
                    .deviceModel(dataGenerator.randomDeviceModel(deviceType))
                    .os(dataGenerator.randomOS(deviceType))
                    .browser(dataGenerator.randomBrowser())
                    .isTrusted(!isFraudulent && ThreadLocalRandom.current().nextDouble() > 0.3)
                    .build();
            device = deviceRepository.save(device);
        }

        String description = buildDescription(type, merchant, amount);

        return Transaction.builder()
                .customer(customer)
                .account(account)
                .merchant(merchant)
                .amount(amount)
                .transactionType(type)
                .paymentMethod(method)
                .transactionStatus(status)
                .fraudScore(dataGenerator.generateFraudScore(isFraudulent))
                .device(device)
                .ipAddress(dataGenerator.randomIpAddress())
                .locationCity(city)
                .locationState(state)
                .latitude(coords[0])
                .longitude(coords[1])
                .channel(channel)
                .referenceId(dataGenerator.generateReferenceId())
                .description(description)
                .build();
    }

    private String buildDescription(TransactionType type, Merchant merchant, BigDecimal amount) {
        return switch (type) {
            case DEPOSIT -> "Cash deposit of ₹" + amount.toPlainString();
            case WITHDRAWAL -> "ATM withdrawal of ₹" + amount.toPlainString();
            case TRANSFER -> "Fund transfer of ₹" + amount.toPlainString();
            case CARD_PAYMENT -> "Card payment at " + (merchant != null ? merchant.getMerchantName() : "merchant");
            case UPI_PAYMENT -> "UPI payment to " + (merchant != null ? merchant.getMerchantName() : "merchant");
        };
    }
}
