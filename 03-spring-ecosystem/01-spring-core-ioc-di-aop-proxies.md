# Spring Core: IoC, DI, Bean Lifecycle, Scopes, and AOP Proxies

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
**Spring Core** provides the **IoC (Inversion of Control)** container and **AOP (Aspect-Oriented Programming)** proxy engine that powers Spring Boot, `@Transactional`, `@Async`, and `@Cacheable`.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02-java/08-reflection-annotations-serialization-build-tools.md](../02-java/08-reflection-annotations-serialization-build-tools.md).
- **Next:** [02. Spring Boot Internals, Auto-Configuration & Native Images](./02-spring-boot-internals-autoconfig-actuator-native.md).

## 3. Core Concepts Explained from Zero
- **IoC & DI:** Instead of classes creating their dependencies (`new Repo()`), the Spring `ApplicationContext` injects them (prefer **constructor injection**).
- **Bean Scopes:** `singleton` (default, 1 per context), `prototype` (new instance per request), `request`, `session`.
- **Bean Lifecycle:** Instantiate $\rightarrow$ Populate properties $\rightarrow$ `BeanPostProcessor.before` $\rightarrow$ `@PostConstruct` $\rightarrow$ `BeanPostProcessor.after` (AOP proxy created here!) $\rightarrow$ Ready $\rightarrow$ `@PreDestroy`.

## 4. Deep Dive: Internals & Under the Hood
- **AOP Proxies:** Spring wraps beans in **CGLIB** (subclass proxy, default in Spring Boot) or **JDK Dynamic Proxy** (interface-based).
- **Self-Invocation Trap:** Calling `this.myTransactionalMethod()` from inside the same class **bypasses the proxy**, so `@Transactional` / `@Async` / `@Cacheable` will NOT run!

## 5. Code Examples
```java
@Service
public class OrderService {
    private final OrderRepository repo;
    // Constructor injection (no @Autowired needed for single constructor)
    public OrderService(OrderRepository repo) { this.repo = repo; }
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Caller --> Proxy[AOP Proxy: @Transactional / @Cacheable]
    Proxy -->|Begin Tx| Target[Actual Bean]
    Target -->|Commit/Rollback| Proxy
```

## 7. Real-World Usage
- Cross-cutting concerns: transaction management, security (`@PreAuthorize`), caching, and metrics.

## 8. Market Standard & Best Practices
1. Always use **constructor injection** with `final` fields (enables easy unit testing without Spring).

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Field Injection (`@Autowired private Repo repo;`):** Hides dependencies, prevents `final` fields, and makes unit testing harder.
- **Circular Dependencies:** A $\rightarrow$ B $\rightarrow$ A. Fix by refactoring shared logic into Service C.

## 10. Performance, Security, and Scalability Considerations
- Singleton beans must be **stateless** (no mutable instance fields) to be thread-safe.

## 11. Comparison with Alternatives
| Injection Style | Immutability (`final`) | Testability |
| :--- | :--- | :--- |
| **Constructor** | **Yes** | **High** |
| **Field (`@Autowired`)** | No | Low |

## 12. What's New & Upcoming
- Spring 6+ AOT compilation pre-computes bean definitions at build time for faster startup.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Singleton scope vs Java Singleton?* — Spring Singleton is 1 instance per `ApplicationContext` (not per JVM).
2. **Intermediate:** *Why does `@Transactional` fail on `private` methods or self-invocation?* — CGLIB proxies cannot intercept `private` methods or `this.` calls that bypass the proxy.
3. **Advanced:** *JDK Dynamic Proxy vs CGLIB?* — JDK Proxy requires an interface; CGLIB subclasses the target class at runtime.

## 14. Hands-On Exercises & Mini Projects
1. Write a custom `@Aspect` that logs execution time of all `@Service` methods.

## 15. Cheat Sheet
- Constructor Injection + `singleton` = stateless + Watch out for AOP self-invocation.

## 16. References
- Spring Framework Reference Documentation
