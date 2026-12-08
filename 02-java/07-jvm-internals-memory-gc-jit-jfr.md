# JVM Internals: Memory, GC, JIT, and JFR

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
Understanding how the **JVM** loads classes, allocates memory (**Heap vs. Metaspace**), runs **Garbage Collection (G1, ZGC, Shenandoah)**, and compiles hot code via **JIT** is what separates senior Java engineers from framework users.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [06. Locks, Atomics, JMM & Virtual Threads](./06-locks-atomics-jmm-virtual-threads-structured-concurrency.md).
- **Next:** [08. Reflection, Annotations, Serialization & Build Tools](./08-reflection-annotations-serialization-build-tools.md).

## 3. Core Concepts Explained from Zero
- **JVM Memory Areas:**
  - **Heap:** Stores all objects (Young Gen: Eden + S0/S1; Old Gen).
  - **Metaspace:** Native memory storing class metadata (replaced PermGen in Java 8).
  - **Stack (per thread):** Stores local variables and method frames.
- **Garbage Collectors:**
  - **G1GC (Default since Java 9):** Balanced throughput and pause times (`< 200 ms`).
  - **ZGC (Generational in Java 21+):** Ultra-low pause times (`< 1 ms`) even on multi-TB heaps.
  - **Shenandoah:** Low-pause concurrent GC.

## 4. Deep Dive: Internals & Under the Hood
- **JIT (Just-In-Time) Compilation:** C1 (fast startup) + C2 (aggressive optimization: inlining, escape analysis, dead-code elimination) compile hot bytecode to native machine code.
- **JFR (Java Flight Recorder):** Built-in, `< 1%` overhead production profiler.

## 5. Code Examples
```bash
# Production JVM flags (Java 21 + Generational ZGC + HeapDump on OOM)
java -Xms2g -Xmx2g -XX:+UseZGC -XX:+ZGenerational -XX:+HeapDumpOnOutOfMemoryError -jar app.jar
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Eden[Eden Space] -->|Minor GC| Surv[Survivor S0/S1]
    Surv -->|Aged| Old[Old Generation]
    Old -->|Major/Mixed GC| Reclaimed[Reclaimed Memory]
```

## 7. Real-World Usage
- **Netflix / LinkedIn:** Use **Generational ZGC** for latency-sensitive microservices and **JFR** for continuous profiling.

## 8. Market Standard & Best Practices
1. Set `-Xms` == `-Xmx` in containers to avoid heap resizing pauses.
2. Always enable `-XX:+HeapDumpOnOutOfMemoryError`.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Memory Leaks in Java:** Unbounded `static` maps, unclosed streams, or `ThreadLocal`s never `.remove()`d.

## 10. Performance, Security, and Scalability Considerations
- In Docker/Kubernetes, JVM 17+ respects container cgroup memory limits automatically (`-XX:MaxRAMPercentage=75.0`).

## 11. Comparison with Alternatives
| GC | Pause Time | Throughput | Best For |
| :--- | :--- | :--- | :--- |
| **G1GC** | ~10–200 ms | High | General-purpose default |
| **Generational ZGC** | **< 1 ms** | High | Low-latency APIs |

## 12. What's New & Upcoming
- **Generational ZGC** (Java 21 JEP 439, default ZGC mode in Java 23+).

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Heap vs Stack?* — Heap stores objects (shared, GC'd); Stack stores primitive locals and frames (per-thread).
2. **Intermediate:** *What replaced PermGen in Java 8?* — Metaspace (uses native OS memory).
3. **Advanced:** *How does Escape Analysis optimize allocations?* — If an object never escapes a method, JIT can allocate it on the stack or eliminate it via scalar replacement.

## 14. Hands-On Exercises & Mini Projects
1. Record a 30-second JFR profile (`jcmd <pid> JFR.start duration=30s filename=app.jfr`) and inspect it in JDK Mission Control.

## 15. Cheat Sheet
- `-Xms == -Xmx` | `-XX:+UseZGC` | `-XX:+HeapDumpOnOutOfMemoryError` | JFR.

## 16. References
- Scott Oaks, *Java Performance* (O'Reilly)
