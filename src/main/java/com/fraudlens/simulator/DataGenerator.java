package com.fraudlens.simulator;

import com.fraudlens.entity.*;
import com.fraudlens.enums.*;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;
import java.util.concurrent.ThreadLocalRandom;

/**
 * Generates realistic Indian banking transaction data.
 * Used by the TransactionSimulator to produce continuous transaction streams.
 */
@Component
@Slf4j
public class DataGenerator {

    private static final String[] CITIES = {
        "Mumbai", "Delhi", "Bengaluru", "Chennai", "Hyderabad",
        "Pune", "Kolkata", "Jaipur", "Ahmedabad", "Lucknow",
        "Kochi", "Chandigarh", "Indore", "Nagpur", "Bhopal"
    };

    private static final Map<String, String> CITY_STATE_MAP = Map.ofEntries(
        Map.entry("Mumbai", "Maharashtra"), Map.entry("Delhi", "Delhi"),
        Map.entry("Bengaluru", "Karnataka"), Map.entry("Chennai", "Tamil Nadu"),
        Map.entry("Hyderabad", "Telangana"), Map.entry("Pune", "Maharashtra"),
        Map.entry("Kolkata", "West Bengal"), Map.entry("Jaipur", "Rajasthan"),
        Map.entry("Ahmedabad", "Gujarat"), Map.entry("Lucknow", "Uttar Pradesh"),
        Map.entry("Kochi", "Kerala"), Map.entry("Chandigarh", "Chandigarh"),
        Map.entry("Indore", "Madhya Pradesh"), Map.entry("Nagpur", "Maharashtra"),
        Map.entry("Bhopal", "Madhya Pradesh")
    );

    private static final Map<String, BigDecimal[]> CITY_COORDS = Map.ofEntries(
        Map.entry("Mumbai", new BigDecimal[]{new BigDecimal("19.0760"), new BigDecimal("72.8777")}),
        Map.entry("Delhi", new BigDecimal[]{new BigDecimal("28.6139"), new BigDecimal("77.2090")}),
        Map.entry("Bengaluru", new BigDecimal[]{new BigDecimal("12.9716"), new BigDecimal("77.5946")}),
        Map.entry("Chennai", new BigDecimal[]{new BigDecimal("13.0827"), new BigDecimal("80.2707")}),
        Map.entry("Hyderabad", new BigDecimal[]{new BigDecimal("17.3850"), new BigDecimal("78.4867")}),
        Map.entry("Pune", new BigDecimal[]{new BigDecimal("18.5204"), new BigDecimal("73.8567")}),
        Map.entry("Kolkata", new BigDecimal[]{new BigDecimal("22.5726"), new BigDecimal("88.3639")}),
        Map.entry("Jaipur", new BigDecimal[]{new BigDecimal("26.9124"), new BigDecimal("75.7873")}),
        Map.entry("Ahmedabad", new BigDecimal[]{new BigDecimal("23.0225"), new BigDecimal("72.5714")}),
        Map.entry("Lucknow", new BigDecimal[]{new BigDecimal("26.8467"), new BigDecimal("80.9462")})
    );

    private static final String[] IP_PREFIXES = {
        "103.21.", "49.36.", "122.161.", "157.48.", "14.139.",
        "59.88.", "182.74.", "115.248.", "203.192.", "117.211."
    };

    private static final String[] DEVICE_MODELS = {
        "iPhone 15 Pro", "Samsung Galaxy S24", "OnePlus 12", "Pixel 8 Pro",
        "iPhone 14", "Samsung Galaxy A54", "Redmi Note 13", "Vivo V30",
        "MacBook Pro", "Dell XPS 15", "HP Pavilion", "Lenovo ThinkPad"
    };

    private static final String[] OS_LIST = {
        "iOS 17", "Android 14", "Android 13", "iOS 16", "Windows 11", "macOS Sonoma"
    };

    private static final String[] BROWSERS = {
        "Chrome 120", "Safari 17", "Firefox 121", "Edge 120", "Chrome Mobile"
    };

    private final Random random = new Random();

    public TransactionType randomTransactionType() {
        TransactionType[] types = TransactionType.values();
        // Weighted: more card/UPI payments
        int[] weights = {15, 15, 10, 30, 30};
        return types[weightedRandom(weights)];
    }

    public PaymentMethod randomPaymentMethod(TransactionType type) {
        return switch (type) {
            case DEPOSIT -> randomFrom(PaymentMethod.CASH, PaymentMethod.NEFT, PaymentMethod.IMPS, PaymentMethod.RTGS);
            case WITHDRAWAL -> randomFrom(PaymentMethod.CASH, PaymentMethod.DEBIT_CARD);
            case TRANSFER -> randomFrom(PaymentMethod.NEFT, PaymentMethod.IMPS, PaymentMethod.RTGS, PaymentMethod.NET_BANKING);
            case CARD_PAYMENT -> randomFrom(PaymentMethod.DEBIT_CARD, PaymentMethod.CREDIT_CARD);
            case UPI_PAYMENT -> PaymentMethod.UPI;
        };
    }

