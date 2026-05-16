package com.fraudlens.controller;

import com.fraudlens.dto.response.ApiResponse;
import com.fraudlens.dto.response.FraudAlertResponse;
import com.fraudlens.service.AlertService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/fraud-alerts")
@RequiredArgsConstructor
@Tag(name = "Fraud Alerts", description = "Fraud Alert management API")
public class FraudAlertController {

    private final AlertService alertService;

    @GetMapping
    @Operation(summary = "Get all fraud alerts with pagination")
    public ResponseEntity<ApiResponse<Page<FraudAlertResponse>>> getAlerts(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        
        PageRequest pageRequest = PageRequest.of(page, size, Sort.by("createdAt").descending());
        return ResponseEntity.ok(ApiResponse.success(alertService.getAlerts(pageRequest)));
    }

    @GetMapping("/active")
    @Operation(summary = "Get all active/open fraud alerts")
    public ResponseEntity<ApiResponse<List<FraudAlertResponse>>> getActiveAlerts() {
        return ResponseEntity.ok(ApiResponse.success(alertService.getActiveAlerts()));
    }

    @PutMapping("/{id}/resolve")
    @Operation(summary = "Resolve a fraud alert")
    public ResponseEntity<ApiResponse<FraudAlertResponse>> resolveAlert(
            @PathVariable Long id,
            @RequestParam String notes) {
        return ResponseEntity.ok(ApiResponse.success("Alert resolved successfully", alertService.resolveAlert(id, notes)));
    }
}
