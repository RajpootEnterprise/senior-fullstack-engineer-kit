# Streams, Lambdas, Optional, Records, and Sealed Classes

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
Modern Java (Java 8–21+) combines functional pipelines (**Streams**, **Lambdas**, **Optional**) with **Data-Oriented Programming** (**Records**, **Sealed Classes**, **Pattern Matching**).

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02. Collections Internals](./02-collections-internals-hashmap-concurrenthashmap.md).
- **Next:** [04. Exceptions, I/O, NIO & Modules](./04-exceptions-io-nio-modules.md).

## 3. Core Concepts Explained from Zero
- **Streams:** Lazy pipelines (`filter`, `map`, `flatMap`) that execute only when a **terminal operation** (`toList()`, `collect()`, `count()`) is called.
- **Optional:** Explicit container for a potentially absent return value—never use for fields or method parameters.
- **Records (Java 16+):** Immutable data carriers with auto-generated constructor, getters, `equals`, `hashCode`, `toString`.
- **Sealed Classes (Java 17+):** Restrict which classes can implement/extend a type (`permits`), enabling exhaustive `switch` expressions.

## 4. Deep Dive: Internals & Under the Hood
- **Lambdas:** Compiled via `invokedynamic` (not anonymous inner classes), avoiding extra `.class` files and reducing memory overhead.

## 5. Code Examples
```java
// Java 21: Sealed Interface + Record + Exhaustive Pattern Matching
sealed interface Shape permits Circle, Rectangle {}
record Circle(double radius) implements Shape {}
record Rectangle(double w, double h) implements Shape {}

public class AreaCalculator {
    public static double area(Shape s) {
        return switch (s) {
            case Circle(var r) -> Math.PI * r * r;
            case Rectangle(var w, var h) -> w * h;
        };
    }
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Src[Collection] -->|filter| F[Intermediate - Lazy]
    F -->|map| M[Intermediate - Lazy]
    M -->|toList| Term[Terminal - Executes Pipeline]
```

## 7. Real-World Usage
- DTOs as `record`s in Spring Boot; domain events as `sealed interface` hierarchies.

## 8. Market Standard & Best Practices
1. Use `stream.toList()` (Java 16+) instead of `collect(Collectors.toList())` when an unmodifiable list is fine.
2. Never call `Optional.get()` without checking—use `orElseThrow()` or `orElseGet()`.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Using `parallelStream()` for blocking I/O (starves the shared `ForkJoinPool.commonPool()`).

## 10. Performance, Security, and Scalability Considerations
- `Optional.orElse(expensiveCall())` *always* evaluates `expensiveCall()`; use `orElseGet(() -> expensiveCall())`.

## 11. Comparison with Alternatives
| Feature | `class` | `record` |
| :--- | :--- | :--- |
| **Mutability** | Mutable by default | **Immutable** |
| **Boilerplate** | High | **Zero** |

## 12. What's New & Upcoming
- **Java 21:** Record Patterns (`case Point(int x, int y)`) and Pattern Matching for `switch`.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is a Stream terminal operation?* — Triggers execution of lazy intermediate operations.
2. **Intermediate:** *`orElse` vs `orElseGet`?* — `orElse` eagerly evaluates; `orElseGet` is lazy.
3. **Advanced:** *Why do sealed classes pair well with `switch`?* — The compiler knows all subtypes and enforces exhaustiveness without a `default` branch.

## 14. Hands-On Exercises & Mini Projects
1. Model a `PaymentResult` sealed hierarchy (`Success`, `Declined`, `Timeout`) and handle it with `switch`.

## 15. Cheat Sheet
- Streams = Lazy | `record` = Immutable DTO | `sealed` = Exhaustive `switch`.

## 16. References
- Brian Goetz, *Data-Oriented Programming in Java*