    public BigDecimal randomAmount(TransactionType type) {
        double amount = switch (type) {
            case DEPOSIT -> ThreadLocalRandom.current().nextDouble(500, 500000);
            case WITHDRAWAL -> ThreadLocalRandom.current().nextDouble(200, 100000);
            case TRANSFER -> ThreadLocalRandom.current().nextDouble(100, 200000);
            case CARD_PAYMENT -> ThreadLocalRandom.current().nextDouble(50, 50000);
            case UPI_PAYMENT -> ThreadLocalRandom.current().nextDouble(10, 10000);
        };
        return BigDecimal.valueOf(amount).setScale(2, RoundingMode.HALF_UP);
    }

    public String randomCity() {
        return CITIES[random.nextInt(CITIES.length)];
    }

    public String getStateForCity(String city) {
        return CITY_STATE_MAP.getOrDefault(city, "Unknown");
    }

    public BigDecimal[] getCoordsForCity(String city) {
        return CITY_COORDS.getOrDefault(city,
            new BigDecimal[]{new BigDecimal("20.5937"), new BigDecimal("78.9629")});
    }

    public String randomIpAddress() {
        String prefix = IP_PREFIXES[random.nextInt(IP_PREFIXES.length)];
        return prefix + random.nextInt(256) + "." + random.nextInt(256);
    }

    public Transaction.Channel randomChannel() {
        Transaction.Channel[] channels = Transaction.Channel.values();
        int[] weights = {40, 25, 15, 15, 5};
        return channels[weightedRandom(weights)];
    }

    public Device.DeviceType randomDeviceType(Transaction.Channel channel) {
        return switch (channel) {
            case MOBILE_APP -> Device.DeviceType.MOBILE;
            case WEB -> randomFrom(Device.DeviceType.DESKTOP, Device.DeviceType.TABLET);
            case ATM -> Device.DeviceType.ATM;
            case POS -> Device.DeviceType.POS;
            case BRANCH -> Device.DeviceType.DESKTOP;
        };
    }

    public String randomDeviceModel(Device.DeviceType type) {
        return switch (type) {
            case MOBILE -> randomFrom("iPhone 15 Pro", "Samsung Galaxy S24", "OnePlus 12", "Pixel 8 Pro", "Redmi Note 13");
            case DESKTOP -> randomFrom("MacBook Pro", "Dell XPS 15", "HP Pavilion", "Lenovo ThinkPad");
            case TABLET -> randomFrom("iPad Pro", "Samsung Tab S9", "iPad Air");
            case ATM -> "ATM Terminal";
            case POS -> "POS Terminal";
        };
    }

    public String randomOS(Device.DeviceType type) {
        return switch (type) {
            case MOBILE -> randomFrom("iOS 17", "Android 14", "Android 13", "iOS 16");
            case DESKTOP -> randomFrom("Windows 11", "macOS Sonoma", "Ubuntu 22.04");
            case TABLET -> randomFrom("iPadOS 17", "Android 14");
            case ATM, POS -> "Embedded Linux";
        };
    }

    public String randomBrowser() {
        return BROWSERS[random.nextInt(BROWSERS.length)];
    }

    public String generateDeviceFingerprint() {
        return UUID.randomUUID().toString().replace("-", "").substring(0, 32);
    }

    public String generateReferenceId() {
        return "TXN" + System.currentTimeMillis() + random.nextInt(1000);
    }

    public TransactionStatus randomStatus(double failureRate) {
        if (random.nextDouble() < failureRate) {
            return TransactionStatus.FAILED;
        }
        return TransactionStatus.SUCCESS;
    }

    public boolean shouldInjectFraud(double fraudRate) {
        return random.nextDouble() < fraudRate;
    }

    public BigDecimal generateFraudScore(boolean isFraudulent) {
        if (isFraudulent) {
            return BigDecimal.valueOf(ThreadLocalRandom.current().nextDouble(50, 100))
                    .setScale(2, RoundingMode.HALF_UP);
        }
        return BigDecimal.valueOf(ThreadLocalRandom.current().nextDouble(0, 25))
                .setScale(2, RoundingMode.HALF_UP);
    }

    @SafeVarargs
    private <T> T randomFrom(T... options) {
        return options[random.nextInt(options.length)];
    }

    private int weightedRandom(int[] weights) {
        int total = Arrays.stream(weights).sum();
        int r = random.nextInt(total);
        int cumulative = 0;
        for (int i = 0; i < weights.length; i++) {
            cumulative += weights[i];
            if (r < cumulative) return i;
        }
        return weights.length - 1;
    }
}
