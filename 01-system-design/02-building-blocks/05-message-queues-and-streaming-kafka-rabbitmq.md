# Message Queues and Event Streaming (Kafka, RabbitMQ, SQS)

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
**Message Queues** (RabbitMQ, AWS SQS) and **Distributed Event Logs** (Apache Kafka) decouple producers from consumers, absorb traffic spikes (load leveling), and enable asynchronous, event-driven architectures.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [04. Databases, Sharding, Replication & Consistent Hashing](./04-databases-sharding-replication-consistent-hashing.md).
- **Next:** [06. Blob Storage & Search (Elasticsearch)](./06-blob-storage-and-search-elasticsearch.md).

---

## 3. Core Concepts Explained from Zero
- **Point-to-Point (Queue):** Each message is processed by **one** consumer (e.g., background email job).
- **Pub/Sub (Topic):** Each message is broadcast to **multiple** independent subscriber groups (e.g., `OrderCreated` $\rightarrow$ Inventory Service + Analytics Service + Email Service).
- **Dead Letter Queue (DLQ):** A separate queue where messages are moved after $N$ failed processing attempts, preventing poison pills from blocking the main queue.

---

## 4. Deep Dive: Internals & Under the Hood

### 4.1 Kafka Internals
- **Append-Only Partitioned Log:** Topics are split into **Partitions**; messages within a partition have a strict **offset** order.
- **Consumer Groups:** Each partition is consumed by at most **one** consumer in a group. Max parallelism = number of partitions.
- **Zero-Copy (`sendfile`):** Kafka transfers bytes from disk page cache directly to the network socket without copying into user-space memory.

### 4.2 RabbitMQ / SQS
- **Smart Broker, Dumb Consumer:** RabbitMQ routes via Exchanges (Direct, Topic, Fanout) and deletes messages once `ACK`ed.

---

## 5. Code Examples

### 5.1 Spring Kafka Producer & Consumer (Java 21)
```java
// Producer
@Service
public class OrderEventProducer {
    private final KafkaTemplate<String, String> kafka;
    public OrderEventProducer(KafkaTemplate<String, String> kafka) { this.kafka = kafka; }

    public void publish(String orderId, String payload) {
        // Key = orderId guarantees all events for the same order go to the same partition
        kafka.send("orders.events", orderId, payload);
    }
}

// Consumer
@Component
public class OrderEventConsumer {
    @KafkaListener(topics = "orders.events", groupId = "inventory-service")
    public void onMessage(String payload) {
        // Process idempotently!
    }
}
```

---

## 6. Architecture & Flow Diagrams

```mermaid
flowchart LR
    P[Producer] -->|Key: orderId| K[Kafka Topic: 3 Partitions]
    K -->|P0| C1[Consumer 1 - Group A]
    K -->|P1| C2[Consumer 2 - Group A]
    K -->|P2| C3[Consumer 3 - Group A]
    K -->|All Partitions| G2[Analytics - Group B]
```

---

## 7. Real-World Usage
- **LinkedIn:** Created Kafka to handle trillions of daily events for activity streams and metrics.
- **Uber:** Uses Kafka for real-time rider/driver location streams and surge pricing pipelines.

---

## 8. Market Standard & Best Practices
1. **Make consumers idempotent:** At-least-once delivery means duplicates *will* happen.
2. **Always configure a DLQ** with alerting so poison-pill messages don't loop forever.
3. **Use a meaningful partition key** (`orderId`, `userId`) when ordering matters.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Blocking the Consumer Thread with Slow HTTP Calls:** Causes consumer group rebalancing (`max.poll.interval.ms` exceeded). Offload or increase batching/timeouts.
- **Using Kafka as a Database:** Kafka is a log, not a queryable OLTP store.

---

## 10. Performance, Security, and Scalability Considerations
- **Batching & Compression (`lz4` / `zstd`):** Dramatically increases Kafka throughput and reduces network/disk usage.

---

## 11. Comparison with Alternatives

| Feature | Apache Kafka | RabbitMQ | AWS SQS |
| :--- | :--- | :--- | :--- |
| **Model** | Distributed commit log | Message broker (AMQP) | Managed queue |
| **Message Retention** | Days/Weeks (replayable) | Deleted on ACK | Up to 14 days |
| **Throughput** | Millions msg/sec | Tens of thousands msg/sec | Virtually unlimited (managed) |
| **Best For** | Event streaming, replay, CDC | Complex routing, task queues | Simple serverless/AWS queues |

---

## 12. What's New & Upcoming
- **Kafka KRaft Mode (No ZooKeeper):** ZooKeeper is removed in Kafka 4.0; metadata is managed natively via Raft consensus.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is a Dead Letter Queue (DLQ)?*
   - **Answer:** A queue for messages that repeatedly fail processing, isolating them so healthy messages aren't blocked.
2. **Intermediate:** *How do you scale Kafka consumers?*
   - **Answer:** Add more consumers to the same Consumer Group—up to the number of partitions in the topic.
3. **Advanced:** *How do you guarantee ordering in Kafka?*
   - **Answer:** Ordering is guaranteed *within a single partition*. Use a consistent partition key (e.g., `orderId`) so related events land on the same partition.

---

## 14. Hands-On Exercises & Mini Projects
1. Run Kafka (KRaft) in Docker Compose and build a producer/consumer with a DLQ.

---

## 15. Cheat Sheet
- **Kafka** = Partitioned log, replayable, high throughput.
- **RabbitMQ / SQS** = Task queues, delete on ACK.
- **Golden Rule:** Idempotent consumers + Partition key for order + DLQ.

---

## 16. References
- Apache Kafka Documentation (https://kafka.apache.org/documentation/)
- Martin Kleppmann, *Designing Data-Intensive Applications*, Ch. 11
