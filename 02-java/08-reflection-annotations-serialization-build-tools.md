# Reflection, Annotations, Serialization, and Build Tools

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
Frameworks like Spring and Jackson rely on **Annotations** and **Reflection** to wire beans and serialize JSON. **Maven** and **Gradle** manage dependencies, builds, and plugins.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [07. JVM Internals](./07-jvm-internals-memory-gc-jit-jfr.md).
- **Next:** [09. Testing: JUnit 5, Mockito & Testcontainers](./09-testing-junit5-mockito-testcontainers.md).

## 3. Core Concepts Explained from Zero
- **Annotations (`@Retention(RetentionPolicy.RUNTIME)`):** Metadata attached to classes/methods read at compile time (Lombok, MapStruct) or runtime (Spring).
- **Reflection:** Inspecting/invoking classes and methods dynamically at runtime.
- **Serialization:** Converting objects to JSON (Jackson) or binary (Protobuf). Avoid Java's built-in `ObjectInputStream` (security vulnerabilities).

## 4. Deep Dive: Internals & Under the Hood
- **Maven vs. Gradle:** Maven uses declarative XML (`pom.xml`) and fixed lifecycles; Gradle uses Groovy/Kotlin DSL with incremental build caching.

## 5. Code Examples
```java
// Custom Runtime Annotation
@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.METHOD)
public @interface Timed {}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Src[Java + Annotations] -->|Compile-time APT| Gen[Generated Code - MapStruct]
    Src -->|Runtime Reflection| Spring[Spring DI / Jackson]
```

## 7. Real-World Usage
- **MapStruct:** Compile-time annotation processing (zero reflection overhead) vs. runtime reflection mappers.

## 8. Market Standard & Best Practices
1. Never deserialize untrusted data with Java `Serializable` (`ObjectInputStream`). Use JSON (Jackson) or Protobuf.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Heavy reflection in hot loops—cache `Method` handles or use `MethodHandles.Lookup`.

## 10. Performance, Security, and Scalability Considerations
- Compile-time code generation (AOT/MapStruct) is required for **GraalVM Native Images** to minimize reflection hints.

## 11. Comparison with Alternatives
| Build Tool | Config | Speed |
| :--- | :--- | :--- |
| **Maven** | XML (`pom.xml`) | Predictable |
| **Gradle** | Kotlin/Groovy DSL | Faster incremental builds |

## 12. What's New & Upcoming
- Spring Boot 3+ AOT (Ahead-of-Time) processing replaces runtime reflection with generated code for GraalVM.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *`RetentionPolicy.SOURCE` vs `RUNTIME`?* — `SOURCE` is discarded by compiler; `RUNTIME` is available via reflection.
2. **Intermediate:** *Why is Java's `Serializable` discouraged?* — Gadget-chain RCE vulnerabilities and brittle `serialVersionUID` versioning.
3. **Advanced:** *How does Spring avoid slow reflection in Native Images?* — Ahead-of-Time (AOT) code generation at build time.

## 14. Hands-On Exercises & Mini Projects
1. Write a `@LogExecutionTime` annotation and a tiny reflection runner that times annotated methods.

## 15. Cheat Sheet
- Annotations (`RUNTIME` vs `SOURCE`) + Jackson/Protobuf (avoid `ObjectInputStream`) + Maven/Gradle.

## 16. References
- Maven & Gradle Official Docs
