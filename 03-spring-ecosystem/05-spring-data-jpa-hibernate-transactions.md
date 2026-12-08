# Spring Data JPA, Hibernate, and Transactions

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
**Spring Data JPA** (backed by **Hibernate**) eliminates boilerplate SQL for CRUD, while **`@Transactional`** manages ACID boundaries. Understanding **N+1 queries**, **fetching strategies**, and **transaction propagation/isolation** is critical for production performance.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [04. Spring WebFlux](./04-spring-webflux-reactive-reactor.md).
- **Next:** [06. Spring Security: JWT, OAuth2 & OIDC](./06-spring-security-jwt-oauth2-oidc.md).

## 3. Core Concepts Explained from Zero
- **N+1 Query Problem:** Fetching 100 `Order`s (1 query) and then lazily accessing `order.getItems()` in a loop (100 more queries = 101 queries!).
  - *Fix:* `@EntityGraph(attributePaths = "items")` or `JOIN FETCH`.
- **`@Transactional(readOnly = true)`:** Skips Hibernate dirty-checking and hints the DB/router to use a read replica.

## 4. Deep Dive: Internals & Under the Hood
- **Transaction Propagation:** `REQUIRED` (default, join existing or start new), `REQUIRES_NEW` (always suspend outer tx and start a new one—good for audit logs).
- **Optimistic Locking:** `@Version private Long version;` prevents lost updates without holding DB locks.

## 5. Code Examples
```java
public interface OrderRepository extends JpaRepository<Order, Long> {
    @EntityGraph(attributePaths = "items")
    List<Order> findByCustomerId(Long customerId);
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Svc[@Transactional] --> EM[Hibernate EntityManager - 1st Level Cache]
    EM -->|Flush on Commit| Hikari[HikariCP Pool]
    Hikari --> DB[(PostgreSQL)]
```

## 7. Real-World Usage
- **HikariCP** is Spring Boot's default, ultra-fast JDBC connection pool.

## 8. Market Standard & Best Practices
1. Set `spring.jpa.open-in-view=false` in `application.yml` (prevents holding DB connections open during JSON serialization!).
2. Always use `FetchType.LAZY` on `@ManyToOne` and `@OneToMany`.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Calling `@Transactional` on `private` methods or via `this.`:** Proxy is bypassed!

## 10. Performance, Security, and Scalability Considerations
- Use **DTO Projections** (`SELECT new com.kit.OrderSummary(...)`) for read-only lists instead of loading full entities.

## 11. Comparison with Alternatives
| Tool | Best For |
| :--- | :--- |
| **Spring Data JPA** | Standard domain CRUD |
| **jOOQ / JdbcClient** | Complex analytical SQL & bulk ops |

## 12. What's New & Upcoming
- `JdbcClient` (Spring 6.1+) offers a clean fluent API for raw SQL alongside JPA.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is the N+1 problem?* — 1 query for parents + N queries for each parent's children.
2. **Intermediate:** *Why set `open-in-view=false`?* — Avoids holding DB connections during view/JSON rendering.
3. **Advanced:** *How does `@Version` prevent lost updates?* — Hibernate adds `WHERE id=? AND version=?` and throws `OptimisticLockException` if 0 rows updated.

## 14. Hands-On Exercises & Mini Projects
1. Enable `spring.jpa.show-sql=true`, reproduce an N+1 query, and fix it with `@EntityGraph`.

## 15. Cheat Sheet
- `FetchType.LAZY` + `@EntityGraph` + `open-in-view=false` + `@Version`.

## 16. References
- Vlad Mihalcea, *High-Performance Java Persistence*
