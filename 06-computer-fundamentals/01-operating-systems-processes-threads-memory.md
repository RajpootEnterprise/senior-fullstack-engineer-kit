# Operating Systems: Processes, Threads, Memory, and I/O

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
Every backend runs on an OS kernel. Understanding **Processes vs. Threads**, **Virtual Memory**, **Context Switching**, and **Linux `epoll`** explains *why* databases, Kafka, and Netty are designed the way they are.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [05-data-structures-and-algorithms/03-heaps-tries-dp-greedy-backtracking.md](../05-data-structures-and-algorithms/03-heaps-tries-dp-greedy-backtracking.md).
- **Next:** [02. Networking: TCP/IP, HTTP/1.1/2/3, TLS, DNS, WebSockets & gRPC](./02-networking-tcp-http-tls-dns-websockets-grpc.md).

## 3. Core Concepts Explained from Zero
- **Process:** Isolated memory space (Virtual Memory), file descriptors, and at least one thread.
- **Thread:** Shares the process's heap/memory, has its own stack and registers.
- **Virtual Memory & Page Cache:** OS maps virtual addresses to physical RAM pages; **OS Page Cache** caches disk files in free RAM (used heavily by Kafka and PostgreSQL).

## 4. Deep Dive: Internals & Under the Hood
- **Context Switching:** Saving/restoring CPU registers and flushing TLB/caches when switching threads—expensive at high thread counts.
- **Zero-Copy (`sendfile`):** Transfers file bytes from Page Cache directly to NIC buffer without copying into user space.

## 5. Code Examples
```bash
# Inspect open file descriptors and memory on Linux
ulimit -n          # Max open files (sockets)
free -h            # RAM + Page Cache (buff/cache)
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Disk -->|DMA| PageCache[OS Page Cache]
    PageCache -->|sendfile Zero-Copy| NIC[Network Card]
```

## 7. Real-World Usage
- Increasing `ulimit -n` (file descriptors) is mandatory on Linux servers handling > 1,024 concurrent sockets.

## 8. Market Standard & Best Practices
1. Leave 25–50% of server RAM free for the **OS Page Cache** on database/Kafka nodes.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **OOM Killer:** Linux kills the process using the most memory (often your JVM or Postgres) when container memory limits are exceeded.

## 10. Performance, Security, and Scalability Considerations
- Containers use Linux **cgroups** (CPU/memory limits) and **namespaces** (PID/network isolation).

## 11. Comparison with Alternatives
| Unit | Memory | Isolation |
| :--- | :--- | :--- |
| **Process** | Separate virtual memory | High |
| **OS Thread** | Shared heap, ~1 MB stack | Low |
| **Virtual Thread** | JVM-managed continuation | Low |

## 12. What's New & Upcoming
- **`io_uring` (Linux 5.1+):** Asynchronous syscall ring buffers for ultra-fast disk and network I/O.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Process vs Thread?* — Processes have isolated memory; threads share process memory.
2. **Intermediate:** *What is the OS Page Cache?* — Unused RAM used by the kernel to cache disk reads/writes.
3. **Advanced:** *How does `epoll` solve the C10K problem?* — $O(1)$ event notification for ready sockets instead of $O(N)$ `select`/`poll` scanning.

## 14. Hands-On Exercises & Mini Projects
1. Use `htop` / `vmstat` / `iostat` in Linux to observe CPU, context switches, and page cache.

## 15. Cheat Sheet
- **Process** (isolated) vs **Thread** (shared heap) | **Page Cache** | **`epoll`** | **`sendfile`**.

## 16. References
- Remzi Arpaci-Dusseau, *Operating Systems: Three Easy Pieces (OSTEP)*
