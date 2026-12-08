# Concurrency Theory and Compilers Basics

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
**Concurrency Theory** (Deadlocks, Race Conditions, Amdahl's Law) and **Compiler Basics** (Lexing, Parsing, AST, JIT) give you the mental models to reason about parallel performance and how your code becomes machine instructions.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02. Networking](./02-networking-tcp-http-tls-dns-websockets-grpc.md).
- **Next:** API Design & Security — [07-api-design-and-security/01-rest-graphql-grpc-versioning-pagination.md](../07-api-design-and-security/01-rest-graphql-grpc-versioning-pagination.md).

## 3. Core Concepts Explained from Zero
- **Concurrency vs. Parallelism:** Concurrency is *dealing with* many tasks at once (interleaving); Parallelism is *executing* many tasks simultaneously on multiple CPU cores.
- **4 Coffman Conditions for Deadlock:** Mutual Exclusion, Hold and Wait, No Preemption, Circular Wait. Break *any one* (e.g., **lock ordering**) to prevent deadlocks.
- **Amdahl's Law:** Speedup is limited by the sequential portion $S$ of your program: $\text{Max Speedup} = \frac{1}{S}$.

## 4. Deep Dive: Internals & Under the Hood
- **Compiler Pipeline:** Source $\rightarrow$ **Lexer** (tokens) $\rightarrow$ **Parser** (AST) $\rightarrow$ **Semantic Analysis** $\rightarrow$ **IR / Bytecode** $\rightarrow$ **Optimizer / JIT** $\rightarrow$ **Machine Code**.

## 5. Code Examples
```java
// Deadlock Prevention: Always acquire locks in a consistent global order (by ID)
void transfer(Account from, Account to, long amount) {
    Account first = from.id() < to.id() ? from : to;
    Account second = from.id() < to.id() ? to : from;
    synchronized (first) {
        synchronized (second) {
            // Safe from deadlock!
        }
    }
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Src[Source Code] --> Lex[Lexer] --> Parse[Parser / AST] --> IR[Bytecode / IR] --> JIT[JIT / Machine Code]
```

## 7. Real-World Usage
- Lock ordering in database transactions and in-memory financial ledgers.

## 8. Market Standard & Best Practices
1. Prefer **immutability** and **lock-free structures** (`ConcurrentHashMap`) over manual nested `synchronized` blocks.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Acquiring two locks in opposite orders across two methods.

## 10. Performance, Security, and Scalability Considerations
- **False Sharing:** Two threads modifying different variables on the same 64-byte CPU cache line causes cache-line bouncing (`@Contended` pads them).

## 11. Comparison with Alternatives
| Concept | Meaning |
| :--- | :--- |
| **Deadlock** | Threads blocked forever waiting on each other |
| **Livelock** | Threads keep changing state without making progress |
| **Starvation** | A thread never gets CPU/lock access |

## 12. What's New & Upcoming
- Structured Concurrency (Java) and async/await runtimes (Go/Rust/Tokio) make concurrent code easier to reason about.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Concurrency vs Parallelism?* — Structure (dealing with many things) vs Execution (doing many things at once).
2. **Intermediate:** *How do you prevent deadlocks?* — Acquire locks in a strict global order (or use `tryLock` with timeout).
3. **Advanced:** *What does Amdahl's Law tell us?* — Even with infinite CPU cores, if 10% of your code is serial, max speedup is 10x.

## 14. Hands-On Exercises & Mini Projects
1. Write a tiny expression evaluator (Lexer + Recursive Descent Parser) for `1 + 2 * 3`.

## 15. Cheat Sheet
- **Deadlock** = Break Circular Wait via **Lock Ordering**.
- **Amdahl's Law** = $\frac{1}{S}$.
- **Compiler** = Lexer $\rightarrow$ Parser (AST) $\rightarrow$ IR $\rightarrow$ Machine Code.

## 16. References
- *Crafting Interpreters* (Robert Nystrom)
