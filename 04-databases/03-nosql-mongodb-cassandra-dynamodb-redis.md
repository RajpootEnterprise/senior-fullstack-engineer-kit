# NoSQL: MongoDB, Cassandra, DynamoDB, and Redis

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
NoSQL databases trade arbitrary `JOIN`s and multi-table ACID for **flexible schemas**, **horizontal write scaling**, and **predictable single-digit millisecond latency**.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02. Indexing & Query Plans](./02-indexing-query-plans-partitioning-replication.md).
- **Next:** [04. Vector Databases, Data Modeling & Migrations](./04-vector-databases-data-modeling-migrations.md).

## 3. Core Concepts Explained from Zero
- **Document Store (MongoDB):** JSON/BSON documents; great for hierarchical, evolving schemas.
- **Wide-Column (Cassandra / ScyllaDB):** LSM-Tree storage, masterless ring, ultra-fast writes; **query-first data modeling**.
- **Key-Value / Serverless (DynamoDB):** Single-digit ms at any scale; **Single-Table Design** with Partition Key (`PK`) + Sort Key (`SK`).

## 4. Deep Dive: Internals & Under the Hood
- **LSM-Tree (Cassandra/RocksDB):** Writes go to an in-memory **MemTable** + Commit Log, then flush to immutable **SSTables** on disk—making writes sequential and blazingly fast.

## 5. Code Examples
```json
// DynamoDB Single-Table Design Item
{
  "PK": "USER#123",
  "SK": "ORDER#2026-12-08#991",
  "totalCents": 4999,
  "status": "PAID"
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Write --> MemTable[MemTable - RAM]
    MemTable -->|Flush| SST[Immutable SSTables - Disk]
```

## 7. Real-World Usage
- **Amazon:** Uses DynamoDB for shopping carts and order lookups.
- **Discord / Apple:** Use Cassandra/ScyllaDB for massive time-series/chat writes.

## 8. Market Standard & Best Practices
1. In Cassandra/DynamoDB, **design your tables around your exact queries**, not normalized ER diagrams.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Using `SCAN` in DynamoDB or `ALLOW FILTERING` in Cassandra in production.

## 10. Performance, Security, and Scalability Considerations
- Avoid hot partition keys (e.g., `status = 'ACTIVE'`)—choose high-cardinality partition keys.

## 11. Comparison with Alternatives
| Store | Data Model | Best For |
| :--- | :--- | :--- |
| **MongoDB** | Document | Catalogs, CMS, flexible schemas |
| **Cassandra** | Wide-Column | Massive write-heavy time-series/chat |
| **DynamoDB** | Key-Value / Document | Serverless, predictable `< 10 ms` |

## 12. What's New & Upcoming
- **ScyllaDB** (C++ rewrite of Cassandra) delivers 10x lower tail latency without JVM GC pauses.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *SQL vs NoSQL?* — SQL for relational ACID & ad-hoc queries; NoSQL for horizontal write scale & flexible schemas.
2. **Intermediate:** *Why are writes so fast in Cassandra?* — LSM-Tree appends to MemTable + Commit Log sequentially (no random disk seeks).
3. **Advanced:** *What is Single-Table Design in DynamoDB?* — Storing multiple entity types in one table using overloaded `PK`/`SK` prefixes so related items can be fetched in 1 `Query`.

## 14. Hands-On Exercises & Mini Projects
1. Model `Users` and `Orders` in DynamoDB Single-Table Design.

## 15. Cheat Sheet
- **MongoDB** = Documents | **Cassandra** = LSM-Tree writes | **DynamoDB** = `PK` + `SK`.

## 16. References
- Alex DeBrie, *The DynamoDB Book*
