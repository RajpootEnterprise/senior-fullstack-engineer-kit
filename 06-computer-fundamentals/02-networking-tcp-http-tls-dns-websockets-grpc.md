# Networking: TCP/IP, HTTP/1.1/2/3, TLS, DNS, WebSockets, and gRPC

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
Every API call traverses **DNS $\rightarrow$ TCP (or QUIC) $\rightarrow$ TLS $\rightarrow$ HTTP/gRPC/WebSockets**. Knowing what happens on the wire lets you debug latency spikes, connection resets, and TLS failures.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01. Operating Systems](./01-operating-systems-processes-threads-memory.md).
- **Next:** [03. Concurrency Theory & Compilers Basics](./03-concurrency-theory-and-compilers-basics.md).

## 3. Core Concepts Explained from Zero
- **TCP 3-Way Handshake:** `SYN` $\rightarrow$ `SYN-ACK` $\rightarrow$ `ACK` (1 RTT).
- **TLS 1.3:** Encrypts traffic in **1 RTT** (down from 2 RTT in TLS 1.2).
- **HTTP/1.1 vs. HTTP/2 vs. HTTP/3:**
  - **HTTP/1.1:** Text-based, 1 request per TCP connection at a time (head-of-line blocking).
  - **HTTP/2:** Binary framing, **multiplexing** many streams over 1 TCP connection.
  - **HTTP/3 (QUIC):** Runs over **UDP**, eliminating TCP head-of-line blocking.

## 4. Deep Dive: Internals & Under the Hood
- **gRPC:** Built on **HTTP/2** + **Protocol Buffers** (compact binary serialization, strongly typed `.proto` contracts, bidirectional streaming).

## 5. Code Examples
```bash
# Inspect DNS, TCP, TLS, and HTTP timings with curl
curl -w "DNS:%{time_namelookup} TCP:%{time_connect} TLS:%{time_appconnect} Total:%{time_total}\n" -o /dev/null -s https://api.github.com
```

## 6. Architecture & Flow Diagrams
```mermaid
sequenceDiagram
    participant C as Client
    participant S as Server
    C->>S: TCP SYN
    S-->>C: TCP SYN-ACK
    C->>S: TCP ACK + TLS 1.3 ClientHello
    S-->>C: TLS ServerHello + Cert + Finished
    C->>S: Encrypted HTTP/2 Request
```

## 7. Real-World Usage
- **gRPC** for internal microservice-to-microservice calls; **REST/JSON** or **GraphQL** for public/browser APIs.

## 8. Market Standard & Best Practices
1. Always use **TLS 1.3** and **HTTP/2+** in production.
2. Reuse HTTP connections via **connection pooling / keep-alive**.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Opening a new TCP+TLS connection for every outgoing HTTP request (adds `50–150 ms` per call!).

## 10. Performance, Security, and Scalability Considerations
- Enable **mTLS (Mutual TLS)** between internal microservices in zero-trust environments.

## 11. Comparison with Alternatives
| Protocol | Transport | Multiplexing |
| :--- | :--- | :--- |
| **HTTP/1.1** | TCP | No |
| **HTTP/2** | TCP | Yes (TCP HoL blocking) |
| **HTTP/3** | UDP (QUIC) | **Yes (No HoL blocking)** |

## 12. What's New & Upcoming
- **HTTP/3 (QUIC)** is now supported by all major browsers, Cloudflare, AWS CloudFront, and Nginx.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *TCP vs UDP?* — TCP is reliable/ordered/connection-oriented; UDP is connectionless/fast (used by video, gaming, QUIC).
2. **Intermediate:** *How does HTTP/2 improve on HTTP/1.1?* — Binary framing, header compression (HPACK), and multiplexing over a single TCP connection.
3. **Advanced:** *Why did HTTP/3 switch from TCP to UDP (QUIC)?* — To eliminate TCP head-of-line blocking when a single packet is lost.

## 14. Hands-On Exercises & Mini Projects
1. Run the `curl -w` timing command above against 3 websites and compare TLS/TCP times.

## 15. Cheat Sheet
- **TCP** (SYN/SYN-ACK/ACK) + **TLS 1.3** (1 RTT) + **HTTP/2** (multiplexed) + **HTTP/3** (QUIC/UDP).

## 16. References
- Ilya Grigorik, *High Performance Browser Networking*
