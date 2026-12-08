# Load Balancers, Reverse Proxies, and DNS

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
**DNS**, **Reverse Proxies**, and **Load Balancers** form the traffic-routing front door of every scalable system. They translate human-readable domains into IP addresses, terminate TLS, hide internal topology, and distribute millions of requests across healthy backend servers.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01-fundamentals/01-scalability-availability-reliability.md](../01-fundamentals/01-scalability-availability-reliability.md).
- **Next:** [02. CDN and API Gateway](./02-cdn-and-api-gateway.md).

---

## 3. Core Concepts Explained from Zero
- **DNS (Domain Name System):** Translates `api.example.com` $\rightarrow$ `203.0.113.10`. Supports **Geo-routing**, **Weighted routing**, and **Failover** via TTL-cached records.
- **Reverse Proxy:** Sits in front of backend servers (e.g., Nginx, Envoy, Caddy). Clients only see the proxy's IP; the proxy handles TLS termination, compression, caching, and request routing.
- **Load Balancer (LB):** A specialized reverse proxy that distributes traffic across multiple backend instances and removes unhealthy ones via **health checks**.

---

## 4. Deep Dive: Internals & Under the Hood

### 4.1 L4 (Transport) vs. L7 (Application) Load Balancing
- **L4 Load Balancer (TCP/UDP):** Routes packets based on IP + Port without inspecting HTTP payloads. Extremely fast (millions of RPS, e.g., AWS NLB, Maglev).
- **L7 Load Balancer (HTTP/gRPC):** Inspects URLs, headers, cookies, and methods (e.g., `/api/orders` $\rightarrow$ Order Service, `/api/users` $\rightarrow$ User Service). Supports TLS termination, rate limiting, and retries (e.g., AWS ALB, Envoy, Nginx).

### 4.2 Load Balancing Algorithms
- **Round Robin / Weighted Round Robin:** Sequential distribution; weighted gives more traffic to larger instances.
- **Least Connections:** Sends new requests to the instance with the fewest active connections (ideal for varying request durations).
- **Consistent Hashing / IP Hash:** Maps a key (e.g., `user_id` or IP) to a specific backend—useful for sticky caches.
- **Power of Two Choices (P2C):** Picks 2 random backends and routes to the one with fewer active requests (used by Envoy/Linkerd to avoid thundering herds).

---

## 5. Code Examples

### 5.1 Production Nginx L7 Load Balancer Config
```nginx
upstream backend_api {
    least_conn;
    server 10.0.1.10:8080 max_fails=3 fail_timeout=15s;
    server 10.0.1.11:8080 max_fails=3 fail_timeout=15s;
    keepalive 64;
}

server {
    listen 443 ssl http2;
    server_name api.example.com;

    location / {
        proxy_pass http://backend_api;
        proxy_http_version 1.1;
        proxy_set_header Connection "";
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_connect_timeout 2s;
        proxy_read_timeout 10s;
    }
}
```

---

## 6. Architecture & Flow Diagrams

```mermaid
sequenceDiagram
    participant C as Client
    participant DNS as DNS (Route53)
    participant LB as L7 Load Balancer (ALB/Envoy)
    participant S1 as Backend 1
    participant S2 as Backend 2

    C->>DNS: Resolve api.example.com
    DNS-->>C: 203.0.113.10 (TTL 60s)
    C->>LB: HTTPS GET /orders
    LB->>S1: HTTP GET /orders (TLS terminated)
    S1-->>LB: 200 OK
    LB-->>C: 200 OK
```

---

## 7. Real-World Usage
- **Google (Maglev):** Custom L4 software load balancer handling tens of millions of packets per second using consistent hashing.
- **Lyft / Envoy:** Open-sourced Envoy as an L7 proxy for microservices, powering modern service meshes (Istio).

---

## 8. Market Standard & Best Practices
1. Run **at least 2 load balancers** (active-active or managed cloud LB) so the LB itself isn't a SPOF.
2. Enable **HTTP keep-alive** between LB and backends to avoid TCP/TLS handshake overhead.
3. Use **short DNS TTLs (30s–60s)** for fast failover, but not `0s` (which overwhelms DNS resolvers).

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **DNS-only Load Balancing:** Clients and ISPs cache DNS aggressively; if an IP dies, many users still hit the dead IP until TTL expires. Always put a real LB behind DNS.
- **No `X-Forwarded-For`:** Backends see the LB's IP instead of the real client IP, breaking rate limiting and audit logs.

---

## 10. Performance, Security, and Scalability Considerations
- **TLS Termination at LB:** Offloads CPU-heavy crypto from app servers and centralizes certificate management.
- **DDoS Protection:** Combine Anycast DNS + L4/L7 scrubbing (Cloudflare, AWS Shield).

---

## 11. Comparison with Alternatives

| Feature | L4 Load Balancer | L7 Load Balancer |
| :--- | :--- | :--- |
| **OSI Layer** | Transport (TCP/UDP) | Application (HTTP/gRPC) |
| **Throughput** | Ultra-high | High |
| **Routing** | IP + Port only | Path, Headers, Cookies |
| **TLS Termination** | Pass-through | Yes |

---

## 12. What's New & Upcoming
- **HTTP/3 (QUIC) at the Edge:** Modern L7 proxies (Cloudflare, Envoy, Nginx) terminate QUIC/UDP for faster mobile connections and zero-RTT handshakes.
- **eBPF-based L4 Load Balancing (Cilium):** Bypasses traditional Linux `iptables`/`conntrack` for massive throughput in Kubernetes.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is the difference between a forward proxy and a reverse proxy?*
   - **Answer:** A forward proxy sits in front of *clients* (hiding clients from servers); a reverse proxy sits in front of *servers* (hiding servers from clients).
2. **Intermediate:** *When would you choose L4 over L7 load balancing?*
   - **Answer:** When you need ultra-low latency, non-HTTP TCP/UDP traffic, or end-to-end TLS pass-through.
3. **Advanced:** *Why is DNS alone not enough for high availability?*
   - **Answer:** DNS lacks instant health-check eviction because clients/resolvers cache records for the TTL duration.

---

## 14. Hands-On Exercises & Mini Projects
1. Spin up 2 Python/Java HTTP servers and put Nginx in front of them with `least_conn` and `max_fails=2`.

---

## 15. Cheat Sheet
- **DNS** $\rightarrow$ Domain to IP (cached by TTL).
- **L4 LB** $\rightarrow$ Fast TCP/UDP routing.
- **L7 LB** $\rightarrow$ Smart HTTP/gRPC routing + TLS termination.
- **Algorithms:** Round Robin, Least Connections, Consistent Hash, P2C.

---

## 16. References
- Envoy Proxy Documentation (https://www.envoyproxy.io/docs)
- Google Maglev Paper (NSDI '16)
