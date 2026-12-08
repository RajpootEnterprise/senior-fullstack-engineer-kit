# Locks, Atomics, JMM, Virtual Threads, and Structured Concurrency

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
This chapter covers **Java Memory Model (JMM)** visibility (`volatile`, happens-before), **Lock-free Atomics** (`AtomicLong`, `LongAdder`), **Explicit Locks** (`ReentrantLock`), and **Java 21+ Virtual Threads & Structured Concurrency**.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [05. Concurrency: Threads, Executors & CompletableFuture](./05-concurrency-threads-executors-completablefuture.md).
- **Next:** [07. JVM Internals: Memory, GC, JIT & JFR](./07-jvm-internals-memory-gc-jit-jfr.md).

## 3. Core Concepts Explained from Zero
- **`volatile`:** Guarantees **visibility** across threads (reads/writes go straight to main memory) and prevents instruction reordering—but does **not** make `count++` atomic.
- **Atomics (`AtomicInteger`, `LongAdder`):** Use CPU **CAS (Compare-And-Swap)** instructions without OS locks.
- **Virtual Threads (Java 21, JEP 444):** Lightweight threads managed by the JVM (not OS), mounted on a small pool of carrier threads. You can spawn **1,000,000+** virtual threads for blocking I/O!

## 4. Deep Dive: Internals & Under the Hood
- **Virtual Thread Pinning:** In Java 21, holding a `synchronized` block during a blocking I/O call *pins* the virtual thread to its OS carrier thread. Use `ReentrantLock` instead—or upgrade to **Java 24 (JEP 491)**, which fixes `synchronized` pinning!

## 5. Code Examples
```java
// Java 21: Virtual Threads Executor
try (var executor = java.util.concurrent.Executors.newVirtualThreadPerTaskExecutor()) {
    for (int i = 0; i < 10_000; i++) {
        executor.submit(() -> Thread.sleep(100));
    }
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    VT1[Virtual Thread 1] -->|Mounted| C1[Carrier Thread 1]
    VT2[Virtual Thread 2] -->|Unmounted on I/O| Heap[JVM Heap Continuation]
```

## 7. Real-World Usage
- **Spring Boot 3.2+:** `spring.threads.virtual.enabled=true` enables virtual threads for all Tomcat/Jetty HTTP requests.

## 8. Market Standard & Best Practices
1. Never pool Virtual Threads—create a new one per task.
2. Use `ScopedValue` (preview/standard in newer JDKs) instead of `ThreadLocal` with virtual threads.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Using `synchronized` around network I/O on Java 21 virtual threads (causes carrier pinning).

## 10. Performance, Security, and Scalability Considerations
- `LongAdder` outperforms `AtomicLong` under high contention by striping counters across cells.

## 11. Comparison with Alternatives
| Thread Type | Memory | Creation Cost | Best For |
| :--- | :--- | :--- | :--- |
| **Platform Thread** | ~1 MB stack | High (OS syscall) | CPU-bound work |
| **Virtual Thread** | ~KBs (growable) | Negligible | Blocking I/O (HTTP/DB) |

## 12. What's New & Upcoming
- **Java 21:** Virtual Threads (JEP 444).
- **Java 24 (2025):** JEP 491 synchronizes virtual threads without pinning carrier threads.
- **Structured Concurrency & Scoped Values:** Evolving across Java 21–25. *(VERIFY exact final JEP numbers per target JDK).*

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Does `volatile` make `i++` thread-safe?* — No, `i++` is read-modify-write; use `AtomicInteger`.
2. **Intermediate:** *How do Virtual Threads scale?* — When a virtual thread blocks on I/O, the JVM unmounts its continuation from the OS carrier thread so another virtual thread can run.
3. **Advanced:** *What is thread pinning in Java 21?* — Calling blocking I/O inside `synchronized` pins the carrier thread; fixed by `ReentrantLock` or Java 24 JEP 491.

## 14. Hands-On Exercises & Mini Projects
1. Benchmark 10,000 concurrent `Thread.sleep(100)` tasks with `newFixedThreadPool(100)` vs `newVirtualThreadPerTaskExecutor()`.

## 15. Cheat Sheet
- `volatile` = Visibility | `Atomic` = CAS | Virtual Threads = 1M+ I/O tasks.

## 16. References
- JEP 444: Virtual Threads | JEP 491: Synchronize Virtual Threads without Pinning
