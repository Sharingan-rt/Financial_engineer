# FraudLens – Real-Time Banking Transaction Intelligence & Fraud Monitoring Platform

## 🚀 Overview
FraudLens is an enterprise-grade real-time transaction simulation and fraud monitoring platform. It is built using **Spring Boot 3, Java 21, Apache Kafka, MySQL 8, and Apache Superset**.

This system models a high-throughput banking environment where transactions are generated continuously, analyzed through a rule-based fraud detection engine, and visualized in live dashboards.

---

# 📸 Live Dashboard Preview

## FraudLens Real-Time Monitoring Dashboard

![FraudLens Dashboard](assets/image.png)

## Fraud Alerts & Failure Rate Monitoring

![Fraud Monitoring](assets/image1.png)

---

## Apache Superset Datasets Integration

![Superset Datasets](assets/image2.png)

---


## 🛠 Tech Stack
- **Backend:** Java 21, Spring Boot 3, Spring Data JPA, Spring Kafka
- **Database:** MySQL 8.0 (Partition-ready schema, Optimized Indexes, Views, Stored Procedures)
- **Messaging:** Apache Kafka & Zookeeper
- **Visualization:** Apache Superset
- **Infrastructure:** Docker & Docker Compose
- **Caching:** Redis

---

## ⚙️ Core Modules

### 1. Transaction Simulation Engine
Continuously generates realistic Indian banking transactions:
- Deposits
- Withdrawals
- UPI Payments
- Card Payments
- Bank Transfers

### 2. Fraud Detection Engine
Analyzes transactions in real-time using multiple fraud detection rules:
- Midnight suspicious activity
- Velocity anomalies
- Rapid location switching
- High-value transaction spikes
- Device mismatch patterns
- Failed transaction monitoring

### 3. Kafka Event Pipeline
Implements event-driven transaction processing using Apache Kafka.

### 4. Superset Enterprise Dashboards
Includes multiple dashboards:
- Executive Overview
- Fraud Intelligence Center
- Customer Analytics
- Live Operations Monitor

---

## 🚀 Quick Start (Docker)

Ensure Docker and Docker Compose are installed.

### 1. Clone Repository
```bash
git clone <your-repository-url>
```

### 2. Start Platform
```bash
docker compose up -d
```

### 3. Access Services
- Backend API: http://localhost:8081
- Swagger UI: http://localhost:8081/swagger-ui.html
- Apache Superset: http://localhost:8088

---

## 📊 Database Architecture

The system uses an optimized MySQL schema with core banking entities:
- customers
- accounts
- transactions
- merchants
- devices
- branches
- fraud_alerts

### Highlights
- Optimized indexes
- Analytical SQL views
- Stored procedures
- Fraud detection queries
- Real-time aggregation queries
- Superset-ready datasets

---

## 📈 Superset Dashboards

### Key KPIs
- Total Transaction Volume
- Fraud Alerts
- Failure Rate
- Transaction Trends
- High-Risk Activities
- Live Monitoring Metrics

### Database Connection
SQLAlchemy URI:

```text
mysql+mysqlclient://fraudlens:fraudlens123@mysql:3306/fraudlens
```

---

## 📁 Project Structure

```text
.
├── docker-compose.yml
├── Dockerfile
├── pom.xml
├── src/main/java/com/fraudlens/
│   ├── config/
│   ├── controller/
│   ├── entity/
│   ├── repository/
│   ├── service/
│   ├── simulator/
│   └── kafka/
└── sql/
```

---

## 💡 Key Features

- Real-time transaction simulation
- Fraud monitoring dashboards
- Enterprise-grade SQL analytics
- Kafka-based event processing
- Apache Superset integration
- Dockerized infrastructure
- Production-style backend architecture

---

## 📝 Note

This is my another GitHub account because my original GitHub account got flagged unexpectedly.

Original GitHub:
https://github.com/MISTERXYMISTER

---

## GitHub Profile

![GitHub Profile](assets/Github.png)

---

## 📄 License

This project is licensed under the MIT License.
