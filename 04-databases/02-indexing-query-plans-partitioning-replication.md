# Indexing, Query Plans, Partitioning, and Replication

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
A missing index can turn a `2 ms` query into a `15-second` full table scan. Mastering **B-Tree indexes**, **`EXPLAIN ANALYZE`**, and **Table Partitioning** is the #1 skill for database performance.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01. SQL Internals & MVCC](./01-sql-internals-postgres-mysql-mvcc.md).
- **Next:** [03. NoSQL: MongoDB, Cassandra, DynamoDB & Redis](./03-nosql-mongodb-cassandra-dynamodb-redis.md).

## 3. Core Concepts Explained from Zero
- **B-Tree Index:** Balanced tree ($O(\log N)$) supporting `=`, `<`, `>`, `BETWEEN`, and `ORDER BY`.
- **Composite Index `(a, b)`:** Follows the **Leftmost Prefix Rule**—helps queries filtering on `(a)` or `(a, b)`, but **not** `(b)` alone!
- **Partial Index:** `CREATE INDEX idx_active ON orders(created_at) WHERE status = 'PENDING';` (smaller, faster).

## 4. Deep Dive: Internals & Under the Hood
- **`EXPLAIN ANALYZE`:** Executes the query and shows actual vs. estimated rows, `Seq Scan` vs `Index Scan` / `Index Only Scan`, and buffer hits.

## 5. Code Examples
```sql
CREATE INDEX CONCURRENTLY idx_orders_user_created
ON orders (user_id, created_at DESC);

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, total FROM orders WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20;
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Q[SQL Query] --> Planner[Query Planner]
    Planner -->|Small/Selective| Idx[Index Scan - B-Tree]
    Planner -->|Large % of table| Seq[Seq Scan]
```

## 7. Real-World Usage
- Always use `CREATE INDEX CONCURRENTLY` in PostgreSQL production so writes aren't locked during index creation.

## 8. Market Standard & Best Practices
1. Put **equality** columns first, **range/sort** columns last in composite indexes.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Wrapping an indexed column in a function (`WHERE LOWER(email) = 'a@b.com'`)—disables the index unless you create an expression index!

## 10. Performance, Security, and Scalability Considerations
- Every index speeds up reads but **slows down writes** (`INSERT`/`UPDATE`/`DELETE` must update all indexes).

## 11. Comparison with Alternatives
| Index Type | Best For |
| :--- | :--- |
| **B-Tree** | General `=`, `<`, `>`, `ORDER BY` |
| **GIN** | JSONB, Arrays, Full-Text (`tsvector`) |
| **BRIN** | Huge append-only time-series tables |

## 12. What's New & Upcoming
- Declarative range/hash partitioning in PostgreSQL 16+ with partition pruning.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is the Leftmost Prefix Rule?* — An index on `(a, b, c)` works for `(a)`, `(a,b)`, `(a,b,c)`, not `(b)` alone.
2. **Intermediate:** *Why use `CREATE INDEX CONCURRENTLY`?* — Builds the index without blocking concurrent `INSERT`/`UPDATE`/`DELETE`.
3. **Advanced:** *When does PostgreSQL choose a `Seq Scan` even when an index exists?* — When the table is tiny or the query returns > ~10–15% of rows.

## 14. Hands-On Exercises & Mini Projects
1. Run `EXPLAIN (ANALYZE, BUFFERS)` before and after adding a composite index on 100k rows.

## 15. Cheat Sheet
- `EXPLAIN (ANALYZE, BUFFERS)` + Leftmost Prefix + `CONCURRENTLY`.

## 16. References
- Use The Index, Luke! (https://use-the-index-luke.com)
