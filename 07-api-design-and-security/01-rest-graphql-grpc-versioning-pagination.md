# API Design: REST, GraphQL, gRPC, Versioning, and Pagination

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
Great APIs are **predictable, backward-compatible, paginated, and well-typed**. Choosing between **REST**, **GraphQL**, and **gRPC** depends on your clients and latency requirements.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [06-computer-fundamentals/02-networking-tcp-http-tls-dns-websockets-grpc.md](../06-computer-fundamentals/02-networking-tcp-http-tls-dns-websockets-grpc.md).
- **Next:** [02. OWASP Top 10, Auth Patterns, Secrets & Zero Trust](./02-owasp-top10-auth-secrets-zero-trust.md).

## 3. Core Concepts Explained from Zero
- **REST:** Resource-oriented (`/v1/orders/{id}`), standard HTTP verbs (`GET`, `POST`, `PUT`, `PATCH`, `DELETE`), JSON, easy CDN caching.
- **GraphQL:** Single endpoint (`/graphql`), client specifies exact fields needed (avoids over-fetching/under-fetching).
- **gRPC:** Contract-first (`.proto`), binary Protobuf over HTTP/2, ultra-fast for internal microservices.
- **Pagination:** Prefer **Cursor/Keyset pagination** (`?cursor=xyz&limit=20`) over `OFFSET` for large datasets.

## 4. Deep Dive: Internals & Under the Hood
- **API Versioning:** URI versioning (`/v1/orders`) is the most practical and cache-friendly; additive changes (new optional JSON fields) are backward-compatible and don't need a new version.

## 5. Code Examples
```protobuf
// gRPC Service Contract (order.proto)
syntax = "proto3";
service OrderService {
  rpc GetOrder (GetOrderRequest) returns (OrderResponse);
}
message GetOrderRequest { string order_id = 1; }
message OrderResponse { string order_id = 1; int64 total_cents = 2; }
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Mobile[Mobile/Web] -->|REST / GraphQL| GW[API Gateway]
    GW -->|gRPC| S1[Order Service]
    S1 -->|gRPC| S2[Inventory Service]
```

## 7. Real-World Usage
- **Stripe / GitHub:** REST (with OpenAPI) for public APIs; GitHub also offers GraphQL; internal services use gRPC.

## 8. Market Standard & Best Practices
1. Document REST APIs with **OpenAPI 3.1 (Swagger)**.
2. Use **Cursor pagination** for feeds/large tables.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- GraphQL N+1 queries—always use **DataLoader** to batch DB lookups.

## 10. Performance, Security, and Scalability Considerations
- Enforce GraphQL **query depth & complexity limits** to prevent DoS.

## 11. Comparison with Alternatives
| Style | Best For | Caching |
| :--- | :--- | :--- |
| **REST** | Public APIs, CRUD | Easy (HTTP/CDN) |
| **GraphQL** | Complex UIs, mobile BFF | Harder (POST) |
| **gRPC** | Internal microservices | N/A |

## 12. What's New & Upcoming
- **ConnectRPC / gRPC-Web:** Bridges gRPC directly to browser clients cleanly.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *`PUT` vs `PATCH`?* — `PUT` replaces the entire resource; `PATCH` applies a partial update.
2. **Intermediate:** *Why cursor pagination over offset?* — `OFFSET` degrades linearly ($O(N)$) and skips/duplicates rows when new items are inserted.
3. **Advanced:** *How do you solve GraphQL N+1?* — Batching and per-request caching via **DataLoader**.

## 14. Hands-On Exercises & Mini Projects
1. Write an OpenAPI 3.1 spec for `GET /v1/orders` with cursor pagination.

## 15. Cheat Sheet
- **REST** (public) | **gRPC** (internal) | **GraphQL** (flexible UI) | **Cursor Pagination**.

## 16. References
- OpenAPI Specification | gRPC Official Docs
