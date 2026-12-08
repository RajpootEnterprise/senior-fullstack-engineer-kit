# Spring WebFlux: Reactive Programming and Project Reactor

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
**Spring WebFlux** is Spring's non-blocking, event-loop web framework built on **Netty** and **Project Reactor** (`Mono` and `Flux`), designed for high-concurrency streaming and gateway workloads.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [03. Spring MVC](./03-spring-mvc-rest-validation-exception-handling.md).
- **Next:** [05. Spring Data JPA, Hibernate & Transactions](./05-spring-data-jpa-hibernate-transactions.md).

## 3. Core Concepts Explained from Zero
- **`Mono<T>`:** 0 or 1 async element.
- **`Flux<T>`:** 0 to N async elements (stream).
- **Backpressure:** Consumers signal how many items they can handle (`request(n)`).

## 4. Deep Dive: Internals & Under the Hood
- Runs on a small number of **Netty event-loop threads** (typically 1 per CPU core). Blocking a Netty thread (e.g., `Thread.sleep()` or JDBC) stalls thousands of requests!

## 5. Code Examples
```java
@GetMapping(value = "/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
public Flux<String> streamEvents() {
    return Flux.interval(Duration.ofSeconds(1)).map(i -> "event-" + i);
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Req[10k Connections] --> Netty[Netty Event Loop - 4 Threads]
    Netty -->|Non-blocking| R2DBC[(R2DBC / WebClient)]
```

## 7. Real-World Usage
- **Spring Cloud Gateway** is built on WebFlux + Netty.

## 8. Market Standard & Best Practices
1. **With Java 21+ Virtual Threads**, prefer **Spring MVC + Virtual Threads** for standard CRUD apps; use **WebFlux** for streaming (SSE/WebSockets) or Spring Cloud Gateway.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Calling `.block()` or JDBC inside a WebFlux controller—blocks the Netty event loop!

## 10. Performance, Security, and Scalability Considerations
- Use **BlockHound** in tests to catch accidental blocking calls on Reactor threads.

## 11. Comparison with Alternatives
| Stack | Model | Complexity |
| :--- | :--- | :--- |
| **Spring MVC + Virtual Threads** | Imperative, blocking-style | **Low** |
| **Spring WebFlux** | Reactive (`Mono`/`Flux`) | High |

## 12. What's New & Upcoming
- Virtual Threads have reduced the need for WebFlux in standard REST microservices.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *`Mono` vs `Flux`?* — `Mono` emits 0..1; `Flux` emits 0..N.
2. **Intermediate:** *Why can't you use JPA/JDBC with WebFlux?* — JDBC is blocking; use R2DBC for reactive SQL.
3. **Advanced:** *WebFlux vs Virtual Threads?* — Both handle high concurrency; Virtual Threads keep imperative code and debugging simple.

## 14. Hands-On Exercises & Mini Projects
1. Build an SSE streaming endpoint with `Flux.interval()`.

## 15. Cheat Sheet
- `Mono` (0..1) | `Flux` (0..N) | Never `.block()` on Netty!

## 16. References
- Project Reactor Reference Guide
