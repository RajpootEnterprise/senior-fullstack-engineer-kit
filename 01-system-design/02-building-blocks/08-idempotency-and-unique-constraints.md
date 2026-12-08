# Idempotency and Unique Constraints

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
In distributed systems, networks drop packets and clients retry requests. **Idempotency** guarantees that performing the same operation multiple times has the **exact same effect** as performing it once—preventing double charges, duplicate orders, and corrupted state.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [07. Rate Limiting, Distributed Locks & ID Generation](./07-rate-limiting-distributed-locks-id-generation.md).
- **Next:** Distributed Systems — [01. Consensus, Raft, Paxos & Leader Election](../03-distributed-systems/01-consensus-raft-paxos-leader-election.md).

---

## 3. Core Concepts Explained from Zero
- **Idempotent HTTP Methods:** `GET`, `PUT`, `DELETE` are idempotent by spec; `POST` is **not** unless you add an **Idempotency-Key** header.
- **Unique Constraints:** Database-level `UNIQUE` constraints are the ultimate safety net against race conditions—two concurrent `INSERT`s with the same key cannot both succeed.

---

## 4. Deep Dive: Internals & Under the Hood
1. Client generates a UUID `Idempotency-Key` before sending `POST /payments`.
2. Server starts a DB transaction, checks `idempotency_keys` table:
   - If **not found**: inserts key (`IN_PROGRESS`), executes payment, stores response, commits.
   - If **found & `COMPLETED`**: returns the saved HTTP response immediately without re-charging.
   - If **found & `IN_PROGRESS`**: returns `409 Conflict` (concurrent retry).

---

## 5. Code Examples

### 5.1 Idempotency Table Schema (PostgreSQL)
```sql
CREATE TABLE idempotency_keys (
    idempotency_key VARCHAR(64) PRIMARY KEY,
    request_hash    VARCHAR(64) NOT NULL,
    status          VARCHAR(16) NOT NULL, -- IN_PROGRESS, COMPLETED
    response_code   INT,
    response_body   JSONB,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

---

## 6. Architecture & Flow Diagrams

```mermaid
sequenceDiagram
    participant C as Client
    participant API as Payment API
    participant DB as PostgreSQL

    C->>API: POST /pay (Idempotency-Key: k1)
    API->>DB: INSERT INTO idempotency_keys (k1, IN_PROGRESS)
    DB-->>API: OK
    API->>DB: Debit & Commit + Save Response (COMPLETED)
    API-->>C: 200 OK (network drops!)
    C->>API: Retry POST /pay (Idempotency-Key: k1)
    API->>DB: SELECT * FROM idempotency_keys WHERE key = k1
    DB-->>API: COMPLETED + saved response
    API-->>C: 200 OK (same response, no double charge)
```

---

## 7. Real-World Usage
- **Stripe:** Pioneered the `Idempotency-Key` header for all mutating `POST` requests, storing keys for 24 hours.

---

## 8. Market Standard & Best Practices
1. Always hash the request payload (`request_hash`) and reject with `422`/`400` if a client reuses an `Idempotency-Key` with a *different* body.
2. Expire old idempotency keys after 24–72 hours via a scheduled cleanup job.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Check-Then-Insert Without a DB Unique Constraint:** Two concurrent retries both see "not found" and both charge the user.

---

## 10. Performance, Security, and Scalability Considerations
- Scope idempotency keys per `user_id` (`PRIMARY KEY (user_id, idempotency_key)`) so one user cannot collide with another.

---

## 11. Comparison with Alternatives

| Approach | Race-Condition Safe? | Handles Crashes Mid-Request? |
| :--- | :--- | :--- |
| **App-level `if exists` check** | No | No |
| **Redis `SET NX` only** | Yes | Risky if Redis evicts/crashes |
| **DB `UNIQUE` + Transactional State** | **Yes** | **Yes** |

---

## 12. What's New & Upcoming
- **IETF `Idempotency-Key` HTTP Header Draft:** Standardizing `Idempotency-Key` across REST APIs.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Which HTTP methods are naturally idempotent?*
   - **Answer:** `GET`, `HEAD`, `PUT`, `DELETE`.
2. **Intermediate:** *How do you handle a client retrying while the first request is still running?*
   - **Answer:** Return `409 Conflict` (or `425 Too Early`) if the key is `IN_PROGRESS`.
3. **Advanced:** *Why is a database unique constraint better than a Redis check for payment idempotency?*
   - **Answer:** Because the idempotency record and the payment/ledger row can be committed atomically in the **same ACID transaction**.

---

## 14. Hands-On Exercises & Mini Projects
1. Add an `Idempotency-Key` filter to a Spring Boot `POST /orders` endpoint backed by PostgreSQL.

---

## 15. Cheat Sheet
- `POST` + `Idempotency-Key` + DB `UNIQUE` constraint = Safe retries.
- Validate `request_hash` to catch key reuse bugs.

---

## 16. References
- Stripe Engineering — *Designing Robust and Predictable APIs with Idempotency*
