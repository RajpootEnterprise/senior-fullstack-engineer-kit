# Multi-Region Architecture and Disaster Recovery (DR)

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
Single-region deployments survive single-server or single-AZ failures, but **an entire cloud region can go down** (power, fiber cut, control-plane outage). **Multi-Region Architecture** and **Disaster Recovery (DR)** define how fast you recover (**RTO**) and how much data you can afford to lose (**RPO**).

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02. Event-Driven, Serverless & Cell-Based Architecture](./02-event-driven-serverless-cell-based.md).
- **Next:** Case Studies — [01. Design a URL Shortener](../05-case-studies/01-url-shortener.md).

---

## 3. Core Concepts Explained from Zero
- **RPO (Recovery Point Objective):** Maximum acceptable **data loss** measured in time (e.g., `RPO = 5 minutes` means losing at most 5 minutes of writes).
- **RTO (Recovery Time Objective):** Maximum acceptable **downtime** to restore service (e.g., `RTO = 15 minutes`).

### Four DR Strategies (Ordered by Cost & Speed)
1. **Backup & Restore:** Nightly backups to cross-region S3. *(RPO/RTO: hours, lowest cost).*
2. **Pilot Light:** Core DB replica runs continuously in DR region; app servers are spun up only during disaster. *(RPO: minutes, RTO: 10–30 min).*
3. **Warm Standby:** Scaled-down version of the full stack runs in DR region; scales up on failover. *(RPO: seconds/minutes, RTO: minutes).*
4. **Active-Active (Multi-Region):** All regions serve live traffic simultaneously via Geo-DNS/Anycast. *(RPO: ~0, RTO: ~0, highest cost & complexity).*

---

## 4. Deep Dive: Internals & Under the Hood
- **Cross-Region Data Replication:**
  - **Active-Passive:** Primary in `us-east-1`, async read replica in `eu-west-1`.
  - **Active-Active:** Requires either **conflict-free data (CRDTs)**, **home-region sharding** (EU users' primary is EU, US users' primary is US), or **global consensus** (Spanner/CockroachDB).

---

## 5. Code Examples

### 5.1 Route53 Health-Checked Failover (Terraform)
```hcl
resource "aws_route53_record" "primary" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "api.example.com"
  type    = "A"
  set_identifier = "primary"
  failover_routing_policy { type = "PRIMARY" }
  health_check_id = aws_route53_health_check.primary.id
  ttl     = 30
  records = ["203.0.113.10"]
}
```

---

## 6. Architecture & Flow Diagrams

```mermaid
flowchart LR
    DNS[Geo-DNS / Route53] -->|US Users| R1[us-east-1: App + Primary DB]
    DNS -->|EU Users| R2[eu-west-1: App + Replica DB]
    R1 <-->|Async Cross-Region Replication| R2
```

---

## 7. Real-World Usage
- **Netflix:** Active-active across 3 AWS regions; can evacuate an entire region in minutes using Zuul + Route53.

---

## 8. Market Standard & Best Practices
1. **Test your DR plan (GameDays):** An untested backup or failover script is not a DR plan.
2. **Avoid cross-region synchronous writes** unless legally/financially required—speed-of-light RTT (`70–150 ms`) hurts every request.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Shared Control Plane Dependency:** Your DR region fails because it still calls an auth/config service in the dead primary region!

---

## 10. Performance, Security, and Scalability Considerations
- **Data Residency (GDPR):** Keep EU user data physically in EU regions using home-region sharding.

---

## 11. Comparison with Alternatives

| Strategy | RPO | RTO | Cost |
| :--- | :--- | :--- | :--- |
| **Backup & Restore** | Hours | Hours | $ |
| **Pilot Light** | Minutes | 10–30 min | $$ |
| **Warm Standby** | Seconds–Minutes | Minutes | $$$ |
| **Active-Active** | ~0 | ~0 | $$$$ |

---

## 12. What's New & Upcoming
- **Aurora Global Database / Spanner:** Sub-second cross-region replication with automated failover.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is the difference between RPO and RTO?*
   - **Answer:** RPO is max acceptable data loss (time); RTO is max acceptable downtime.
2. **Intermediate:** *Pilot Light vs. Warm Standby?*
   - **Answer:** Pilot Light keeps only the database replicated and app servers off; Warm Standby runs a scaled-down copy of the entire stack.
3. **Advanced:** *How do you handle Active-Active writes across two regions without conflicts?*
   - **Answer:** Home-region partitioning (each user has a home region), CRDTs, or global Raft/Paxos (Spanner).

---

## 14. Hands-On Exercises & Mini Projects
1. Define RPO/RTO targets for an e-commerce checkout service and pick the matching DR strategy.

---

## 15. Cheat Sheet
- **RPO** = Data loss | **RTO** = Downtime.
- **4 Tiers:** Backup & Restore $\rightarrow$ Pilot Light $\rightarrow$ Warm Standby $\rightarrow$ Active-Active.

---

## 16. References
- AWS Well-Architected — *Disaster Recovery of Workloads on AWS*
