# Intraday Operational Risk Dashboard

## Business Problem
Operational teams need early visibility into intraday system performance issues in order to take corrective action before SLA risk escalates.

Most dashboards focus on end-of-day reporting. This project is designed to support **real-time operational decision-making** by identifying early warning signals during the business day.

## Project Objective
To build an intraday monitoring dashboard that helps operations teams:
- Detect system stress early
- Monitor transaction failures as operational exceptions
- Identify when performance issues require attention versus escalation

## Key Metrics & Logic
- **Failed Transactions (Count):** Used as a proxy for operational exceptions
- **Processing Latency (ms):** Used as a leading indicator of system stress
- **Latency Thresholds:**
  - ≤10 ms: Normal operating conditions
  - 11–15 ms: Elevated risk (monitor closely)
  - >15 ms: Escalation required / SLA risk
- **Decision Rule:** Rising failure counts combined with elevated latency indicate increased operational risk

## Tools Used
- SQL (data cleaning, KPI logic)
- Power BI (dashboarding and visualization)

## Dataset
Synthetic banking transaction dataset containing transaction status, processing latency, timestamps, and transaction metadata.

## Outcome
The dashboard shifts focus from passive reporting to **action-oriented monitoring**, helping teams determine *when operational intervention is required during the day*.
