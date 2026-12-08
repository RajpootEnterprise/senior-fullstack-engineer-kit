# Scalability, Availability, and Reliability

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
**Scalability**, **Availability**, and **Reliability** are the three foundational pillars of every distributed system.
- **Scalability** answers: *"When traffic, data, or complexity grows 10x or 100x, how do we keep performance acceptable without rewriting everything?"*
- **Availability** answers: *"What percentage of the time is the system actually up and responding to requests?"*
- **Reliability** answers: *"When the system is up, does it behave correctly—even when disks fail, networks drop packets, or dependencies slow down?"*

**Why they exist:** A single server running on localhost works fine for 10 users. The moment you have 100,000 concurrent users, a single machine runs out of CPU, RAM, network sockets, or disk I/O—and a single power supply failure takes your entire business offline.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** Basic understanding of HTTP requests, processes, and databases.
- **Where it fits:** This is **Chapter 1** of System Design. Next, read [02. Latency, Throughput & Back-of-the-Envelope Estimation](./02-latency-throughput-back-of-envelope.md) and [03. CAP, PACELC & Consistency Models](./03-cap-pacelc-consistency-models.md).

---

## 3. Core Concepts Explained from Zero

### 3.1 Scalability
Scalability is a system's ability to handle increased load by adding resources, without degrading user experience.
- **Vertical Scaling (Scale Up):** Adding more CPU, RAM, or faster NVMe SSDs to a single machine.
  - *Mental model:* Replacing a delivery scooter with a bigger truck. Simple, no code changes, but hits a hard hardware ceiling and remains a Single Point of Failure (SPOF).
- **Horizontal Scaling (Scale Out):** Adding more machines (nodes) behind a load balancer.
  - *Mental model:* Hiring 10 delivery scooters instead of 1 giant truck. Virtually unlimited scale and fault tolerance, but requires stateless services, distributed state management, and network coordination.

### 3.2 Availability
Availability is the proportion of time a system is operational and accessible.
$$\text{Availability} = \frac{\text{Uptime}}{\text{Uptime} + \text{Downtime}} = \frac{\text{MTBF}}{\text{MTBF} + \text{MTTR}}$$
Where:
- **MTBF** = Mean Time Between Failures
- **MTTR** = Mean Time To Recovery

| Availability | Downtime / Year | Downtime / Month | Common Term |
| :--- | :--- | :--- | :--- |
| 99% | 3.65 days | 7.31 hours | Two nines |
| 99.9% | 8.77 hours | 43.83 minutes | Three nines |
| 99.95% | 4.38 hours | 21.92 minutes | — |
| 99.99% | 52.60 minutes | 4.38 minutes | Four nines |
| 99.999% | 5.26 minutes | 26.30 seconds | Five nines |

### 3.3 Reliability vs. Availability
- **Reliable but not available:** A banking batch job that is offline every Sunday for 2 hours of maintenance, but never loses a cent.
- **Available but not reliable:** A web server that always returns `200 OK`, but occasionally returns another user's profile or drops writes silently.
- **Goal:** **High Availability + High Reliability** = the system is almost always reachable *and* returns correct results.

---

## 4. Deep Dive: Internals & Under the Hood

### 4.1 Series vs. Parallel Availability Math
If a request depends on **both** Service A (99.9%) and Service B (99.9%) in **series**:
$$A_{\text{total}} = A_A \times A_B = 0.999 \times 0.999 = 0.998001 \approx 99.8\%$$
Every mandatory dependency *reduces* your overall availability.

If Service A has **two redundant instances** in **parallel** (either can serve the request):
$$A_{\text{total}} = 1 - (1 - 0.999)^2 = 1 - 0.000001 = 99.9999\%$$
Redundancy *multiplies* availability—provided there is no shared Single Point of Failure (like a shared power rack or single load balancer).

### 4.2 Statelessness: The Secret to Horizontal Scaling
A **stateless** service stores no user session or local file state in memory/disk between requests. Any instance can handle any request. State is externalized to:
- **Redis / Memcached** (ephemeral session/cache)
- **PostgreSQL / MySQL / DynamoDB** (durable state)
- **S3 / Object Storage** (blobs, uploads)

---

## 5. Code Examples

### 5.1 Health Check & Readiness Probe (Java / Spring Boot 3.x)
Load balancers and Kubernetes use `/actuator/health/liveness` and `/actuator/health/readiness` to route traffic only to healthy instances.

```java
// Java 21 + Spring Boot 3.x
package com.kit.health;

import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthIndicator;
import org.springframework.stereotype.Component;

import javax.sql.DataSource;
import java.sql.Connection;

@Component("database")
public class DatabaseHealthIndicator implements HealthIndicator {

    private final DataSource dataSource;

    public DatabaseHealthIndicator(DataSource dataSource) {
        this.dataSource = dataSource;
    }

    @Override
    public Health health() {
        try (Connection conn = dataSource.getConnection()) {
            if (conn.isValid(2)) {
                return Health.up().withDetail("database", "reachable").build();
            }
        } catch (Exception ex) {
            return Health.down(ex).withDetail("database", "unreachable").build();
        }
        return Health.down().withDetail("database", "validation failed").build();
    }
}
```

