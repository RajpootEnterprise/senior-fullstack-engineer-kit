# CDN and API Gateway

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
A **CDN (Content Delivery Network)** brings static and edge-cacheable content physically closer to users worldwide, cutting latency from `200 ms` to `< 20 ms`. An **API Gateway** acts as the single, unified entry point for all backend APIs—handling authentication, rate limiting, routing, and protocol translation.

---

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01. Load Balancers, Reverse Proxy & DNS](./01-load-balancers-reverse-proxy-dns.md).
- **Next:** [03. Caching Strategies & Redis Internals](./03-caching-strategies-and-redis-internals.md).

---

## 3. Core Concepts Explained from Zero
- **CDN (Edge POPs):** Globally distributed Points of Presence (POPs) that cache images, JS/CSS bundles, videos, and even public API responses.
  - **Push CDN:** You upload assets to the CDN proactively (good for static sites/rarely changing files).
  - **Pull CDN:** The CDN fetches from your origin on the first cache miss and caches it according to `Cache-Control` headers (most common: Cloudflare, CloudFront, Fastly).
- **API Gateway:** Sits between clients and microservices (e.g., Kong, AWS API Gateway, Spring Cloud Gateway). Handles cross-cutting concerns so individual microservices don't have to duplicate auth, rate limiting, or CORS.

---

## 4. Deep Dive: Internals & Under the Hood

### 4.1 Cache-Control Headers
- `Cache-Control: public, max-age=31536000, immutable` $\rightarrow$ Cache for 1 year (use with hashed filenames like `app.8f3a2.js`).
- `Cache-Control: private, no-store` $\rightarrow$ Never cache in shared CDNs (banking, user profiles).
- `ETag` / `If-None-Match` $\rightarrow$ Conditional requests returning `304 Not Modified` to save bandwidth.

### 4.2 API Gateway Responsibilities
1. **Routing & Aggregation:** `/v1/orders` $\rightarrow$ `order-service:8081`.
2. **AuthN / AuthZ:** Validate JWTs at the edge before traffic reaches internal services.
3. **Rate Limiting & Throttling:** Protect backends from abuse.
4. **Observability:** Inject `X-Request-Id` / OpenTelemetry trace headers.

---

## 5. Code Examples

### 5.1 Spring Cloud Gateway Route & Rate Limit Config (YAML)
```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: order-service
          uri: lb://ORDER-SERVICE
          predicates:
            - Path=/api/v1/orders/**
          filters:
            - StripPrefix=2
            - AddRequestHeader=X-Gateway, true
```

---

## 6. Architecture & Flow Diagrams

```mermaid
flowchart LR
    U[User] --> CDN[CDN Edge POP]
    CDN -->|Static Hit| U
    CDN -->|API / Cache Miss| GW[API Gateway - Auth + Rate Limit]
    GW --> S1[Order Service]
    GW --> S2[User Service]
```

---

## 7. Real-World Usage
- **Netflix:** Uses **Open Connect** (its own global CDN) to place video servers directly inside ISP networks.
- **Stripe / Shopify:** Use API Gateways + Cloudflare at the edge for TLS, WAF, and per-merchant rate limiting.

---

## 8. Market Standard & Best Practices
1. Always use **content-hashed filenames** (`main.a1b2c3.js`) for static assets so you can set `max-age=31536000, immutable`.
2. Keep the API Gateway **thin**—avoid putting complex business logic inside gateway plugins.

---

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Caching Authenticated Responses on a Shared CDN:** Leaks one user's data to another! Always set `Cache-Control: private, no-store` for user-specific endpoints.
- **Gateway as a Monolith:** Putting database queries or orchestration logic in the API Gateway creates a bottleneck.

---

## 10. Performance, Security, and Scalability Considerations
- **WAF (Web Application Firewall)** at the CDN/Gateway blocks SQLi, XSS, and bot traffic before it ever hits your compute.

---

## 11. Comparison with Alternatives

| Component | Primary Job | Where it Sits |
| :--- | :--- | :--- |
| **CDN** | Cache static/edge content globally | Edge POPs (closest to user) |
| **Load Balancer** | Distribute traffic across healthy nodes | Datacenter / VPC edge |
| **API Gateway** | Auth, rate limit, API routing | In front of microservices |

---

## 12. What's New & Upcoming
- **Edge Compute (Cloudflare Workers, Lambda@Edge):** Running lightweight auth, A/B testing, and personalization directly on CDN edge nodes.

---

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is the difference between a Push CDN and a Pull CDN?*
   - **Answer:** Push CDN requires you to upload files; Pull CDN automatically fetches from your origin on a cache miss.
2. **Intermediate:** *How do you invalidate a cached JS file on a CDN immediately after a deploy?*
   - **Answer:** Use content-hashed filenames (`app.<hash>.js`) so `index.html` (with short/no cache) points to the new URL—no manual purge needed.
3. **Advanced:** *What are the risks of an API Gateway in microservices?*
   - **Answer:** Single point of failure if not HA, added latency hop, and risk of becoming a coupling bottleneck if business logic leaks into it.

---

## 14. Hands-On Exercises & Mini Projects
1. Configure `Cache-Control` headers on an Nginx or Spring Boot static endpoint and verify `HIT` / `MISS` headers.

---

## 15. Cheat Sheet
- **CDN** = Edge caching (Push vs. Pull).
- **API Gateway** = Auth, rate limiting, routing, tracing.
- **Golden Rule:** Hash static assets + `no-store` on private data.

---

## 16. References
- MDN Web Docs — *HTTP Caching*
- Kong / Spring Cloud Gateway Documentation
