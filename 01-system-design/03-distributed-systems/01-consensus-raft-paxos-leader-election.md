# Consensus, Raft, Paxos, and Leader Election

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
How do 5 servers agree on **who is the leader** or **what order transactions happened in** when any server can crash or lose network packets at any moment? That is the **Distributed Consensus** problem—solved by **Raft**, **Paxos**, and **ZAB**.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01-fundamentals/03-cap-pacelc-consistency-models.md](../01-fundamentals/03-cap-pacelc-consistency-models.md).
- **Next:** [02. Gossip, Vector Clocks & CRDTs](./02-gossip-vector-clocks-crdts.md).

---

## 3. Core Concepts Explained from Zero
- **Consensus:** Getting a cluster of nodes to agree on a single value (or sequence of log entries) as long as a **majority (quorum: $\lfloor N/2 \rfloor + 1$)** of nodes are alive.
- **Why Odd Cluster Sizes (3, 5, 7)?**
  - 3 nodes tolerate **1** failure (quorum = 2).
  - 5 nodes tolerate **2** failures (quorum = 3).
  - 4 nodes also only tolerate **1** failure (quorum = 3), so 4 costs more than 3 for the same fault tolerance!
- **Split-Brain:** When a network partition splits a cluster into two halves and *both* think they are the leader. Quorum prevents this because at most one side can have a majority.

---

## 4. Deep Dive: Internals & Under the Hood

### 4.1 Raft Consensus
Raft breaks consensus into three understandable parts:
1. **Leader Election:** Nodes start as **Followers**. If a Follower doesn't hear a heartbeat within a randomized **election timeout** (e.g., `150–300 ms`), it becomes a **Candidate**, increments its **Term**, votes for itself, and requests votes. A majority wins.
2. **Log Replication:** Clients send writes to the **Leader**. The Leader appends to its log, sends `AppendEntries` to Followers, and once a majority acknowledges, the entry is **committed** and applied to the state machine.
3. **Safety:** A Candidate can only win if its log is at least as up-to-date as a majority of nodes.

### 4.2 Paxos (Brief)
- **Single-Decree Paxos:** Two phases (`Prepare/Promise`, `Accept/Accepted`) to agree on one value.
- **Multi-Paxos:** Elects a stable leader to skip Phase 1 for subsequent log entries (used in Chubby, Spanner).

---

## 5. Code Examples

### 5.1 Leader Election with `etcd` Lease (Conceptual / Go-style or Java `jetcd`)
```java
// Java 21 + jetcd: Distributed Leader Election
import io.etcd.jetcd.ByteSequence;
import io.etcd.jetcd.Client;
import io.etcd.jetcd.Election;

public class LeaderElector {
    public static void main(String[] args) throws Exception {
        try (Client client = Client.builder().endpoints("http://localhost:2379").build()) {
            long leaseId = client.getLeaseClient().grant(10).get().getID();
            Election election = client.getElectionClient();
            // Blocks until this node becomes the leader
            election.campaign(ByteSequence.from("/leaders/cron-job".getBytes()), leaseId,
                    ByteSequence.from("node-1".getBytes())).get();
            System.out.println("I am the leader!");
        }
    }
}
```

---

## 6. Architecture & Flow Diagrams

```mermaid
stateDiagram-v2
    [*] --> Follower
    Follower --> Candidate: Election timeout (no heartbeat)
    Candidate --> Leader: Receives majority votes
    Candidate --> Follower: Discovers higher term / new leader
    Leader --> Follower: Discovers higher term
```

---

## 7. Real-World Usage
- **Kubernetes (`etcd`):** Uses Raft to store all cluster state (Pods, Services, Secrets).
- **Apache Kafka (KRaft):** Replaced ZooKeeper with an internal Raft-based metadata quorum.
- **CockroachDB / TiKV:** Use Multi-Raft (one Raft group per data range/shard).

---

## 8. Market Standard & Best Practices
1. Always deploy **3 or 5** consensus nodes across **different Availability Zones** (never 2 nodes!).
2. Keep `etcd`/ZooKeeper on **fast SSDs**; slow disk `fsync` causes false leader elections.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **2-Node Consensus Cluster:** If 1 node dies, quorum is 2, so the cluster **stops working**—worse availability than 1 node!
- **Rolling Your Own Raft/Paxos:** Use battle-tested systems (`etcd`, `Consul`, `ZooKeeper`).

---

## 10. Performance, Security, and Scalability Considerations
- Consensus is **write-bound by quorum RTT + disk `fsync`**. Don't put high-volume application data in `etcd`; use it only for metadata, locks, and config.

---

## 11. Comparison with Alternatives

| Algorithm | Understandability | Used By |
| :--- | :--- | :--- |
| **Raft** | High (designed for clarity) | etcd, Consul, CockroachDB, Kafka KRaft |
| **Multi-Paxos** | Low (harder to implement) | Google Chubby, Spanner |
| **ZAB** | Medium | Apache ZooKeeper |

---

## 12. What's New & Upcoming
- **Kafka 4.0 (KRaft-only):** Completely removes ZooKeeper dependency in favor of built-in Raft.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Why should a Raft/etcd cluster have 3 or 5 nodes instead of 2 or 4?*
   - **Answer:** A 2-node cluster cannot tolerate any failure (quorum = 2). A 4-node cluster tolerates only 1 failure (same as 3) but has higher replication overhead.
2. **Intermediate:** *How does Raft prevent split-brain?*
   - **Answer:** Only a node that receives a strict majority ($\lfloor N/2 \rfloor + 1$) of votes in a term can become leader; two partitions cannot both have a majority.
3. **Advanced:** *What happens if a Leader is partitioned from the cluster but still thinks it's the Leader?*
   - **Answer:** It cannot commit new writes because it can't reach a majority; for reads, it must either use **ReadIndex / Lease Reads** or risk serving stale data.

---

## 14. Hands-On Exercises & Mini Projects
1. Run a 3-node `etcd` cluster in Docker Compose, kill the leader, and time how fast a new leader is elected.

---

## 15. Cheat Sheet
- **Quorum:** $\lfloor N/2 \rfloor + 1$.
- **Cluster sizes:** 3 (tolerate 1), 5 (tolerate 2).
- **Raft:** Leader Election + Log Replication + Safety.

---

## 16. References
- Diego Ongaro & John Ousterhout, *In Search of an Understandable Consensus Algorithm (Raft)*
- etcd Documentation (https://etcd.io/docs/)
