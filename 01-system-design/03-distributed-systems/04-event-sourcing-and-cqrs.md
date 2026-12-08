# Event Sourcing and CQRS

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
Traditional CRUD overwrites state in place—you know the *current* balance, but not *how* it got there. **Event Sourcing** stores every state change as an immutable sequence of events. **CQRS (Command Query Responsibility Segregation)** separates the **Write model** (commands) from the **Read model** (optimized projections).

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [03. Distributed Transactions: 2PC, Saga & Outbox](./03-distributed-transactions-2pc-saga-outbox.md).
- **Next:** [05. Delivery Semantics, Backpressure & Resilience](./05-delivery-semantics-backpressure-resilience.md).

---

## 3. Core Concepts Explained from Zero
- **Event Sourcing:** Instead of `UPDATE accounts SET balance = 90`, you append `MoneyWithdrawn(amount=10)` to an immutable **Event Store**. Current state = replaying all events.
- **CQRS:**
  - **Command side:** Validates business rules and appends events (optimized for writes).
  - **Query side:** Listens to events and updates denormalized read views (PostgreSQL, Elasticsearch, Redis) optimized for fast reads.

---

## 4. Deep Dive: Internals & Under the Hood
- **Snapshots:** Replaying 100,000 events on every read is slow. Store a **snapshot** every $N$ events (e.g., every 100 events) and replay only events after the snapshot.
- **Optimistic Concurrency:** Event stores use an `expected_version` column (`UNIQUE (aggregate_id, version)`) to prevent concurrent writes from corrupting the stream.

---

## 5. Code Examples

### 5.1 Event-Sourced Bank Account (Java 21)
```java
import java.util.List;

sealed interface AccountEvent permits Deposited, Withdrawn {}
record Deposited(long amount) implements AccountEvent {}
record Withdrawn(long amount) implements AccountEvent {}

public class BankAccount {
    private long balance = 0;

    public void apply(AccountEvent event) {
        switch (event) {
            case Deposited d -> balance += d.amount();
            case Withdrawn w -> balance -= w.amount();
        }
    }

    public static BankAccount replay(List<AccountEvent> history) {
        BankAccount acc = new BankAccount();
        history.forEach(acc::apply);
        return acc;
    }

    public long getBalance() { return balance; }
}
```

---

## 6. Architecture & Flow Diagrams

```mermaid
flowchart LR
    C[Command: Withdraw] --> Write[Write Service]
    Write -->|Append Event| ES[(Event Store)]
    ES -->|Stream Events| Proj[Projector]
    Proj -->|Update| ReadDB[(Read View / Elasticsearch)]
    Q[Query: Get Balance] --> ReadDB
```

---

## 7. Real-World Usage
- **Banking / Accounting Ledgers:** Immutable audit trail of every credit and debit.
- **Git:** Version control is literally event sourcing (commits = events, working tree = projection).

---

## 8. Market Standard & Best Practices
1. **Use CQRS without Event Sourcing** when you just need separate read/write scaling.
2. **Version your events** (`OrderCreatedV1`, `OrderCreatedV2`)—never mutate historical events in place.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Using Event Sourcing for Simple CRUD:** Massive overkill for a basic blog or settings page.

---

## 10. Performance, Security, and Scalability Considerations
- **GDPR "Right to be Forgotten":** Encrypt PII in events with a per-user key; to "delete" the user, delete the encryption key (**crypto-shredding**).

---

## 11. Comparison with Alternatives

| Pattern | Audit Trail | Complexity | Best For |
| :--- | :--- | :--- | :--- |
| **CRUD** | None (unless added) | Low | Standard apps |
| **CQRS only** | Standard | Medium | Read/write scale mismatch |
| **Event Sourcing + CQRS** | Complete, immutable | High | Ledgers, compliance, time-travel |

---

## 12. What's New & Upcoming
- **EventStoreDB / Marten (.NET) / Axon (Java):** Mature frameworks for Event Sourcing + CQRS with built-in projections and snapshots.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is CQRS?*
   - **Answer:** Separating the write (Command) model from the read (Query) model so each can be scaled and optimized independently.
2. **Intermediate:** *How do you speed up replaying long event streams?*
   - **Answer:** Take periodic **snapshots** of the aggregate state and replay only events since the last snapshot.
3. **Advanced:** *How do you handle GDPR deletion in an immutable event store?*
   - **Answer:** **Crypto-shredding**—encrypt PII fields with a per-user key and delete the key when the user requests deletion.

---

## 14. Hands-On Exercises & Mini Projects
1. Extend `BankAccount` above with `expectedVersion` optimistic locking.

---

## 15. Cheat Sheet
- **Event Sourcing** = Append-only event log + replay + snapshots.
- **CQRS** = Separate Command & Query models (eventually consistent).

---

## 16. References
- Martin Fowler, *CQRS* & *Event Sourcing*
- Greg Young, *CQRS Documents*
