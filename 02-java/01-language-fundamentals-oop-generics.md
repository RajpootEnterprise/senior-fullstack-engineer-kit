# Java: Language Fundamentals, OOP, and Generics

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
Java is a statically typed, object-oriented, JVM-based language powering enterprise backends worldwide. Mastering **primitives vs. references**, **OOP**, **immutability**, and **Generics (PECS)** is the foundation for every senior Java role.

## 2. Prerequisites & Learning Path
- **Prerequisites:** None.
- **Next:** [02. Collections Internals: HashMap & ConcurrentHashMap](./02-collections-internals-hashmap-concurrenthashmap.md).

## 3. Core Concepts Explained from Zero
- **Pass-by-Value:** Java is *always* pass-by-value. For objects, the *reference* (pointer) is copied by value.
- **OOP:** Encapsulation, Inheritance, Polymorphism, Abstraction.
- **Generics & Type Erasure:** Generic type parameters (`List<String>`) are checked at compile time and erased to `Object` (or bound) at runtime.
- **PECS (Producer Extends, Consumer Super):**
  - `List<? extends Number>` = Producer (read `Number`s, cannot add).
  - `List<? super Integer>` = Consumer (add `Integer`s, reads as `Object`).

## 4. Deep Dive: Internals & Under the Hood
- **String Pool:** String literals live in a special area of the Heap; `new String("a")` forces a new heap object. Use `.equals()`, never `==`, for value comparison.

## 5. Code Examples
```java
// Java 21: Generics with PECS
import java.util.List;

public class NumberUtils {
    public static double sum(List<? extends Number> numbers) {
        return numbers.stream().mapToDouble(Number::doubleValue).sum();
    }
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Src[Source .java] -->|javac| Bytecode[Bytecode .class]
    Bytecode -->|JVM ClassLoader + JIT| Native[Native Machine Code]
```

## 7. Real-World Usage
- **Spring / Hibernate:** Heavy use of generics for `JpaRepository<Entity, ID>`.

## 8. Market Standard & Best Practices
1. Prefer **immutability** (`final` fields, `record`, `List.of()`).
2. Always override `hashCode()` when overriding `equals()`.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Using raw types (`List list = new ArrayList()`) instead of `List<String>`.

## 10. Performance, Security, and Scalability Considerations
- Avoid unnecessary autoboxing (`Long` vs `long`) in hot loops.

## 11. Comparison with Alternatives
| Feature | `interface` | `abstract class` |
| :--- | :--- | :--- |
| **Multiple Inheritance** | Yes | No |
| **Instance State** | No (constants only) | Yes |

## 12. What's New & Upcoming
- **Java 21–25:** `record`, `sealed` classes, pattern matching, and primitive types in patterns (preview).

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Is Java pass-by-value or pass-by-reference?* — Always pass-by-value (object references are copied).
2. **Intermediate:** *What is type erasure?* — Compiler removes generic type info at runtime for backward compatibility.
3. **Advanced:** *Explain PECS.* — Producer `extends`, Consumer `super`.

## 14. Hands-On Exercises & Mini Projects
1. Implement a generic `Pair<K, V>` and `copy(List<? extends T> src, List<? super T> dest)`.

## 15. Cheat Sheet
- Pass-by-value | `equals()` + `hashCode()` contract | PECS.

## 16. References
- Joshua Bloch, *Effective Java* (3rd Edition)
