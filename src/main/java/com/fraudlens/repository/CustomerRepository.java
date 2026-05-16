package com.fraudlens.repository;

import com.fraudlens.entity.Customer;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CustomerRepository extends JpaRepository<Customer, Long> {
    List<Customer> findByRiskRating(Customer.RiskRating riskRating);
    List<Customer> findByCity(String city);

    @Query("SELECT c FROM Customer c WHERE c.riskRating IN ('HIGH', 'CRITICAL') ORDER BY c.customerId")
    List<Customer> findHighRiskCustomers();

    long countByRiskRating(Customer.RiskRating riskRating);
}
