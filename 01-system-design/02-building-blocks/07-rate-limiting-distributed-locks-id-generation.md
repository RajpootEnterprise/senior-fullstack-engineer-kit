# Rate Limiting, Distributed Locks, and ID Generation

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
Three essential coordination primitives in distributed systems:
1. **Rate Limiting:** Protects APIs from abuse, DDoS, and noisy neighbors.
2. **Distributed Locks:** Ensures only one worker executes a critical section (e.g., charging a card or running a cron job) at a time.
3. **Distributed ID Generation:** Generates globally unique, sortable IDs without a single database auto-increment bottleneck.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [06. Blob Storage & Search](./06-blob-storage-and-search-elasticsearch.md).
- **Next:** [08. Idempotency & Unique Constraints](./08-idempotency-and-unique-constraints.md).

---

## 3. Core Concepts Explained from Zero

### 3.1 Rate Limiting Algorithms
- **Token Bucket:** A bucket holds $B$ tokens and refills at $R$ tokens/sec. Allows short bursts up to $B$.
- **Leaky Bucket:** Requests enter a FIFO queue and drain at a constant rate (smooths traffic).
- **Fixed Window Counter:** Counts requests per minute (`12:01`, `12:02`). *Flaw:* 2x burst at window boundaries.
- **Sliding Window Counter:** Weighted average of current + previous window; accurate and memory-efficient.

### 3.2 Distributed Locks
- **Redis `SET key value NX PX 30000`:** Acquires lock only if not exists (`NX`) with a 30s TTL (`PX`) so a crashed worker doesn't hold the lock forever.
- **Fencing Tokens:** A monotonically increasing number issued with each lock; storage rejects writes with older tokens (protects against GC pauses).

### 3.3 Distributed ID Generation
- **UUID v4:** 128-bit random. Easy, zero coordination, but **not sortable** and causes B-Tree index fragmentation in SQL.
- **UUID v7 / ULID:** 128-bit, **time-ordered** + random. Great for DB primary keys.
- **Twitter Snowflake:** 64-bit integer: `1 bit (0) + 41 bits timestamp + 10 bits machine ID + 12 bits sequence`. Generates 4,096 IDs/ms per machine.

---

## 4. Deep Dive: Internals & Under the Hood
- **Atomic Rate Limiting in Redis:** Use a **Lua script** so `GET` + `INCR` + `EXPIRE` execute atomically in one network round-trip.

---

## 5. Code Examples

### 5.1 Redis Atomic Sliding/Fixed Window Rate Limiter (Lua)
```lua
-- KEYS[1] = rate_limit:user_123
-- ARGV[1] = limit (e.g. 100), ARGV[2] = window_seconds (e.g. 60)
local current = redis.call("INCR", KEYS[1])
if current == 1 then
    redis.call("EXPIRE", KEYS[1], ARGV[2])
end
if current > tonumber(ARGV[1]) then
    return 0 -- rejected
end
return 1 -- allowed
```

---

## 6. Architecture & Flow Diagrams

```mermaid
flowchart LR
    C[Client] --> GW[API Gateway]
    GW -->|Lua Script| R[(Redis Rate Limiter)]
    R -->|Allowed| App[Backend Service]
    R -->|Exceeded| E429[429 Too Many Requests + Retry-After]
```

---

## 7. Real-World Usage
- **Stripe:** Uses Token Bucket rate limiters in Redis and `429` with `Retry-After` headers.
- **Discord / Twitter:** Use 64-bit Snowflake IDs for every message and tweet.

---

## 8. Market Standard & Best Practices
1. Return `429 Too Many Requests` with `X-RateLimit-Remaining` and `Retry-After` headers.
2. Prefer **UUID v7** or **Snowflake** over UUID v4 for SQL primary keys.
3. Always pair distributed locks with **fencing tokens** for correctness.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Non-Atomic `GET` then `SET` in Redis:** Causes race conditions under concurrency. Always use Lua or `SET NX PX`.
- **Unlocking Someone Else's Lock:** Always check `value == my_lock_token` in Lua before `DEL`.

---

## 10. Performance, Security, and Scalability Considerations
- Fail-open vs. Fail-closed: If Redis goes down, non-critical rate limiters should **fail-open** (allow traffic) so your whole API doesn't go down.

---

## 11. Comparison with Alternatives

| ID Type | Size | Sortable | Coordination |
| :--- | :--- | :--- | :--- |
| **DB Auto-Increment** | 64-bit | Yes | Single DB (SPOF) |
| **UUID v4** | 128-bit | No | None |
| **UUID v7 / ULID** | 128-bit | Yes (ms) | None |
| **Snowflake** | 64-bit | Yes (ms) | Machine ID |

---

## 12. What's New & Upcoming
- **UUID v7 (RFC 9562, 2024):** Standardized time-ordered UUIDs, natively supported in PostgreSQL 18+ and modern libraries.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What HTTP status code should a rate limiter return?*
   - **Answer:** `429 Too Many Requests`, ideally with a `Retry-After` header.
2. **Intermediate:** *Why is UUID v4 bad for PostgreSQL/MySQL clustered indexes?*
   - **Answer:** Randomness causes random B-Tree page splits and poor cache locality; UUID v7/Snowflake are sequential.
3. **Advanced:** *Why is Redis `SET NX PX` alone not 100% safe for critical mutual exclusion?*
   - **Answer:** A long GC pause can cause the lock TTL to expire while the worker still thinks it holds the lock. Fencing tokens solve this.

---

## 14. Hands-On Exercises & Mini Projects
1. Implement a 64-bit Snowflake ID generator in Java.

---

## 15. Cheat Sheet
- **Rate Limiting:** Token Bucket (bursts), Sliding Window (accurate).
- **Locks:** `SET NX PX` + Lua unlock + Fencing tokens.
- **IDs:** UUID v7 (128-bit) or Snowflake (64-bit).

---

## 16. References
- Martin Kleppmann, *How to do distributed locking*
- RFC 9562 — *Universally Unique IDentifiers (UUIDs)*
