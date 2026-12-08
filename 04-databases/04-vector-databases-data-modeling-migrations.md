# Vector Databases, Data Modeling, and Schema Migrations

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
**Vector Databases** (`pgvector`, Pinecone, Qdrant) power semantic search and **RAG (Retrieval-Augmented Generation)** by finding nearest-neighbor embeddings. **Schema Migrations** (Flyway, Liquibase) version-control your SQL schema safely.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [03. NoSQL](./03-nosql-mongodb-cassandra-dynamodb-redis.md).
- **Next:** DSA — [05-data-structures-and-algorithms/01-arrays-strings-hashing-two-pointers.md](../05-data-structures-and-algorithms/01-arrays-strings-hashing-two-pointers.md).

## 3. Core Concepts Explained from Zero
- **Embeddings:** Dense float arrays (e.g., 1536 dimensions) representing semantic meaning.
- **ANN (Approximate Nearest Neighbor) & HNSW:** Graph-based index that finds similar vectors in milliseconds without scanning every row.
- **Flyway:** Versioned SQL files (`V1__init.sql`, `V2__add_index.sql`) tracked in `flyway_schema_history`.

## 4. Deep Dive: Internals & Under the Hood
- **Zero-Downtime Migrations (Expand & Contract):** Never rename/drop a column in one deploy while old app pods are still running! Add new column $\rightarrow$ dual-write $\rightarrow$ backfill $\rightarrow$ switch reads $\rightarrow$ drop old column.

## 5. Code Examples
```sql
-- pgvector HNSW Index + Cosine Similarity Search
CREATE EXTENSION IF NOT EXISTS vector;
CREATE INDEX ON documents USING hnsw (embedding vector_cosine_ops);

SELECT id, content FROM documents
ORDER BY embedding <=> '[0.1, 0.2, ...]'::vector
LIMIT 5;
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    AppV1[Old Pods] --> DB[(DB: old_col + new_col)]
    AppV2[New Pods] --> DB
```

## 7. Real-World Usage
- **pgvector** is the #1 starting choice for teams already on PostgreSQL before adding a dedicated vector DB.

## 8. Market Standard & Best Practices
1. Never use `spring.jpa.hibernate.ddl-auto=update` in production—always use **Flyway** or **Liquibase**.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Running `ALTER TABLE ... ADD COLUMN ... DEFAULT ...` or `DROP COLUMN` without checking table locks.

## 10. Performance, Security, and Scalability Considerations
- HNSW indexes live in RAM—size memory accordingly.

## 11. Comparison with Alternatives
| Tool | Best For |
| :--- | :--- |
| **pgvector** | `< 10M` vectors, teams on Postgres |
| **Qdrant / Pinecone** | Dedicated high-scale vector search |

## 12. What's New & Upcoming
- **pgvector 0.7+** added `halfvec` (50% memory savings) and binary quantization.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is Flyway?* — A versioned database migration tool.
2. **Intermediate:** *How do you rename a column with zero downtime?* — Expand & Contract (add new, dual-write, backfill, switch, drop old).
3. **Advanced:** *Why HNSW over exact kNN?* — Exact kNN is $O(N)$; HNSW gives sub-10ms approximate nearest neighbors.

## 14. Hands-On Exercises & Mini Projects
1. Set up Flyway in Spring Boot with `V1__create_users.sql`.

## 15. Cheat Sheet
- **pgvector (HNSW)** + **Flyway** + **Expand & Contract** for zero-downtime migrations.

## 16. References
- pgvector & Flyway Documentation
