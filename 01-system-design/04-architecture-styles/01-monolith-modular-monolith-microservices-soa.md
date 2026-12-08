# Monolith, Modular Monolith, Microservices, and SOA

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
Choosing the right architecture style is about **organizational scale and deployment independence**, not hype. Starting with microservices for a 3-person team slows you down; keeping a 500-engineer codebase in an unmodularized monolith creates merge hell.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [03-distributed-systems/05-delivery-semantics-backpressure-resilience.md](../03-distributed-systems/05-delivery-semantics-backpressure-resilience.md).
- **Next:** [02. Event-Driven, Serverless & Cell-Based Architecture](./02-event-driven-serverless-cell-based.md).

---

## 3. Core Concepts Explained from Zero
- **Monolith:** Single deployable unit, single codebase, shared database. Simple to develop, debug, and deploy.
- **Modular Monolith:** Single deployable unit, but strictly divided into isolated domain modules (`orders`, `billing`, `users`) with enforced boundaries (e.g., Spring Modulith).
- **Microservices:** Independently deployable services organized around business capabilities, each owning its own database.
- **SOA (Service-Oriented Architecture):** Predecessor to microservices; often relied on a central **ESB (Enterprise Service Bus)** for routing/transformation.

---

## 4. Deep Dive: Internals & Under the Hood
- **Conway's Law:** *"Organizations design systems that mirror their communication structures."* Microservices exist primarily to let **independent teams** deploy without coordinating with 20 other teams.
- **Modular Monolith Advantage:** In-process method calls (`ns`) instead of network calls (`ms`), ACID transactions across modules, and easy extraction into a microservice later if needed.

---

## 5. Code Examples

### 5.1 Enforcing Module Boundaries with Spring Modulith (Java 21)
```java
// In src/test/java/.../ModularityTests.java
import org.junit.jupiter.api.Test;
import org.springframework.modulith.core.ApplicationModules;

class ModularityTests {
    @Test
    void verifiesModularStructure() {
        ApplicationModules modules = ApplicationModules.of(Application.class);
        modules.verify(); // Fails build if 'orders' accesses internal classes of 'billing'
    }
}
```

---

## 6. Architecture & Flow Diagrams

```mermaid
flowchart LR
    subgraph Modular Monolith
        M1[Orders Module] -->|Public API| M2[Billing Module]
    end
    subgraph Microservices
        S1[Orders Service] -->|HTTP / Kafka| S2[Billing Service]
    end
```

---

## 7. Real-World Usage
- **Shopify:** Runs one of the world's largest **Modular Monoliths** (Ruby on Rails) handling millions of requests/min.
- **Amazon Prime Video:** Famous case study moving a serverless/microservices monitoring pipeline *back* to a monolith, cutting infrastructure costs by ~90%.

---

## 8. Market Standard & Best Practices
1. **Start with a Modular Monolith** for new products.
2. **Extract a Microservice only when** a module has drastically different scaling needs, independent team ownership, or a different tech stack requirement.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Distributed Monolith:** Microservices that share the same database or must all be deployed together—all the complexity of microservices with none of the benefits!

---

## 10. Performance, Security, and Scalability Considerations
- Microservices trade **in-memory calls** for **network calls + serialization + distributed tracing + eventual consistency**.

---

## 11. Comparison with Alternatives

| Style | Deployment | Latency | Team Scale | Complexity |
| :--- | :--- | :--- | :--- | :--- |
| **Monolith** | Single unit | Lowest (in-process) | Small | Low |
| **Modular Monolith** | Single unit | Lowest (in-process) | Small–Medium | Low–Medium |
| **Microservices** | Independent | Higher (network) | Large (many teams) | High |

---

## 12. What's New & Upcoming
- **Spring Modulith (1.x+):** Official Spring project for building well-structured modular monoliths with automated boundary verification and outbox-backed module events.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is a Modular Monolith?*
   - **Answer:** A single deployable application organized into strictly isolated domain modules with enforced boundaries.
2. **Intermediate:** *What is a Distributed Monolith?*
   - **Answer:** A system split into separate services that are still tightly coupled (e.g., sharing a DB or requiring synchronized deployments).
3. **Advanced:** *When should you migrate from a Modular Monolith to Microservices?*
   - **Answer:** When team size/deployment contention, independent scaling requirements, or fault-isolation needs outweigh the operational cost of distributed systems.

---

## 14. Hands-On Exercises & Mini Projects
1. Create a Spring Boot app with `orders` and `inventory` packages and add `spring-modulith-starter-test` to verify module boundaries.

---

## 15. Cheat Sheet
- **Start:** Modular Monolith.
- **Scale teams/deploy independently:** Microservices (with own DBs).
- **Avoid:** Distributed Monolith.

---

## 16. References
- Martin Fowler, *MonolithFirst*
- Spring Modulith Documentation (https://spring.io/projects/spring-modulith)
