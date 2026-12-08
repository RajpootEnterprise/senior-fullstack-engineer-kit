# Databases: Sharding, Replication, Partitioning, and Consistent Hashing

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
A single database server eventually hits limits on **storage**, **write throughput**, or **read throughput**. **Replication** scales reads and provides fault tolerance; **Partitioning & Sharding** scale writes and storage across multiple machines; **Consistent Hashing** minimizes data movement when nodes are added or removed.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [03. Caching Strategies & Redis Internals](./03-caching-strategies-and-redis-internals.md).
- **Next:** [05. Message Queues & Streaming (Kafka, RabbitMQ)](./05-message-queues-and-streaming-kafka-rabbitmq.md).

---

## 3. Core Concepts Explained from Zero
- **Replication (Leader–Follower / Primary–Replica):**
  - Writes go to the **Primary**; **Replicas** copy changes (via WAL/binlog) and serve reads.
  - **Synchronous:** Zero data loss, higher write latency.
  - **Asynchronous:** Fast writes, risk of replication lag / losing recent writes on failover.
- **Partitioning (Vertical vs. Horizontal):**
  - **Vertical:** Split columns/tables into separate DBs (e.g., `users_db`, `orders_db`).
  - **Horizontal (Sharding):** Split rows across multiple DB instances using a **shard key** (e.g., `user_id % 4`).

---

## 4. Deep Dive: Internals & Under the Hood

### 4.1 Consistent Hashing
With naive `hash(key) % N`, adding 1 node ($N \rightarrow N+1$) remaps almost **100% of keys**, causing massive cache misses or data migration.
**Consistent Hashing** places both nodes and keys on a $0 \text{ to } 2^{32}-1$ hash ring:
- A key belongs to the first node clockwise from `hash(key)`.
- Adding/removing a node only moves $\approx 1/N$ of keys.
- **Virtual Nodes (vnodes):** Each physical node gets 100–200 positions on the ring to prevent uneven hotspots.

---

## 5. Code Examples

### 5.1 Consistent Hashing Ring in Java
```java
// Java 21: Minimal Consistent Hash Ring with Virtual Nodes
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.SortedMap;
import java.util.TreeMap;

public class ConsistentHashRing {
    private final SortedMap<Long, String> ring = new TreeMap<>();
    private final int virtualNodes;

    public ConsistentHashRing(int virtualNodes) {
        this.virtualNodes = virtualNodes;
    }

    public void addNode(String node) {
        for (int i = 0; i < virtualNodes; i++) {
            ring.put(hash(node + "#" + i), node);
        }
    }

    public String getNode(String key) {
        if (ring.isEmpty()) return null;
        long h = hash(key);
        SortedMap<Long, String> tail = ring.tailMap(h);
        long target = tail.isEmpty() ? ring.firstKey() : tail.firstKey();
        return ring.get(target);
    }

    private long hash(String input) {
        try {
            byte[] digest = MessageDigest.getInstance("MD5")
                    .digest(input.getBytes(StandardCharsets.UTF_8));
            return ((long) (digest[0] & 0xFF) << 24) | ((digest[1] & 0xFF) << 16)
                 | ((digest[2] & 0xFF) << 8) | (digest[3] & 0xFF);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
```

---

## 6. Architecture & Flow Diagrams

```mermaid
flowchart TD
    App[App / Router] -->|Writes| P[(Primary Shard 1)]
    App -->|Writes| P2[(Primary Shard 2)]
    P -->|Async WAL| R1[(Replica 1A)]
    P2 -->|Async WAL| R2[(Replica 2A)]
```

---

## 7. Real-World Usage
- **Discord:** Sharded Cassandra/ScyllaDB by `channel_id` and `bucket` (time window) to handle trillions of messages without hot partitions.
- **YouTube (Vitess):** Shards MySQL horizontally for massive scale.

---

## 8. Market Standard & Best Practices
1. **Don't shard too early:** A single well-indexed PostgreSQL instance handles 10k+ QPS and TBs of data. Add read replicas first.
2. **Choose a high-cardinality shard key** (`user_id`, `tenant_id`) to avoid hot shards.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Celebrity / Hot-Key Problem:** Sharding by `celebrity_id` overloads one shard. *Fix:* Add a random suffix (`celebrity_id#0..9`) for writes or cache aggressively.
- **Cross-Shard Joins:** Joins across shards are slow; denormalize or aggregate in the application layer.

---

## 10. Performance, Security, and Scalability Considerations
- Monitor **replication lag**; if lag > 1s, route read-your-writes traffic back to the Primary.

---

## 11. Comparison with Alternatives

| Strategy | Scales Reads | Scales Writes | Complexity |
| :--- | :--- | :--- | :--- |
| **Read Replicas** | Yes | No | Low |
| **Vertical Partitioning** | Moderate | Moderate | Medium |
| **Horizontal Sharding** | Yes | Yes | High |

---

## 12. What's New & Upcoming
- **Serverless / Distributed SQL (CockroachDB, Vitess, Citus):** Automate sharding and Raft-based replication behind standard SQL.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is the difference between replication and sharding?*
   - **Answer:** Replication copies the *same* data to multiple nodes; sharding splits *different* subsets of data across nodes.
2. **Intermediate:** *Why do we use virtual nodes in consistent hashing?*
   - **Answer:** To distribute keys evenly across physical nodes and avoid hotspots when nodes are added/removed.
3. **Advanced:** *How do you handle a hot shard?*
   - **Answer:** Compound shard keys (e.g., `key + random_bucket`), read replicas, or a caching layer in front of the hot key.

---

## 14. Hands-On Exercises & Mini Projects
1. Run `ConsistentHashRing` with 3 nodes and 10,000 keys, then add a 4th node and measure what % of keys moved.

---

## 15. Cheat Sheet
- **Replication** = HA + Read scaling.
- **Sharding** = Write + Storage scaling.
- **Consistent Hashing** = Ring + Virtual Nodes ($\approx 1/N$ keys move on resize).

---

## 16. References
- Martin Kleppmann, *Designing Data-Intensive Applications*, Ch. 5 & 6
- Karger et al., *Consistent Hashing and Random Trees*
