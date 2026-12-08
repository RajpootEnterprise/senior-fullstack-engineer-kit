# Low-Level Design: SOLID, Design Patterns, UML, and Machine Coding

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
**Low-Level Design (LLD)** focuses on class structure, interfaces, and object interactions so code stays maintainable and extensible.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [05-case-studies/10-ticket-booking-and-distributed-cache.md](../05-case-studies/10-ticket-booking-and-distributed-cache.md).
- **Next:** [02. Observability, Security & Cost Optimization](./02-observability-security-cost-optimization.md).

## 3. Core Concepts Explained from Zero
- **SOLID Principles:** Single Responsibility, Open/Closed, Liskov Substitution, Interface Segregation, Dependency Inversion.
- **Essential Design Patterns:** Strategy, Factory, Builder, Singleton (`enum`), Observer, Decorator, Adapter.

## 4. Deep Dive: Internals & Under the Hood
- **Machine Coding Round Strategy:** Clarify requirements (5 min) -> Identify entities & relationships -> Define interfaces (Strategy/Factory) -> Implement clean, thread-safe core logic -> Write driver/tests.

## 5. Code Examples
```java
// Strategy Pattern (Java 21): Extensible Pricing / Discount Engine
public interface DiscountStrategy {
    long apply(long amountCents);
}

public class PercentageDiscount implements DiscountStrategy {
    private final int percent;
    public PercentageDiscount(int percent) { this.percent = percent; }
    @Override public long apply(long amountCents) {
        return amountCents - (amountCents * percent / 100);
    }
}
```

## 6. Architecture & Flow Diagrams
```mermaid
classDiagram
    class PaymentProcessor {
        -PaymentStrategy strategy
        +pay(long amount)
    }
    class PaymentStrategy {
        <<interface>>
        +charge(long amount)
    }
    PaymentProcessor --> PaymentStrategy
    PaymentStrategy <|.. StripeStrategy
    PaymentStrategy <|.. RazorpayStrategy
```

## 7. Real-World Usage
- **Spring Framework:** Heavy use of Proxy (AOP), Factory (`BeanFactory`), Template Method (`JdbcTemplate`), and Strategy (`AuthenticationProvider`).

## 8. Market Standard & Best Practices
1. **Favor composition over inheritance.**
2. Keep constructors clean with **Dependency Injection**.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **God Class:** One `ManagerService` with 2,000 lines doing everything.

## 10. Performance, Security, and Scalability Considerations
- Use `ConcurrentHashMap` and `ReentrantLock` in multi-threaded machine-coding problems (e.g., Parking Lot, Rate Limiter, Splitwise).

## 11. Comparison with Alternatives
| Pattern | Intent |
| :--- | :--- |
| **Strategy** | Swap algorithms at runtime |
| **Factory** | Encapsulate object creation |
| **Decorator** | Add behavior dynamically without subclassing |

## 12. What's New & Upcoming
- Modern Java (`record`, `sealed interface`, pattern matching) replaces many verbose Visitor/Factory boilerplate patterns.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is the Open/Closed Principle?* — Open for extension, closed for modification.
2. **Intermediate:** *Strategy vs. State pattern?* — Strategy swaps algorithms externally; State transitions internal behavior based on object state.
3. **Advanced:** *Design a thread-safe Parking Lot / Splitwise / LRU Cache.* — Combine `ConcurrentHashMap`, Strategy for pricing, and clean entity separation.

## 14. Hands-On Exercises & Mini Projects
1. Machine-code a **Parking Lot** with `Compact`, `Large`, and `EV` spots and hourly pricing strategies.

## 15. Cheat Sheet
- **SOLID** + **Composition > Inheritance** + **Strategy/Factory/Observer**.

## 16. References
- Gang of Four, *Design Patterns*
- Robert C. Martin, *Clean Architecture*
