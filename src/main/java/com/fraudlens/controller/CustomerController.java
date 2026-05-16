package com.fraudlens.controller;

import com.fraudlens.dto.response.ApiResponse;
import com.fraudlens.dto.response.CustomerResponse;
import com.fraudlens.service.CustomerService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/customers")
@RequiredArgsConstructor
@Tag(name = "Customers", description = "Customer management API")
public class CustomerController {

    private final CustomerService customerService;

    @GetMapping("/{id}")
    @Operation(summary = "Get customer risk profile")
    public ResponseEntity<ApiResponse<CustomerResponse>> getCustomerProfile(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.success(customerService.getCustomerProfile(id)));
    }

    @GetMapping("/high-risk")
    @Operation(summary = "Get all high-risk customers")
    public ResponseEntity<ApiResponse<List<CustomerResponse>>> getHighRiskCustomers() {
        return ResponseEntity.ok(ApiResponse.success(customerService.getHighRiskCustomers()));
    }
}