---

## 6. Architecture & Flow Diagrams

```mermaid
flowchart LR
    U[Users] --> DNS[DNS / Route53]
    DNS --> LB[Load Balancer L7 - Active/Passive]
    LB --> A1[App Instance 1 - AZ A]
    LB --> A2[App Instance 2 - AZ B]
    A1 --> R[(Redis Cluster)]
    A2 --> R
    A1 --> DB[(Primary DB - AZ A)]
    A2 --> DB
    DB -->|Sync/Async Replication| DBR[(Standby Replica - AZ B)]
```

---

## 7. Real-World Usage
- **Netflix:** Runs active-active across multiple AWS regions; uses Chaos Monkey to intentionally kill instances in production to verify reliability.
- **Stripe:** Designs for five-nines availability on payment APIs using idempotency keys, multi-AZ databases, and strict timeout budgets.

---

## 8. Market Standard & Best Practices
1. **Design for Failure:** Assume disks will fail, networks will partition, and deployments will have bugs.
2. **Eliminate Single Points of Failure (SPOFs):** Deploy across at least 2–3 Availability Zones (AZs).
3. **Graceful Degradation:** If the recommendation engine is down, return popular items instead of crashing the homepage.
4. **Automate Recovery:** Use auto-scaling groups and Kubernetes readiness/liveness probes so MTTR is seconds, not hours.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Sticky Sessions by Default:** Tying a user to one app instance breaks horizontal scaling and causes uneven load. Externalize sessions to Redis.
- **Cascading Failures:** If Service B slows down and Service A has no timeout, Service A's thread pool fills up and Service A dies too. *Fix:* Always set connection/read timeouts and circuit breakers.
- **Testing Only on Happy Paths:** Never assuming dependencies are always fast.

---

## 10. Performance, Security, and Scalability Considerations
- **Performance:** Horizontal scaling adds network hops (load balancer → app → Redis/DB). Keep serialization fast and connections pooled.
- **Security:** Rate-limit at the edge/API gateway so a DDoS or noisy neighbor cannot exhaust your auto-scaling budget.

---

## 11. Comparison with Alternatives

| Dimension | Vertical Scaling | Horizontal Scaling |
| :--- | :--- | :--- |
| **Complexity** | Low (no code changes) | Medium–High (stateless, LB, distributed state) |
| **Ceiling** | Hardware limit (CPU/RAM) | Virtually unlimited |
| **Fault Tolerance** | Single Point of Failure | High (survives node failures) |
| **Cost Curve** | Exponential at high specs | Linear with commodity nodes |

---

## 12. What's New & Upcoming
- **Serverless & Scale-to-Zero (2024–2026):** Platforms like AWS Lambda, Cloudflare Workers, and Neon Postgres scale compute to zero when idle and burst in milliseconds. *(VERIFY specific cold-start SLAs per provider).*
- **Cell-Based Architecture:** Increasingly adopted by hyperscalers (AWS, Slack) to isolate blast radius into independent "cells" so a bad deploy or traffic spike only affects 1% of users.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is the difference between vertical and horizontal scaling?*
   - **Answer:** Vertical scaling adds more CPU/RAM to one machine; horizontal scaling adds more machines behind a load balancer.
2. **Intermediate:** *If your service has 99.9% availability and calls 3 synchronous microservices each with 99.9% availability, what is your maximum availability?*
   - **Answer:** $0.999^4 \approx 99.6\%$ (assuming no fallbacks). To improve it, make non-critical calls asynchronous or add fallbacks.
3. **Advanced:** *How do you achieve 99.999% (five nines) availability?*
   - **Answer:** Multi-AZ + Multi-Region active-active deployment, automated health checks & failover, zero-downtime blue/green or canary deployments, strict timeouts/circuit breakers, and chaos testing.

---

## 14. Hands-On Exercises & Mini Projects
1. **Exercise 1:** Calculate the monthly allowed downtime for 99.95% availability.
2. **Exercise 2:** Run 2 instances of a Spring Boot app on ports `8081` and `8082` behind an Nginx reverse proxy with health checks, then kill `8081` and verify zero failed requests.

---

## 15. Cheat Sheet
- **Scalability:** Vertical (bigger box) vs. Horizontal (more boxes).
- **Availability:** $\text{MTBF} / (\text{MTBF} + \text{MTTR})$.
- **Series:** $A_{\text{total}} = A_1 \times A_2$ (weakens).
- **Parallel:** $A_{\text{total}} = 1 - (1 - A_1)(1 - A_2)$ (strengthens).
- **Golden Rule:** Stateless apps + Multi-AZ + Timeouts + Fallbacks.

---

## 16. References
- Martin Kleppmann, *Designing Data-Intensive Applications* (O'Reilly)
- Google SRE Book — *Availability & Error Budgets* (https://sre.google/sre-book/table-of-contents/)
- AWS Well-Architected Framework — *Reliability Pillar*
