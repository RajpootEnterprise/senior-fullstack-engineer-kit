# Spring Boot Internals: Auto-Configuration, Actuator, and Native Images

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
**Spring Boot** eliminates XML boilerplate via **opinionated starters** and **Auto-Configuration**, ships production-ready **Actuator** endpoints, and supports **GraalVM Native Images** for `< 100 ms` startup.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01. Spring Core](./01-spring-core-ioc-di-aop-proxies.md).
- **Next:** [03. Spring MVC, REST, Validation & Exception Handling](./03-spring-mvc-rest-validation-exception-handling.md).

## 3. Core Concepts Explained from Zero
- **`@SpringBootApplication`:** Combines `@SpringBootConfiguration`, `@EnableAutoConfiguration`, and `@ComponentScan`.
- **Auto-Configuration:** Reads `META-INF/spring/org.springframework.boot.autoconfigure.AutoConfiguration.imports` and registers beans conditionally (`@ConditionalOnClass`, `@ConditionalOnMissingBean`, `@ConditionalOnProperty`).
- **Actuator:** `/actuator/health`, `/actuator/metrics`, `/actuator/prometheus`.

## 4. Deep Dive: Internals & Under the Hood
- **GraalVM Native Image:** Compiles Spring Boot bytecode ahead-of-time into a standalone native binary—startup drops from `3s` to `50 ms`, RAM drops by 50–70% (ideal for serverless/autoscaling).

## 5. Code Examples
```yaml
# application.yml: Production Actuator + Graceful Shutdown
server:
  shutdown: graceful
management:
  endpoints:
    web:
      exposure:
        include: health,info,prometheus
  endpoint:
    health:
      probes:
        enabled: true
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Boot[@EnableAutoConfiguration] --> Imports[AutoConfiguration.imports]
    Imports --> Cond{@ConditionalOnClass / MissingBean}
    Cond -->|Match| Bean[Register Auto-Configured Bean]
```

## 7. Real-World Usage
- Kubernetes liveness/readiness probes wired directly to `/actuator/health/liveness` and `/actuator/health/readiness`.

## 8. Market Standard & Best Practices
1. Never expose `/actuator/env` or `/actuator/heapdump` publicly without authentication.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Run with `--debug` to see the **ConditionEvaluationReport** (why an auto-configuration matched or didn't).

## 10. Performance, Security, and Scalability Considerations
- Enable `spring.threads.virtual.enabled=true` on Java 21+ for high-concurrency I/O.

## 11. Comparison with Alternatives
| Mode | Startup | Peak Throughput | RAM |
| :--- | :--- | :--- | :--- |
| **JVM (JIT)** | 2–5s | **Highest** | Higher |
| **GraalVM Native** | **~50 ms** | High | **Lowest** |

## 12. What's New & Upcoming
- Spring Boot 3.4+ / 3.5+ brings improved CDS (Class Data Sharing) and Docker Compose / Testcontainers developer experience. *(VERIFY exact minor version features).*

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What does `@SpringBootApplication` do?* — `@SpringBootConfiguration` + `@EnableAutoConfiguration` + `@ComponentScan`.
2. **Intermediate:** *How does `@ConditionalOnMissingBean` work?* — Registers a default bean only if the user hasn't defined their own.
3. **Advanced:** *When would you choose JVM + CDS over GraalVM Native?* — When you need peak JIT throughput and fast CI builds without native-image reflection config.

## 14. Hands-On Exercises & Mini Projects
1. Run a Spring Boot app with `--debug` and inspect the Condition Evaluation Report.

## 15. Cheat Sheet
- `AutoConfiguration.imports` + `@ConditionalOn*` + Actuator probes + `server.shutdown=graceful`.

## 16. References
- Spring Boot Reference Documentation
