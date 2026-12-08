# Latency, Throughput, and Back-of-the-Envelope Estimation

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
In system design, you cannot design a system without knowing **how fast** it must respond (**Latency**), **how much work** it must handle per second (**Throughput**), and **how many servers/GBs** it will need (**Back-of-the-Envelope Estimation**).

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01. Scalability, Availability & Reliability](./01-scalability-availability-reliability.md).
- **Next:** [03. CAP, PACELC & Consistency Models](./03-cap-pacelc-consistency-models.md).

---

## 3. Core Concepts Explained from Zero

### 3.1 Latency vs. Throughput
- **Latency:** The time taken to process a single request (measured in `ms` or `µs`).
  - *Mental model:* How long it takes one car to drive through a tunnel.
- **Throughput:** The number of requests or bytes processed per unit of time (measured in **RPS / QPS** — Requests/Queries Per Second, or **MB/s**).
  - *Mental model:* How many cars exit the tunnel per minute.

### 3.2 Percentiles: Why Averages Lie (p50, p95, p99)
If 99 requests take `10 ms` and 1 request takes `10,000 ms`, the **average** is `109 ms`, which hides the fact that 1% of users waited **10 seconds**!
- **p50 (Median):** 50% of requests are faster than this.
- **p95:** 95% of requests are faster than this.
- **p99 (Tail Latency):** 99% of requests are faster than this. In microservices, if a page fans out to 10 services, the probability of hitting *at least one* p99 slow call is $1 - 0.99^{10} \approx 9.6\%$.

---

## 4. Deep Dive: Internals & Under the Hood

### 4.1 Latency Numbers Every Engineer Should Know
| Operation | Approximate Time |
| :--- | :--- |
| L1 cache reference | ~1 ns |
| RAM reference | ~100 ns |
| Compress 1 KB with Snappy/LZ4 | ~3 µs |
| Read 1 MB sequentially from RAM | ~250 µs |
| SSD random read | ~100 µs (0.1 ms) |
| Round trip within same datacenter | ~0.5 ms |
| Disk seek (HDD) | ~10 ms |
| Packet round trip CA → Netherlands → CA | ~150 ms |

### 4.2 Back-of-the-Envelope Estimation Formulae
- **Seconds in a day:** $86,400 \approx 10^5$ seconds (easy mental math: $100,000$ s/day).
- **QPS from Daily Active Users (DAU):**
  $$\text{Avg QPS} = \frac{\text{DAU} \times \text{Requests per user per day}}{86,400}$$
  $$\text{Peak QPS} \approx 2\text{x to }5\text{x} \times \text{Avg QPS}$$
- **Storage:**
  $$\text{Daily Storage} = \text{Writes/day} \times \text{Payload size}$$
  $$\text{5-Year Storage} = \text{Daily Storage} \times 365 \times 5$$

**Worked Example (URL Shortener):**
- 100M new URLs/month $\rightarrow \frac{100\text{M}}{2.5\text{M sec}} \approx 40$ writes/sec.
- 100:1 read-to-write ratio $\rightarrow 4,000$ reads/sec (Peak ~12,000 reads/sec).
- 500 bytes per URL record $\rightarrow 100\text{M} \times 500\text{ B} = 50\text{ GB/month} \rightarrow 3\text{ TB}$ over 5 years.

---

## 5. Code Examples

### 5.1 Measuring p50 / p95 / p99 Latency in Java (Micrometer)
```java
// Java 21 + Micrometer (Spring Boot 3.x)
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.Timer;
import org.springframework.stereotype.Service;

@Service
public class OrderService {
    private final Timer orderTimer;

    public OrderService(MeterRegistry registry) {
        this.orderTimer = Timer.builder("orders.create.latency")
                .publishPercentiles(0.5, 0.95, 0.99)
                .register(registry);
    }

    public void createOrder() {
        orderTimer.record(() -> {
            // Business logic here
        });
    }
}
```

---

## 6. Architecture & Flow Diagrams

```mermaid
flowchart LR
    C[Client] -->|150ms WAN| Edge[CDN / Edge POP]
    Edge -->|20ms| LB[Load Balancer]
    LB -->|0.5ms| App[App Server]
    App -->|0.5ms| Redis[(Redis Cache - 0.2ms)]
    App -->|2ms| DB[(PostgreSQL - 5ms query)]
```

---

## 7. Real-World Usage
- **Amazon:** Found that every `100 ms` of added latency cost 1% in sales.
- **Google:** Uses **hedged requests** (sending a duplicate request to another replica if the first doesn't respond within p95) to crush tail latency.

---

## 8. Market Standard & Best Practices
1. Always report **p95 and p99**, never just averages.
2. Design capacity for **Peak QPS** (typically 3x–5x average), not average QPS.
3. Cache hot reads in memory/Redis to keep p99 under `10 ms`–`50 ms`.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Sequential Network Calls:** Calling 5 microservices one after another (`5 * 20ms = 100ms`) instead of in parallel (`max = 20ms`).
- **Ignoring Connection Pool Limits:** High throughput with a tiny DB connection pool causes threads to queue, spiking p99 latency.

---

## 10. Performance, Security, and Scalability Considerations
- **Little's Law:** $L = \lambda \times W$ (Concurrency = Arrival Rate $\times$ Latency). If latency doubles, you need 2x the threads/connections to sustain the same throughput.

---

## 11. Comparison with Alternatives

| Metric | What it Measures | Best Used For |
| :--- | :--- | :--- |
| **Average** | Sum / Count | Quick sanity check only |
| **p50** | Typical user experience | Baseline performance |
| **p99** | Worst-case experience (1 in 100) | SLAs, tail-latency debugging |

---

## 12. What's New & Upcoming
- **NVMe & RDMA Networking:** Modern cloud instances offer sub-millisecond storage and network fabrics, shifting bottlenecks from I/O to serialization and lock contention.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Can a system have high throughput and high latency?*
   - **Answer:** Yes! A batch pipeline processing 1M records/minute has high throughput, even if each record takes 10 seconds (high latency).
2. **Intermediate:** *Why does tail latency matter more in microservices?*
   - **Answer:** Fan-out amplification: if a request calls 10 services, the overall latency is the *slowest* of the 10 calls.
3. **Advanced:** *Estimate the QPS and storage for a Twitter-like service with 200M DAU, 2 tweets/day, and 20 timeline reads/day.*
   - **Answer:** Writes = $400\text{M} / 86,400 \approx 4,600$ QPS (Peak ~15k). Reads = $4\text{B} / 86,400 \approx 46,000$ QPS (Peak ~150k).

---

## 14. Hands-On Exercises & Mini Projects
1. Estimate bandwidth and storage for a YouTube-like service with 10M daily uploads (avg 50 MB each).
2. Benchmark an endpoint with `wrk` or `hey` and record p50, p95, and p99.

---

## 15. Cheat Sheet
- $1\text{ day} \approx 86,400\text{ s} \approx 10^5\text{ s}$.
- $1\text{M requests/day} \approx 12\text{ QPS}$.
- **Little's Law:** $\text{Concurrency} = \text{QPS} \times \text{Latency (s)}$.
- **Always** measure p50, p95, p99.

---

## 16. References
- Jeff Dean, *Numbers Everyone Should Know*
- Gil Tene, *How NOT to Measure Latency*
- Google SRE Book — *Monitoring Distributed Systems*
