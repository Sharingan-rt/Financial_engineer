# Dashboard Configuration Guide

Once Superset is running and connected to the MySQL database (`mysql+mysqlclient://fraudlens:fraudlens123@mysql:3306/fraudlens`), use the SQL views provided in `sql/03_views.sql` to create datasets.

## 1. Executive Overview Dashboard
**Datasets:** `vw_transaction_summary`, `vw_hourly_transaction_volume`

- **Total Volume:** Big Number from `vw_transaction_summary` (`SUM(txn_count)`)
- **Total Revenue:** Big Number from `vw_transaction_summary` (`SUM(total_amount)`)
- **Hourly Volume Trend:** Line Chart from `vw_hourly_transaction_volume` (Time = `txn_hour`, Metric = `SUM(total_amount)`)

## 2. Fraud Intelligence Center
**Datasets:** `vw_fraud_dashboard`, `vw_city_transaction_heatmap`

- **Active Alerts:** Big Number from `vw_fraud_dashboard` (`COUNT(alert_id)` where `alert_status='OPEN'`)
- **Fraud by City:** Deck.gl Map from `vw_city_transaction_heatmap` using `city` and `avg_fraud_score`
- **Rule Trigger Frequency:** Bar Chart from `vw_fraud_dashboard` (Dimension = `rule_triggered`, Metric = `COUNT(*)`)

## 3. Customer Analytics
**Datasets:** `vw_customer_risk_profile`

- **Customer Risk Segments:** Pie Chart (Dimension = `risk_rating`, Metric = `COUNT(customer_id)`)
- **Top Spenders:** Table Chart ordered by `total_spent` DESC

## 4. Live Operations Monitor
**Datasets:** `transactions` (direct table)

- **Latest Transactions:** Table Chart with auto-refresh every 10 seconds. Select `transaction_id`, `amount`, `transaction_type`, `fraud_score`. Order by `created_at` DESC. limit 50.
