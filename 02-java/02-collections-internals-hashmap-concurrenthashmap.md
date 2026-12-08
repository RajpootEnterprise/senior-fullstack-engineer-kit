# Java Collections Internals: HashMap and ConcurrentHashMap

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
`HashMap` and `ConcurrentHashMap` are the most frequently asked data structures in Java interviews and the backbone of in-memory state.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01. Language Fundamentals, OOP & Generics](./01-language-fundamentals-oop-generics.md).
- **Next:** [03. Streams, Lambdas, Optional, Records & Sealed Classes](./03-streams-lambdas-optional-records-sealed.md).

## 3. Core Concepts Explained from Zero
- **ArrayList vs. LinkedList:** `ArrayList` is backed by a contiguous array ($O(1)$ random access); `LinkedList` is a doubly-linked list ($O(n)$ random access, rarely faster in practice due to CPU cache misses).
- **HashMap:** Key-value store with $O(1)$ average `get`/`put`.

## 4. Deep Dive: Internals & Under the Hood
- **HashMap (Java 8+):**
  - Backed by `Node<K,V>[] table` (default capacity 16, load factor `0.75`).
  - **Treeification:** When a bucket has $\ge 8$ colliding nodes (and table capacity $\ge 64$), the linked list converts into a **Red-Black Tree** ($O(\log n)$ worst-case instead of $O(n)$).
- **ConcurrentHashMap (Java 8+):**
  - Dropped Java 7 `Segment` locks in favor of **CAS (Compare-And-Swap)** for empty buckets and **`synchronized` on the head node** of a bucket on collision.

## 5. Code Examples
```java
// ConcurrentHashMap atomic update
ConcurrentHashMap<String, LongAdder> counters = new ConcurrentHashMap<>();
counters.computeIfAbsent("api.hits", k -> new LongAdder()).increment();
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Key -->|hashCode + spread| Bucket[Bucket Array]
    Bucket -->|"< 8 nodes"| LL[Linked List]
    Bucket -->|">= 8 nodes"| RBT[Red-Black Tree]
```

## 7. Real-World Usage
- In-memory caches, rate-limiter windows, and Spring Bean registries.

## 8. Market Standard & Best Practices
1. Use **immutable keys** (`String`, `Integer`, `record`) in `HashMap`.
2. Use `ConcurrentHashMap` (not `Collections.synchronizedMap`) for concurrent access.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Mutating a key object's fields after inserting it into a `HashMap`—the entry becomes unreachable!

## 10. Performance, Security, and Scalability Considerations
- Pre-size `HashMap.newHashMap(expectedSize)` (Java 19+) to avoid resizing.

## 11. Comparison with Alternatives
| Map | Thread-Safe | Null Keys/Values | Ordering |
| :--- | :--- | :--- | :--- |
| `HashMap` | No | 1 null key, many null values | None |
| `LinkedHashMap` | No | Yes | Insertion / Access |
| `ConcurrentHashMap` | **Yes** | **No nulls** | None |

## 12. What's New & Upcoming
- **Java 21 Sequenced Collections (`SequencedCollection`, `SequencedMap`):** Unified `.getFirst()`, `.getLast()`, `.reversed()` APIs.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *ArrayList vs LinkedList?* — `ArrayList` wins almost everywhere due to $O(1)$ index access and CPU cache locality.
2. **Intermediate:** *What happens on hash collision in Java 8 HashMap?* — Linked list until threshold 8, then Red-Black Tree.
3. **Advanced:** *How does ConcurrentHashMap achieve high concurrency?* — Lock-free reads (`volatile`), CAS on empty bins, and per-bin `synchronized` on collisions.

## 14. Hands-On Exercises & Mini Projects
1. Build an LRU Cache using `LinkedHashMap` with `removeEldestEntry`.

## 15. Cheat Sheet
- `HashMap`: 16 cap, 0.75 load factor, treeify at 8.
- `ConcurrentHashMap`: CAS + per-bucket `synchronized`, no nulls.

## 16. References
- OpenJDK `HashMap.java` & `ConcurrentHashMap.java`
