# Exceptions, I/O, NIO, and Java Modules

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
Understanding **Checked vs. Unchecked Exceptions**, **try-with-resources**, **Java NIO (Channels, Buffers, Selectors)**, and **JPMS (Modules)** is essential for writing leak-free, high-throughput Java services.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [03. Streams, Lambdas, Optional, Records & Sealed Classes](./03-streams-lambdas-optional-records-sealed.md).
- **Next:** [05. Concurrency: Threads, Executors & CompletableFuture](./05-concurrency-threads-executors-completablefuture.md).

## 3. Core Concepts Explained from Zero
- **Checked Exceptions (`IOException`):** Compiler forces `try/catch` or `throws`.
- **Unchecked Exceptions (`RuntimeException`):** Programming bugs or unrecoverable errors (`NullPointerException`, `IllegalArgumentException`).
- **try-with-resources:** Automatically closes any `AutoCloseable` resource (streams, DB connections) even if an exception is thrown.

## 4. Deep Dive: Internals & Under the Hood
- **Java NIO:** Non-blocking I/O using `ByteBuffer`, `Channel`, and `Selector` (one thread multiplexes thousands of sockets—used by Netty/Tomcat).

## 5. Code Examples
```java
// Java 21: Modern File Read with NIO.2
import java.nio.file.Files;
import java.nio.file.Path;

String content = Files.readString(Path.of("config.json"));
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Thread[1 Selector Thread] --> Sel[NIO Selector]
    Sel --> C1[Socket Channel 1]
    Sel --> C2[Socket Channel 2]
```

## 7. Real-World Usage
- **Netty / Spring WebFlux:** Built on NIO `Selector` event loops.

## 8. Market Standard & Best Practices
1. Always use `try-with-resources` for I/O and JDBC.
2. Never swallow exceptions with empty `catch (Exception e) {}`.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Using exceptions for normal control flow (expensive stack trace capture).

## 10. Performance, Security, and Scalability Considerations
- Validate file paths (`Path.normalize()`) to prevent Path Traversal attacks.

## 11. Comparison with Alternatives
| I/O | Model | Best For |
| :--- | :--- | :--- |
| `java.io` | Blocking, stream-oriented | Simple scripts |
| `java.nio` | Non-blocking, buffer/channel | High-concurrency servers |

## 12. What's New & Upcoming
- `Files.readString()` / `Files.writeString()` (Java 11+) and Virtual Threads (Java 21) make blocking I/O code scale like NIO!

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Checked vs Unchecked exceptions?* — Checked are enforced at compile time; Unchecked extend `RuntimeException`.
2. **Intermediate:** *How does `try-with-resources` work?* — Calls `close()` automatically in reverse order of declaration via `AutoCloseable`.
3. **Advanced:** *How does NIO `Selector` handle 10k connections with 1 thread?* — Uses OS `epoll`/`kqueue` to notify the thread only when a socket is ready for read/write.

## 14. Hands-On Exercises & Mini Projects
1. Read a 1 GB log file line-by-line using `Files.lines(Path)` without loading it into heap.

## 15. Cheat Sheet
- `try-with-resources` + `Files.readString` + NIO `Selector`.

## 16. References
- Oracle Java NIO.2 Documentation
