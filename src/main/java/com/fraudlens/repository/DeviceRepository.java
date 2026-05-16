package com.fraudlens.repository;

import com.fraudlens.entity.Device;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface DeviceRepository extends JpaRepository<Device, Long> {
    List<Device> findByCustomer_CustomerId(Long customerId);
    Optional<Device> findByCustomer_CustomerIdAndDeviceFingerprint(Long customerId, String fingerprint);
    long countByCustomer_CustomerIdAndIsTrustedFalse(Long customerId);
}
