# Delivery Semantics, Backpressure, and Resilience Patterns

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
In distributed systems, networks fail, downstream services slow down, and producers can overwhelm consumers. **Delivery Semantics** define message guarantees, **Backpressure** prevents producers from crashing consumers, and **Resilience Patterns** (Circuit Breaker, Bulkhead, Retries with Jitter) stop a single slow dependency from taking down your entire platform.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [04. Event Sourcing & CQRS](./04-event-sourcing-and-cqrs.md).
- **Next:** Architecture Styles — [01. Monolith, Modular Monolith, Microservices & SOA](../04-architecture-styles/01-monolith-modular-monolith-microservices-soa.md).

---

## 3. Core Concepts Explained from Zero
- **Delivery Semantics:**
  - **At-Most-Once:** Fire and forget. Fast, may lose messages.
  - **At-Least-Once:** Retry until acknowledged. Never loses messages, may duplicate (requires **idempotent** consumers).
  - **Exactly-Once (Effectively-Once):** Achieved via **At-Least-Once + Idempotency** (or Kafka transactional producers + `read_committed` consumers).
- **Backpressure:** When a consumer can't keep up, it signals the producer to slow down (e.g., TCP windowing, Reactive Streams `request(n)`, or bounded queues returning `429`/`503`).
- **Circuit Breaker:** Trips **Open** when failure rate exceeds a threshold (e.g., 50%), failing fast without calling the broken dependency, then tests recovery in **Half-Open** state.
- **Bulkhead:** Isolates thread pools / connection pools per dependency so one slow service doesn't starve all others.
- **Retries with Exponential Backoff + Jitter:** `sleep = min(cap, base * 2^attempt) + random(0, jitter)` prevents synchronized retry storms.

---

## 4. Deep Dive: Internals & Under the Hood
- **Why Jitter Matters:** If 10,000 clients fail at `t=0` and all retry at `t=1s`, `t=2s`, `t=4s`, they hit the recovering server in synchronized waves (**thundering herd**). **Full Jitter** (`random(0, min(cap, base * 2^attempt))`) spreads retries evenly.

---

## 5. Code Examples

### 5.1 Resilience4j Circuit Breaker + Retry (Java 21 / Spring Boot)
```java
@Service
public class PaymentClient {

    @CircuitBreaker(name = "payments", fallbackMethod = "fallback")
    @Retry(name = "payments")
    public String charge(String orderId) {
        // Remote HTTP call
        return "CHARGED";
    }

    private String fallback(String orderId, Throwable ex) {
        return "QUEUED_FOR_RETRY";
    }
}
```

---

## 6. Architecture & Flow Diagrams

```mermaid
stateDiagram-v2
    [*] --> Closed
    Closed --> Open: Failure rate > threshold
    Open --> HalfOpen: Wait duration elapsed
    HalfOpen --> Closed: Probe calls succeed
    HalfOpen --> Open: Probe calls fail
```

---

## 7. Real-World Usage
- **Netflix (Hystrix $\rightarrow$ Resilience4j):** Isolated every microservice dependency in its own bulkhead and circuit breaker.
- **AWS SDK:** Built-in exponential backoff with full jitter on all API clients.

---

## 8. Market Standard & Best Practices
1. **Always set timeouts** (connect + read) before adding retries.
2. **Never retry non-idempotent `POST`s** without an `Idempotency-Key`.
3. **Only retry transient errors** (`429`, `502`, `503`, `504`, timeouts)—never retry `400` or `401`.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Retry Amplification:** If Service A retries 3x, calling Service B which retries 3x, calling Service C which retries 3x $\rightarrow$ $3 \times 3 \times 3 = 27\text{x}$ load on Service C! Retry only at the edge/caller closest to the failure.

---

## 10. Performance, Security, and Scalability Considerations
- Bounded queues + load shedding (`503 Service Unavailable`) protect tail latency better than unbounded queues that OOM the JVM.

---

## 11. Comparison with Alternatives

| Pattern | Protects Against | Mechanism |
| :--- | :--- | :--- |
| **Timeout** | Hanging connections | Fails after $T$ ms |
| **Circuit Breaker** | Cascading failures | Fails fast when downstream is down |
| **Bulkhead** | Thread/pool exhaustion | Isolates resources per dependency |

---

## 12. What's New & Upcoming
- **Resilience4j** (Java) and **Service Mesh retries/circuit breaking (Envoy/Istio)** are the modern standard, replacing legacy Netflix Hystrix.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is the difference between At-Least-Once and Exactly-Once?*
   - **Answer:** At-least-once retries until ACK (may duplicate); effectively-once combines at-least-once with idempotency so duplicates have no extra effect.
2. **Intermediate:** *Why add jitter to exponential backoff?*
   - **Answer:** To desynchronize retries across clients and prevent thundering-herd spikes on recovering servers.
3. **Advanced:** *What is retry amplification and how do you prevent it?*
   - **Answer:** Multi-hop retries multiplying load exponentially. Prevent it with retry budgets, deadline propagation, and retrying at a single layer.

---

## 14. Hands-On Exercises & Mini Projects
1. Configure Resilience4j `@CircuitBreaker` + `@Bulkhead` in a Spring Boot service and test it with a simulated slow downstream endpoint.

---

## 15. Cheat Sheet
- **Timeouts** $\rightarrow$ **Retries + Jitter** $\rightarrow$ **Circuit Breaker** $\rightarrow$ **Bulkhead**.
- **Idempotency** turns At-Least-Once into Effectively-Once.

---

## 16. References
- Marc Brooker (AWS), *Exponential Backoff And Jitter*
- Resilience4j Documentation (https://resilience4j.readme.io)
