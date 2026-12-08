# Observability, Security in Design, and Cost Optimization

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
A system isn't production-ready until you can **see inside it** (Observability), **defend it** (Security), and **afford to run it** (FinOps / Cost Optimization).

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01. SOLID, Design Patterns, UML & Machine Coding](./01-solid-design-patterns-uml-machine-coding.md).
- **Next:** Java Track — [02-java/01-language-fundamentals-oop-generics.md](../../02-java/01-language-fundamentals-oop-generics.md).

## 3. Core Concepts Explained from Zero
- **Three Pillars of Observability:** Metrics (Prometheus), Logs (ELK/Loki), Distributed Tracing (OpenTelemetry/Jaeger).
- **Security in Design:** Defense in depth—TLS everywhere, least-privilege IAM, secrets in Vault/KMS, input validation, rate limiting.
- **Cost Optimization (FinOps):** Right-sizing, Spot/Reserved instances, S3 lifecycle policies, and avoiding cross-AZ/cross-region data transfer surprises.

## 4. Deep Dive: Internals & Under the Hood
- **W3C Trace Context (`traceparent`):** Standard HTTP header (`00-<trace-id>-<span-id>-01`) propagated automatically by OpenTelemetry SDKs across HTTP and Kafka.

## 5. Code Examples
```json
{
  "timestamp": "2026-12-08T10:00:00Z",
  "level": "ERROR",
  "service": "payment-service",
  "traceId": "4bf92f3577b34da6a3ce929d0e0e4736",
  "orderId": "ord_987",
  "message": "PSP timeout after 3000ms"
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    App[Microservices - OTel SDK] -->|Metrics| Prom[Prometheus / Grafana]
    App -->|JSON Logs| Loki[Loki / ELK]
    App -->|Spans| Tempo[Jaeger / Tempo]
```

## 7. Real-World Usage
- **Uber / Datadog:** Use **tail-based sampling** for traces—keep 100% of error/slow traces and sample 1% of fast `200 OK` traces.

## 8. Market Standard & Best Practices
1. Standardize on **OpenTelemetry (OTel)** so you aren't locked into one vendor.
2. Always include `traceId` in structured logs.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Logging PII (passwords, credit cards, tokens)** in plain-text logs.

## 10. Performance, Security, and Scalability Considerations
- **Egress Costs:** Cross-AZ traffic in AWS costs `$0.01/GB` each way; keep chatty services in the same AZ or use topology-aware routing.

## 11. Comparison with Alternatives
| Signal | Best For | Storage Cost |
| :--- | :--- | :--- |
| **Metrics** | Alerting & dashboards | Low |
| **Logs** | Detailed error context | Medium–High |
| **Traces** | Cross-service latency bottlenecks | High (use sampling) |

## 12. What's New & Upcoming
- **OpenTelemetry** is now the universal CNCF standard for metrics, logs, and traces.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What are the 3 pillars of observability?* — Metrics, Logs, and Traces.
2. **Intermediate:** *How does distributed tracing work across microservices?* — Each request gets a `traceId` propagated via HTTP/Kafka headers (`traceparent`).
3. **Advanced:** *How do you cut observability costs at scale?* — Tail-based trace sampling, dropping debug logs, and aggregating high-cardinality metrics.

## 14. Hands-On Exercises & Mini Projects
1. Add `micrometer-tracing-bridge-otel` to a Spring Boot app and view traces in Zipkin/Jaeger.

## 15. Cheat Sheet
- **OTel** = Metrics + Structured Logs (`traceId`) + Traces.
- **FinOps** = Tail sampling + S3 lifecycle + Spot/Reserved instances.

## 16. References
- OpenTelemetry Documentation (https://opentelemetry.io/docs/)
