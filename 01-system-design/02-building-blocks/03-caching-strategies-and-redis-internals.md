# Caching Strategies and Redis Internals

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
**Caching** stores frequently accessed data in fast in-memory storage (RAM) so requests don't have to hit slow disk-based databases. **Redis** is the industry-standard in-memory data store, delivering sub-millisecond (`< 1 ms`) latency and supporting rich data structures.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02. CDN and API Gateway](./02-cdn-and-api-gateway.md).
- **Next:** [04. Databases, Sharding, Replication & Consistent Hashing](./04-databases-sharding-replication-consistent-hashing.md).

---

## 3. Core Concepts Explained from Zero

### 3.1 Caching Strategies
1. **Cache-Aside (Lazy Loading):** App checks cache $\rightarrow$ on miss, reads DB, writes to cache, returns data. *(Most common).*
2. **Read-Through:** Cache itself sits in front of DB and loads from DB on a miss.
3. **Write-Through:** App writes to cache, cache synchronously writes to DB (consistent, higher write latency).
4. **Write-Back (Write-Behind):** App writes to cache, cache flushes to DB asynchronously (ultra-fast writes, risk of data loss on crash).

### 3.2 Eviction Policies
When cache memory is full:
- **LRU (Least Recently Used):** Evicts the item not accessed for the longest time.
- **LFU (Least Frequently Used):** Evicts the item accessed the fewest times.
- **TTL (Time-To-Live):** Automatic expiration after $N$ seconds.

---

## 4. Deep Dive: Internals & Under the Hood

### 4.1 Cache Failure Modes & Fixes
- **Cache Stampede (Thundering Herd):** A popular key expires and 10,000 requests hit the DB simultaneously.
  - *Fix:* **Mutex/singleflight lock** (only 1 request recomputes; others wait) or **jittered TTLs** (`baseTTL + random(0, 60s)`).
- **Cache Penetration:** Requests for non-existent keys (`id=-1`) always miss cache and hit DB.
  - *Fix:* Cache `null`/empty results with a short TTL, or use a **Bloom Filter**.
- **Cache Avalanche:** Thousands of keys expire at the exact same second.
  - *Fix:* Add random jitter to TTLs.

### 4.2 Redis Internals
- **Single-Threaded Event Loop:** Redis executes commands on a single main thread using non-blocking I/O multiplexing (`epoll`/`kqueue`), avoiding lock contention. (I/O threads in Redis 6+ handle network socket read/write parsing).
- **Persistence:** **RDB** (point-in-time snapshots) and **AOF** (Append-Only File logging every write).

---

## 5. Code Examples

### 5.1 Cache-Aside with Jittered TTL (Java / Spring Data Redis)
```java
// Java 21 + Spring Data Redis
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Service;
import java.time.Duration;
import java.util.concurrent.ThreadLocalRandom;

@Service
public class ProductCacheService {
    private final StringRedisTemplate redis;

    public ProductCacheService(StringRedisTemplate redis) {
        this.redis = redis;
    }

    public String getProduct(String id) {
        String key = "product:" + id;
        String cached = redis.opsForValue().get(key);
        if (cached != null) return cached;

        // Simulate DB fetch
        String fromDb = "{\"id\":\"" + id + "\",\"name\":\"Widget\"}";
        long jitterSeconds = ThreadLocalRandom.current().nextLong(0, 60);
        redis.opsForValue().set(key, fromDb, Duration.ofSeconds(300 + jitterSeconds));
        return fromDb;
    }
}
```

---

## 6. Architecture & Flow Diagrams

```mermaid
flowchart LR
    App[App Server] -->|1. GET key| Redis[(Redis Cache)]
    Redis -->|Hit| App
    Redis -->|Miss| DB[(PostgreSQL)]
    DB -->|2. Return Row| App
    App -->|3. SET key + TTL| Redis
```

---

## 7. Real-World Usage
- **Twitter / X:** Uses Redis clusters for home timeline caching and rate-limiting counters.
- **GitHub:** Uses Memcached/Redis for repository metadata and session caching.

---

## 8. Market Standard & Best Practices
1. Always set a **TTL** on cached keys (never unbounded memory).
2. Add **random jitter** to TTLs to prevent cache avalanches.
3. Keep values small (`< 100 KB`); compress large JSON payloads.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Using `KEYS *` in Production:** Blocks the single-threaded Redis event loop. Always use `SCAN`.
- **Dual-Write Race Conditions:** Updating DB then cache without versioning can leave stale data. Prefer **delete-cache-after-DB-write** (or CDC/Debezium).

---

## 10. Performance, Security, and Scalability Considerations
- Enable **TLS** and **AUTH/ACL** on Redis; never expose port `6379` to the public internet.
- Use **Redis Cluster** (16,384 hash slots) when data exceeds a single node's RAM.

---

## 11. Comparison with Alternatives

| Store | Data Structures | Persistence | Multi-Threaded |
| :--- | :--- | :--- | :--- |
| **Redis** | Strings, Hashes, Lists, Sets, ZSets, Streams | RDB + AOF | Single-threaded core (I/O threads in 6+) |
| **Memcached** | Key-Value (Strings) | None | Multi-threaded |
| **Caffeine (Local)** | In-JVM Map | None | Multi-threaded |

---

## 12. What's New & Upcoming
- **Valkey (Linux Foundation):** Open-source fork of Redis 7.2.4 created in 2024 after Redis's license change, widely adopted by AWS, GCP, and Linux distros.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is Cache-Aside?*
   - **Answer:** The app checks the cache first; on a miss, it queries the DB and populates the cache.
2. **Intermediate:** *How do you prevent a Cache Stampede?*
   - **Answer:** Use a distributed/local lock (singleflight) so only one request recomputes the value, plus jittered TTLs.
3. **Advanced:** *Why is Redis so fast despite being single-threaded?*
   - **Answer:** In-memory data access, non-blocking I/O multiplexing (`epoll`), and zero lock/context-switch overhead.

---

## 14. Hands-On Exercises & Mini Projects
1. Run Redis in Docker and benchmark `GET`/`SET` with `redis-benchmark`.

---

## 15. Cheat Sheet
- **Cache-Aside** = App manages cache + DB.
- **Stampede fix** = Singleflight lock + TTL jitter.
- **Penetration fix** = Cache `null` + Bloom Filter.
- **Never run `KEYS *`** in prod; use `SCAN`.

---

## 16. References
- Redis Documentation (https://redis.io/docs)
- Valkey Project (https://valkey.io)
