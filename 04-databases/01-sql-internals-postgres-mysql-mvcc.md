# SQL Internals: PostgreSQL, MySQL, Transactions, and MVCC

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
Relational databases (**PostgreSQL**, **MySQL/InnoDB**) guarantee **ACID** transactions and allow concurrent readers and writers without blocking each other using **MVCC (Multi-Version Concurrency Control)**.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [03-spring-ecosystem/05-spring-data-jpa-hibernate-transactions.md](../03-spring-ecosystem/05-spring-data-jpa-hibernate-transactions.md).
- **Next:** [02. Indexing, Query Plans, Partitioning & Replication](./02-indexing-query-plans-partitioning-replication.md).

## 3. Core Concepts Explained from Zero
- **ACID:** Atomicity (all or nothing), Consistency (constraints/triggers valid), Isolation (concurrent txs don't corrupt each other), Durability (WAL survives crashes).
- **Isolation Levels:** `READ COMMITTED` (Postgres default) vs. `REPEATABLE READ` (MySQL InnoDB default) vs. `SERIALIZABLE`.
- **MVCC:** Instead of locking rows for readers, the DB keeps multiple versions of a row (`xmin`/`xmax` in Postgres; undo logs in MySQL) so readers see a consistent snapshot without blocking writers.

## 4. Deep Dive: Internals & Under the Hood
- **WAL (Write-Ahead Log):** Every change is appended sequentially to the WAL *before* modifying data pages on disk, enabling fast crash recovery.
- **PostgreSQL `VACUUM`:** Reclaims dead tuple versions left behind by MVCC updates/deletes.

## 5. Code Examples
```sql
BEGIN;
SELECT balance FROM accounts WHERE id = 1 FOR UPDATE;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
COMMIT;
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Tx[Transaction] -->|1. Append| WAL[Write-Ahead Log]
    Tx -->|2. Modify| Buf[Shared Buffer Pool]
    Buf -->|Async Checkpoint| Disk[(Data Files)]
```

## 7. Real-World Usage
- **PostgreSQL** is the default choice for modern greenfield backends (JSONB, CTEs, `pgvector`, strict SQL compliance).

## 8. Market Standard & Best Practices
1. Keep transactions **short**—long-running transactions block `VACUUM` and hold locks.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Calling external HTTP APIs (Stripe/OpenAI) *inside* an open `@Transactional` DB transaction—holds DB connections hostage!

## 10. Performance, Security, and Scalability Considerations
- Monitor **autovacuum** lag and **deadlocks** in PostgreSQL.

## 11. Comparison with Alternatives
| Engine | Default Isolation | MVCC Mechanism |
| :--- | :--- | :--- |
| **PostgreSQL** | `READ COMMITTED` | Tuple versions (`xmin`/`xmax`) + `VACUUM` |
| **MySQL (InnoDB)** | `REPEATABLE READ` | Undo Log rollback segments |

## 12. What's New & Upcoming
- **PostgreSQL 17 / 18:** Improved `VACUUM` memory usage, async I/O, and native UUIDv7 support (PG 18). *(VERIFY exact PG 18 release notes).*

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is ACID?* — Atomicity, Consistency, Isolation, Durability.
2. **Intermediate:** *How does MVCC allow readers not to block writers?* — Readers read a snapshot of older row versions while writers create new versions.
3. **Advanced:** *Why is PostgreSQL `VACUUM` necessary?* — Updates/deletes mark old tuples dead rather than overwriting in-place; `VACUUM` reclaims that space.

## 14. Hands-On Exercises & Mini Projects
1. Open two `psql` terminals, start `BEGIN;` in both, and observe MVCC snapshot isolation.

## 15. Cheat Sheet
- **ACID** + **WAL** + **MVCC** + **Short Transactions**.

## 16. References
- PostgreSQL Internals (Egor Rogov)
