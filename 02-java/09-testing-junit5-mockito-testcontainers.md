# Java Testing: JUnit 5, Mockito, and Testcontainers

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
Modern Java testing pairs **JUnit 5** + **Mockito** for fast unit tests with **Testcontainers** for real PostgreSQL/Kafka/Redis integration tests in Docker.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [08. Reflection, Annotations, Serialization & Build Tools](./08-reflection-annotations-serialization-build-tools.md).
- **Next:** [10. Java 8 to Latest LTS & Upcoming Releases](./10-java-8-to-latest-lts-and-upcoming-releases.md).

## 3. Core Concepts Explained from Zero
- **JUnit 5:** `@Test`, `@ParameterizedTest`, `@BeforeEach`, `assertThrows`.
- **Mockito:** `@Mock`, `@InjectMocks`, `when(...).thenReturn(...)`, `verify(...)`.
- **Testcontainers:** Spins up real Docker containers (PostgreSQL, Kafka, Redis) during integration tests and cleans them up automatically.

## 4. Deep Dive: Internals & Under the Hood
- **Why Testcontainers > H2:** H2 in-memory DB behaves differently from PostgreSQL (JSONB, `FOR UPDATE`, CTEs, Flyway migrations). Testcontainers tests against the **exact** production engine.

## 5. Code Examples
```java
@SpringBootTest
@Testcontainers
class OrderRepositoryIT {
    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:16-alpine");

    @Test
    void savesAndFindsOrder() {
        // Runs against real PostgreSQL in Docker
    }
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    JUnit[JUnit 5 Test] -->|Unit| Mockito[Mockito Mocks]
    JUnit -->|Integration| TC[Testcontainers -> Real Postgres/Kafka]
```

## 7. Real-World Usage
- **Spring Boot 3.1+:** `@ServiceConnection` auto-configures datasource/Kafka properties from `@Container` fields.

## 8. Market Standard & Best Practices
1. Use **Mockito** for pure business logic; use **Testcontainers** for repositories, SQL, and messaging.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Mocking repositories in integration tests (misses SQL syntax/migration bugs).

## 10. Performance, Security, and Scalability Considerations
- Reuse a **singleton container** across test classes to avoid restarting Postgres for every class.

## 11. Comparison with Alternatives
| Tool | Speed | Realism |
| :--- | :--- | :--- |
| **Mockito** | Milliseconds | Low (mocked) |
| **H2 In-Memory** | Fast | Medium (SQL dialect gaps) |
| **Testcontainers** | Seconds | **100% Production-like** |

## 12. What's New & Upcoming
- Spring Boot `@ServiceConnection` eliminates `@DynamicPropertySource` boilerplate.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *`@Mock` vs `@Spy`?* — `@Mock` stubs everything; `@Spy` wraps a real object and allows partial stubbing.
2. **Intermediate:** *Why prefer Testcontainers over H2?* — Real PostgreSQL/MySQL semantics, indexes, and Flyway migrations.
3. **Advanced:** *How do you keep Testcontainers fast in CI?* — Singleton containers + Docker layer caching.

## 14. Hands-On Exercises & Mini Projects
1. Write a `@ParameterizedTest` with `@CsvSource` and a Testcontainers Postgres test.

## 15. Cheat Sheet
- **JUnit 5** + **Mockito** (unit) + **Testcontainers** (integration).

## 16. References
- Testcontainers Documentation (https://testcontainers.com)
