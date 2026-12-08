# CAP Theorem, PACELC, and Consistency Models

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
Whenever you replicate data across multiple nodes or regions, you face a fundamental trade-off: **if the network between nodes breaks, do you reject requests to stay consistent, or keep serving potentially stale data?**
**CAP**, **PACELC**, and **Consistency Models** give you the exact vocabulary and engineering framework to make this trade-off intentionally.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01. Scalability, Availability & Reliability](./01-scalability-availability-reliability.md), [02. Latency, Throughput & Back-of-the-Envelope Estimation](./02-latency-throughput-back-of-envelope.md).
- **Next:** [04. SLA, SLO, SLI & Error Budgets](./04-sla-slo-sli-error-budgets.md).

---

## 3. Core Concepts Explained from Zero

### 3.1 CAP Theorem
In a distributed data store, during a **Network Partition (P)**, you can only guarantee one of:
- **Consistency (C — Linearizability):** Every read receives the most recent write or an error.
- **Availability (A):** Every request receives a non-error response (without guarantee that it contains the most recent write).
- **Partition Tolerance (P):** The system continues to operate despite arbitrary message loss or delay between nodes.

> **Key insight:** Network partitions are *inevitable* in real networks. You cannot "choose CA" in a distributed system—your real choice during a partition is **CP** vs. **AP**.

### 3.2 PACELC Theorem
CAP only describes what happens *during a partition*. **PACELC** (Daniel Abadi, 2012) completes the picture:
- **If there is a Partition (P):** trade off **Availability (A)** vs. **Consistency (C)**.
- **Else (E — normal operation):** trade off **Latency (L)** vs. **Consistency (C)**.

### 3.3 Consistency Models (Strongest to Weakest)
1. **Linearizability (Strong Consistency):** Global real-time ordering; once a write completes, all subsequent reads see it.
2. **Sequential Consistency:** All nodes see operations in the same order, though not necessarily real-time.
3. **Causal Consistency:** Operations that are causally related (e.g., a reply to a comment) are seen in order by everyone; concurrent unrelated operations may be seen in different orders.
4. **Read-Your-Writes / Monotonic Reads:** A user always sees their own updates and never sees time go backward.
5. **Eventual Consistency:** If no new writes occur, all replicas eventually converge to the same value.

---

## 4. Deep Dive: Internals & Under the Hood

### 4.1 Quorum Reads & Writes (Dynamo-style)
In a cluster with $N$ replicas, write quorum $W$, and read quorum $R$:
$$W + R > N \implies \text{Strong Consistency (overlap guaranteed)}$$
- Example ($N = 3, W = 2, R = 2$): At least one node in the read set has the latest write.
- Tuning for fast reads: $N = 3, W = 3, R = 1$.
- Tuning for fast writes: $N = 3, W = 1, R = 3$.

---

## 5. Code Examples

### 5.1 Tunable Consistency in Cassandra / DynamoDB (Java)
```java
// DynamoDB SDK v2: Strongly Consistent Read vs. Eventually Consistent Read
import software.amazon.awssdk.services.dynamodb.DynamoDbClient;
import software.amazon.awssdk.services.dynamodb.model.GetItemRequest;
import software.amazon.awssdk.services.dynamodb.model.AttributeValue;
import java.util.Map;

public class AccountRepository {
    private final DynamoDbClient dynamoDb;

    public AccountRepository(DynamoDbClient dynamoDb) {
        this.dynamoDb = dynamoDb;
    }

    public Map<String, AttributeValue> getBalance(String accountId, boolean strongRead) {
        GetItemRequest request = GetItemRequest.builder()
                .tableName("accounts")
                .key(Map.of("account_id", AttributeValue.builder().s(accountId).build()))
                .consistentRead(strongRead) // true = CP-like, false = lower latency / AP
                .build();
        return dynamoDb.getItem(request).item();
    }
}
```

---

## 6. Architecture & Flow Diagrams

```mermaid
flowchart TD
    P{Network Partition?}
    P -->|Yes| PC[Choose C: Reject writes/reads on minority]
    P -->|Yes| PA[Choose A: Serve potentially stale data]
    P -->|No - Normal| EL[Choose L: Async replication, low latency]
    P -->|No - Normal| EC[Choose C: Sync replication, higher latency]
```

---

## 7. Real-World Usage
- **CP Systems:** ZooKeeper, etcd, HBase, Google Spanner (locks, leader election, financial ledgers).
- **AP Systems:** Cassandra, DynamoDB (default), Riak (shopping carts, user activity feeds, metrics).
- **PostgreSQL / MySQL:** Single-primary is CP for writes; read replicas are asynchronously replicated (PC/EL or PC/EC depending on synchronous commit settings).

---

## 8. Market Standard & Best Practices
1. Default to **Read-Your-Writes** for user-facing profiles/settings (route a user's reads to the primary for a few seconds after a write).
2. Use **CP** for money, inventory, and auth; use **AP** for analytics, likes, and views.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Claiming "Our database is CA":** Distributed systems cannot avoid partitions.
- **Using Eventual Consistency for Inventory/Banking:** Leads to double-spending and overselling.

---

## 10. Performance, Security, and Scalability Considerations
- Synchronous cross-region replication adds `50 ms–150 ms` to every write. Use **local-region quorum** or **async replication** when latency matters.

---

## 11. Comparison with Alternatives

| System | PACELC Classification | Typical Use Case |
| :--- | :--- | :--- |
| **DynamoDB / Cassandra** | PA/EL (tunable) | High-throughput feeds, carts |
| **ZooKeeper / etcd** | PC/EC | Service discovery, distributed locks |
| **Google Spanner** | PC/EC | Global strongly consistent SQL |

---

## 12. What's New & Upcoming
- **Distributed SQL (CockroachDB, YugabyteDB, Spanner):** Combining SQL ACID semantics with horizontal sharding and Raft consensus across regions.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Why can't a distributed system have both C and A during a partition?*
   - **Answer:** If two nodes cannot communicate, either one refuses requests (sacrificing A) or both accept writes and diverge (sacrificing C).
2. **Intermediate:** *What does $W + R > N$ guarantee?*
   - **Answer:** It guarantees that the read quorum and write quorum overlap by at least one node, ensuring the latest write is seen.
3. **Advanced:** *How does PACELC improve on CAP?*
   - **Answer:** CAP ignores normal-operation latency; PACELC explicitly models the Latency vs. Consistency trade-off when there is no partition.

---

## 14. Hands-On Exercises & Mini Projects
1. Configure a 3-node PostgreSQL/Patroni or Cassandra cluster in Docker, block network traffic to 1 node, and observe read/write behavior.

---

## 15. Cheat Sheet
- **CAP:** During Partition $\rightarrow$ **CP** (correctness) or **AP** (uptime).
- **PACELC:** Partition? A vs C. Else? L vs C.
- **Quorum:** $W + R > N$ for strong consistency.

---

## 16. References
- Eric Brewer, *CAP Twelve Years Later*
- Daniel Abadi, *Consistency Tradeoffs in Modern Distributed Database System Design* (PACELC)
- Martin Kleppmann, *Designing Data-Intensive Applications*, Ch. 5 & 9
