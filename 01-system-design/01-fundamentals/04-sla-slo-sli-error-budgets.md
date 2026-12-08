# SLA, SLO, SLI, and Error Budgets

## Table of Contents
1. [Overview](#1-overview)
2. [Prerequisites & Learning Path](#2-prerequisites--learning-path)
3. [Core Concepts Explained from Zero](#3-core-concepts-explained-from-zero)
4. [Deep Dive: Internals & Under the Hood](#4-deep-dive-internals--under-the-hood)
5. [Code Examples](#5-code-examples)
6. [Architecture & Flow Diagrams](#6-architecture--flow-diagrams)
7. [Real-World Usage](#7-real-world-usage)
8. [Market Standard & Best Practices](#8-market-standard--best-practices)
9. [Anti-Patterns, Common Mistakes & Troubleshooting](#9-anti-patterns-common-mistakes--troubleshooting)
10. [Performance, Security, and Scalability Considerations](#10-performance-security-and-scalability-considerations)
11. [Comparison with Alternatives](#11-comparison-with-alternatives)
12. [What's New & Upcoming](#12-whats-new--upcoming)
13. [Interview Questions (Beginner to Advanced)](#13-interview-questions-beginner-to-advanced)
14. [Hands-On Exercises & Mini Projects](#14-hands-on-exercises--mini-projects)
15. [Cheat Sheet](#15-cheat-sheet)
16. [References](#16-references)

---

## 1. Overview
**SLIs**, **SLOs**, **SLAs**, and **Error Budgets** align engineering velocity with system reliability. Instead of aiming for "100% uptime" (which is impossible and blocks all releases), teams define measurable reliability targets and spend their error budget on shipping features.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01. Scalability, Availability & Reliability](./01-scalability-availability-reliability.md), [02. Latency, Throughput & Back-of-the-Envelope Estimation](./02-latency-throughput-back-of-envelope.md).
- **Next:** Building Blocks — [01. Load Balancers, Reverse Proxy & DNS](../02-building-blocks/01-load-balancers-reverse-proxy-dns.md).

---

## 3. Core Concepts Explained from Zero
- **SLI (Service Level Indicator):** A quantitative metric of service behavior (e.g., `% of HTTP requests returning non-5xx`, `p99 latency < 200ms`).
- **SLO (Service Level Objective):** The internal target for an SLI over a rolling window (e.g., `99.9% of requests succeed over 30 days`).
- **SLA (Service Level Agreement):** The external legal contract with customers, including financial penalties/credits if breached (usually looser than the SLO, e.g., `99.5%`).
- **Error Budget:** $100\% - \text{SLO}$. For a `99.9%` SLO, the error budget is `0.1%` (43.8 minutes of downtime or `0.1%` failed requests per 30 days).

---

## 4. Deep Dive: Internals & Under the Hood

### 4.1 Burn Rate Alerting
Instead of alerting on a single bad minute, modern SRE teams alert on **Error Budget Burn Rate**:
- **Burn Rate = 1:** At this error rate, you will exhaust 100% of your 30-day budget in exactly 30 days.
- **Burn Rate = 14.4:** You will exhaust 2% of your 30-day budget in **1 hour** (page on-call immediately).

---

## 5. Code Examples

### 5.1 Prometheus / PromQL SLI & Burn Rate Query
```promql
# Availability SLI: ratio of non-5xx requests over 5 minutes
sum(rate(http_server_requests_seconds_count{status!~"5.."}[5m]))
/
sum(rate(http_server_requests_seconds_count[5m]))
```

---

## 6. Architecture & Flow Diagrams

```mermaid
flowchart LR
    SLI[SLI Metrics - Prometheus] --> SLO{Within SLO?}
    SLO -->|Yes - Budget Remaining| Ship[Ship Features & Experiments]
    SLO -->|No - Budget Exhausted| Freeze[Feature Freeze: Focus on Reliability]
```

---

## 7. Real-World Usage
- **Google SRE:** Uses error budgets as a shared contract between Product (wants features) and SRE (wants stability). When the budget is exhausted, feature launches pause until reliability improves.

---

## 8. Market Standard & Best Practices
1. Keep SLOs **stricter** than SLAs (e.g., SLA = 99.9%, SLO = 99.95%) so you catch issues before owing customer credits.
2. Measure SLIs **from the user's perspective** (load balancer / edge), not just internal pod health.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Aiming for 100% Reliability:** Leaves zero room for deployments, hardware upgrades, or chaos testing.
- **Too Many SLOs:** Pick 2–4 critical user journeys (e.g., Login, Checkout, Search) rather than 50 noisy metrics.

---

## 10. Performance, Security, and Scalability Considerations
- High-cardinality labels (e.g., `user_id` in Prometheus SLI metrics) will crash your metrics store. Keep labels bounded (`endpoint`, `status_class`).

---

## 11. Comparison with Alternatives

| Term | Audience | Consequence of Breach |
| :--- | :--- | :--- |
| **SLI** | Engineering | Measurement only |
| **SLO** | Internal Eng + Product | Freeze features, fix reliability |
| **SLA** | External Customers | Legal/financial credits |

---

## 12. What's New & Upcoming
- **OpenSLO & Sloth:** Declarative YAML standards for defining SLOs and auto-generating Prometheus/Datadog burn-rate alerts.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is the difference between SLI, SLO, and SLA?*
   - **Answer:** SLI is the metric, SLO is the internal target, SLA is the external contract with penalties.
2. **Intermediate:** *If your 30-day SLO is 99.9% and you have 10M requests/month, how many failed requests are in your error budget?*
   - **Answer:** $0.1\% \times 10\text{M} = 10,000$ failed requests.
3. **Advanced:** *Why is burn-rate alerting better than static threshold alerting?*
   - **Answer:** It ties alerts directly to user impact and error budget consumption, reducing alert fatigue on minor blips while catching fast-burning outages immediately.

---

## 14. Hands-On Exercises & Mini Projects
1. Define 2 SLIs (Availability + p99 Latency) and a 30-day SLO for a REST API, and write the PromQL queries for them.

---

## 15. Cheat Sheet
- **SLI** = Metric | **SLO** = Internal Target | **SLA** = External Contract.
- **Error Budget** = $100\% - \text{SLO}$.
- **Golden Rule:** $\text{SLO} > \text{SLA}$.

---

## 16. References
- Google SRE Book — *Service Level Objectives*
- Alex Hidalgo, *Implementing Service Level Objectives* (O'Reilly)
