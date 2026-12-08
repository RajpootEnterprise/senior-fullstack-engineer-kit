# Spring Messaging, Batch, Scheduling, and Caching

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
Enterprise apps need **async messaging** (`@KafkaListener`), **distributed scheduling** (`@Scheduled` + ShedLock), **chunked batch processing** (Spring Batch), and **declarative caching** (`@Cacheable`).

## 2. Prerequisites & Learning Path
- **Prerequisites:** [07. Spring Cloud](./07-spring-cloud-gateway-config-resilience4j.md).
- **Next:** [09. Observability, Micrometer, OpenTelemetry & Spring AI](./09-observability-micrometer-opentelemetry-spring-ai.md).

## 3. Core Concepts Explained from Zero
- **`@Cacheable` / `@CacheEvict`:** Declarative caching backed by Redis or Caffeine.
- **`@Scheduled` + ShedLock:** If you run 5 pods, `@Scheduled` runs 5 times! **ShedLock** acquires a DB/Redis lock so only 1 pod executes the cron job.
- **Spring Batch:** Chunk-oriented processing (`ItemReader` $\rightarrow$ `ItemProcessor` $\rightarrow$ `ItemWriter`) with restartability.

## 4. Deep Dive: Internals & Under the Hood
- `@Cacheable` uses Spring AOP proxies—remember the self-invocation rule!

## 5. Code Examples
```java
@Scheduled(cron = "0 0 * * * *")
@SchedulerLock(name = "dailyReportJob", lockAtMostFor = "10m")
public void generateHourlyReport() {
    // Runs on only 1 pod across the cluster
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Cron[@Scheduled] --> Lock{ShedLock Redis/DB}
    Lock -->|Acquired| Run[Execute Job]
    Lock -->|Locked| Skip[Skip on Other Pods]
```

## 7. Real-World Usage
- Nightly billing/reconciliation jobs (Spring Batch) + hourly cleanup crons (ShedLock).

## 8. Market Standard & Best Practices
1. Always pair `@Scheduled` with **ShedLock** (or Kubernetes `CronJob`) in multi-pod deployments.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Running `@Scheduled` without a distributed lock across 3 replicas—sends 3x duplicate emails!

## 10. Performance, Security, and Scalability Considerations
- Set explicit TTLs per cache name in `RedisCacheManager`.

## 11. Comparison with Alternatives
| Scheduling | Best For |
| :--- | :--- |
| **`@Scheduled` + ShedLock** | Simple in-app crons |
| **Kubernetes `CronJob`** | Isolated batch containers |

## 12. What's New & Upcoming
- Spring Batch 5+ supports Java 17+ and GraalVM Native Images.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What does `@CacheEvict` do?* — Removes stale entries from the cache on update/delete.
2. **Intermediate:** *How do you prevent `@Scheduled` from running on all pods?* — Use ShedLock or a K8s `CronJob`.
3. **Advanced:** *How does Spring Batch handle a crash halfway through 1M rows?* — Checkpoints chunk offsets in `BATCH_STEP_EXECUTION` so it resumes from the last committed chunk.

## 14. Hands-On Exercises & Mini Projects
1. Add `@Cacheable("products")` backed by Redis to a service method.

## 15. Cheat Sheet
- `@Cacheable` + `@Scheduled` with **ShedLock** + Spring Batch chunks.

## 16. References
- Spring Batch & ShedLock Documentation
