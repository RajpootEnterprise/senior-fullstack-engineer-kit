# Java Concurrency: Threads, Executors, and CompletableFuture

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
Modern backends must execute I/O and CPU tasks concurrently. `ExecutorService` manages thread pools, and `CompletableFuture` composes asynchronous pipelines cleanly.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [04. Exceptions, I/O, NIO & Modules](./04-exceptions-io-nio-modules.md).
- **Next:** [06. Locks, Atomics, JMM, Virtual Threads & Structured Concurrency](./06-locks-atomics-jmm-virtual-threads-structured-concurrency.md).

## 3. Core Concepts Explained from Zero
- **Thread Lifecycle:** `NEW` $\rightarrow$ `RUNNABLE` $\rightarrow$ `BLOCKED/WAITING/TIMED_WAITING` $\rightarrow$ `TERMINATED`.
- **ExecutorService:** Decouples task submission from thread creation (`newFixedThreadPool`, `ThreadPoolExecutor`).
- **CompletableFuture:** Non-blocking promise (`supplyAsync`, `thenApply`, `thenCompose`, `allOf`, `exceptionally`).

## 4. Deep Dive: Internals & Under the Hood
- **ThreadPoolExecutor:** Core pool size, max pool size, work queue, and `RejectedExecutionHandler` (`CallerRunsPolicy` provides natural backpressure).

## 5. Code Examples
```java
// Java 21: Parallel API Fan-Out with CompletableFuture
CompletableFuture<String> userF = CompletableFuture.supplyAsync(() -> "User:Alice");
CompletableFuture<String> orderF = CompletableFuture.supplyAsync(() -> "Orders:5");
String combined = userF.thenCombine(orderF, (u, o) -> u + " | " + o).join();
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Task[Submit Task] --> Pool[ThreadPoolExecutor]
    Pool -->|Core busy| Queue[Bounded Work Queue]
    Queue -->|Full| Max[Spawn up to Max Threads]
    Max -->|Full| Reject[RejectedExecutionHandler]
```

## 7. Real-World Usage
- Fan-out aggregation in API Gateways and BFF (Backend-for-Frontend) services.

## 8. Market Standard & Best Practices
1. **Always bound your thread pool queues** and name your threads.
2. Always pass a custom `Executor` to `CompletableFuture.supplyAsync(fn, executor)` for I/O tasks.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Using `Executors.newCachedThreadPool()` under unbounded load (spawns thousands of threads and OOMs).

## 10. Performance, Security, and Scalability Considerations
- CPU-bound pool size $\approx \text{CPU cores}$; I/O-bound $\rightarrow$ use **Virtual Threads** (Java 21+).

## 11. Comparison with Alternatives
| Tool | Best For |
| :--- | :--- |
| `ExecutorService` | Managing bounded worker pools |
| `CompletableFuture` | Composing async DAGs |
| Virtual Threads | High-throughput blocking I/O |

## 12. What's New & Upcoming
- `Executors.newVirtualThreadPerTaskExecutor()` (Java 21) replaces most manual I/O thread pool tuning.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *`Runnable` vs `Callable`?* — `Callable` returns a value and can throw checked exceptions.
2. **Intermediate:** *`thenApply` vs `thenCompose`?* — `thenApply` maps a value; `thenCompose` flattens a nested `CompletableFuture` (like `flatMap`).
3. **Advanced:** *What happens if you use `CompletableFuture` without an explicit Executor for DB calls?* — It uses `ForkJoinPool.commonPool()`, starving CPU-bound parallel streams.

## 14. Hands-On Exercises & Mini Projects
1. Fan out 3 simulated HTTP calls with `CompletableFuture.allOf()` and a 2-second timeout (`orTimeout`).

## 15. Cheat Sheet
- Bounded queues + custom `Executor` + `thenCompose` + `orTimeout`.

## 16. References
- Brian Goetz, *Java Concurrency in Practice*
