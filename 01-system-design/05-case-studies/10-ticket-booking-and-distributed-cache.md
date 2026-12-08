# Case Study: Design a Ticket Booking System & Distributed Cache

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
- **Ticket Booking (Ticketmaster / BookMyShow):** Handles massive flash-sale spikes where 100,000 users try to book the same 500 seats simultaneously—requiring **virtual waiting rooms**, **temporary seat holds (TTL)**, and **strict concurrency control** (no double-booking).
- **Distributed Cache:** Shards hot key-value data across nodes using **Consistent Hashing** and **LRU eviction**.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [09. Web Crawler & Typeahead](./09-web-crawler-and-typeahead.md).
- **Next:** LLD & Cross-Cutting — [01. SOLID, Design Patterns, UML & Machine Coding](../06-lld-and-cross-cutting/01-solid-design-patterns-uml-machine-coding.md).

## 3. Core Concepts Explained from Zero
- **Seat Hold (10-Minute Lock):** When a user selects Seat `A1`, mark it `HELD` in Redis/DB with a 10-minute TTL while they pay. If they abandon checkout, the seat automatically becomes `AVAILABLE` again.
- **Pessimistic vs. Optimistic Locking:**
  - `SELECT ... FOR UPDATE` (Pessimistic): Locks the row during checkout.
  - `UPDATE seats SET status='BOOKED', version=version+1 WHERE id=? AND status='AVAILABLE' AND version=?` (Optimistic).

## 4. Deep Dive: Internals & Under the Hood
- **Virtual Waiting Room:** During a Taylor Swift concert drop, put users in a FIFO queue (Redis/Cloudflare Waiting Room) and admit $N$ users/sec so the booking DB isn't crushed.

## 5. Code Examples
```sql
-- Optimistic Seat Reservation (PostgreSQL)
UPDATE seats
SET status = 'HELD', held_by = :userId, held_until = NOW() + INTERVAL '10 minutes', version = version + 1
WHERE id = :seatId AND status = 'AVAILABLE' AND version = :expectedVersion;
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    U[100k Users] --> WR[Virtual Waiting Room]
    WR -->|Admitted| API[Booking Service]
    API -->|Hold Seat 10m| DB[(PostgreSQL - Optimistic Lock)]
    API --> Pay[Payment Service]
```

## 7. Real-World Usage
- **Ticketmaster / BookMyShow:** Combine CDN-cached seat maps, virtual waiting rooms, and short-lived seat holds.

## 8. Market Standard & Best Practices
1. Always enforce seat uniqueness at the **database level** (`UNIQUE` / `WHERE status = 'AVAILABLE'`).

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Checking `if (seat.isAvailable())` in Java and then updating without a `WHERE status = 'AVAILABLE'` guard—causes double bookings!

## 10. Performance, Security, and Scalability Considerations
- Cache read-only event metadata on CDN; only hit the primary DB for seat state changes.

## 11. Comparison with Alternatives
| Locking | Contention | Best For |
| :--- | :--- | :--- |
| **Optimistic (`version`)** | Low–Medium | Standard seat selection |
| **Pessimistic (`FOR UPDATE`)** | High | Guaranteed single-winner |

## 12. What's New & Upcoming
- Edge-based waiting rooms (Cloudflare Waiting Room) absorbing flash-sale traffic before it reaches origin servers.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *How do you release abandoned seats?* — Store `held_until` timestamp (or Redis TTL) and release expired holds.
2. **Intermediate:** *How do you prevent double-booking?* — Atomic `UPDATE ... WHERE status = 'AVAILABLE'` or `SELECT ... FOR UPDATE`.
3. **Advanced:** *How do you survive a 100x flash-sale spike?* — Virtual waiting room + CDN-cached static pages + rate limiting.

## 14. Hands-On Exercises & Mini Projects
1. Simulate 50 concurrent threads trying to book 10 seats in PostgreSQL and verify 0 double-bookings.

## 15. Cheat Sheet
- **Waiting Room** + **10-min Seat Hold** + **Atomic DB `UPDATE`** = Zero double-bookings.

## 16. References
- Alex Xu, *System Design Interview* (Distributed Cache & Ticket Booking)
