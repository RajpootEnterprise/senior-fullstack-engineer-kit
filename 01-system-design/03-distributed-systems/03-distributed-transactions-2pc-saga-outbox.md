# Distributed Transactions: 2PC, Saga, and Outbox Pattern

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
In a monolith, a single ACID database transaction keeps `orders`, `inventory`, and `payments` consistent. In microservices, each service owns its own database. **2PC (Two-Phase Commit)**, **Saga**, and the **Transactional Outbox Pattern** solve how to keep data consistent across service boundaries.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02. Gossip, Vector Clocks & CRDTs](./02-gossip-vector-clocks-crdts.md).
- **Next:** [04. Event Sourcing & CQRS](./04-event-sourcing-and-cqrs.md).

---

## 3. Core Concepts Explained from Zero
- **Two-Phase Commit (2PC):** A coordinator asks all participants to **Prepare** (lock rows, write to undo/redo log). If all vote *Yes*, it sends **Commit**; if any votes *No*, it sends **Abort**.
  - *Problem:* Blocking protocol! If the coordinator crashes after Prepare, participants hold locks indefinitely.
- **Saga Pattern:** Breaks a distributed transaction into a sequence of local transactions. If step $k$ fails, **compensating transactions** undo steps $k-1 \dots 1$.
  - **Choreography:** Services listen to events and react (no central coordinator; good for 2–4 steps).
  - **Orchestration:** A central orchestrator (e.g., Temporal, Camunda) tells each service what to do next (best for complex workflows).
- **Transactional Outbox Pattern:** Solves the *dual-write problem* (saving to DB + publishing to Kafka). You write the business row AND an `outbox` event row in the **same local ACID transaction**, then a relay (Debezium CDC or poller) publishes it to Kafka.

---

## 4. Deep Dive: Internals & Under the Hood
- **Dual-Write Bug:** If you do `db.save(order); kafka.send(event);`, the DB can commit and Kafka can fail (lost event), or Kafka can succeed and DB rolls back (phantom event).
- **Outbox + CDC (Debezium):** Debezium tails PostgreSQL's WAL (`pgoutput`), reads new `outbox` rows, and publishes them to Kafka with **at-least-once** guarantee.

---

## 5. Code Examples

### 5.1 Transactional Outbox in Spring Boot (Java 21)
```java
@Service
public class OrderService {
    private final OrderRepository orderRepo;
    private final OutboxRepository outboxRepo;

    public OrderService(OrderRepository orderRepo, OutboxRepository outboxRepo) {
        this.orderRepo = orderRepo;
        this.outboxRepo = outboxRepo;
    }

    @Transactional
    public Order createOrder(Order order) {
        Order saved = orderRepo.save(order);
        outboxRepo.save(new OutboxEvent("OrderCreated", saved.getId(), "{\"orderId\":\"" + saved.getId() + "\"}"));
        return saved; // Both commit or both roll back atomically
    }
}
```

---

## 6. Architecture & Flow Diagrams

```mermaid
flowchart LR
    App[Order Service] -->|1. Single ACID Tx| DB[(Orders + Outbox Table)]
    DB -->|2. WAL / CDC| Debezium[Debezium Relay]
    Debezium -->|3. Publish| Kafka[Kafka Topic]
    Kafka --> Inv[Inventory Service]
```

---

## 7. Real-World Usage
- **Uber / Netflix:** Use **Temporal** (Saga Orchestrator) for long-running trip/billing workflows.
- **Shopify:** Uses the Transactional Outbox pattern with Debezium for reliable event publishing.

---

## 8. Market Standard & Best Practices
1. **Avoid 2PC/XA** across microservices; use **Saga + Outbox**.
2. Make all Saga steps and compensating actions **idempotent**.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Publishing to Kafka inside `@Transactional` without Outbox:** Causes phantom events on rollback or lost events on broker timeout.

---

## 10. Performance, Security, and Scalability Considerations
- Prune processed `outbox` rows (or partition by day and `DROP PARTITION`) so the outbox table stays small.

---

## 11. Comparison with Alternatives

| Pattern | Consistency | Availability | Complexity |
| :--- | :--- | :--- | :--- |
| **2PC** | Strong (ACID) | Low (blocking) | High |
| **Saga (Choreography)** | Eventual | High | Low–Medium |
| **Saga (Orchestration)** | Eventual | High | Medium |

---

## 12. What's New & Upcoming
- **Durable Execution Engines (Temporal, Restate):** Replace hand-rolled Saga state machines with code-first workflows that survive crashes automatically.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is the dual-write problem?*
   - **Answer:** Updating a database and a message broker in two separate non-atomic operations, risking partial failure.
2. **Intermediate:** *Choreography vs. Orchestration in Sagas?*
   - **Answer:** Choreography uses decentralized events (simple for small flows, hard to trace at scale); Orchestration uses a central coordinator (clear visibility, easier error handling).
3. **Advanced:** *How does the Outbox pattern guarantee at-least-once delivery?*
   - **Answer:** The event is persisted atomically with the business state in the DB; a CDC relay retries publishing until Kafka acknowledges, and consumers deduplicate via event ID.

---

## 14. Hands-On Exercises & Mini Projects
1. Add an `outbox_events` table to a Spring Boot app and write a `@Scheduled` relay that publishes unpublished rows to Kafka.

---

## 15. Cheat Sheet
- **2PC** = Blocking, avoid in microservices.
- **Saga** = Local txs + Compensating txs.
- **Outbox** = Business table + Outbox table in 1 ACID tx + CDC.

---

## 16. References
- Chris Richardson, *Microservices Patterns* (Manning)
- Debezium Outbox Event Router Docs
