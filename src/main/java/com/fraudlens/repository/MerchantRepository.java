package com.fraudlens.repository;

import com.fraudlens.entity.Merchant;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface MerchantRepository extends JpaRepository<Merchant, Long> {
    List<Merchant> findByRiskLevel(Merchant.RiskLevel riskLevel);
    List<Merchant> findByIsActiveTrue();
    List<Merchant> findByMerchantCategory(String category);
}
