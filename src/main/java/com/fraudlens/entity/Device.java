package com.fraudlens.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "devices")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Device {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long deviceId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id", nullable = false)
    private Customer customer;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 10)
    private DeviceType deviceType;

    @Column(nullable = false)
    private String deviceFingerprint;

    @Column(length = 100)
    private String deviceModel;

    @Column(length = 50)
    private String os;

    @Column(length = 50)
    private String browser;

    @Builder.Default
    private Boolean isTrusted = false;

    @Column(updatable = false)
    private LocalDateTime firstSeenAt;

    private LocalDateTime lastSeenAt;

    @PrePersist
    protected void onCreate() {
        this.firstSeenAt = LocalDateTime.now();
        this.lastSeenAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        this.lastSeenAt = LocalDateTime.now();
    }

    public enum DeviceType { MOBILE, DESKTOP, TABLET, ATM, POS }
}
