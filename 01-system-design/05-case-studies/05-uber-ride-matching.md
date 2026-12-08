# Case Study: Design Uber / Ride Matching System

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
Uber matches millions of moving drivers and riders in real time. The core challenges are **high-frequency geospatial writes** (driver GPS pings every 4 seconds), **fast nearby-driver radius queries**, and **atomic ride locking** so two riders don't book the same driver.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [04. YouTube / Netflix Video Streaming](./04-youtube-netflix-video-streaming.md).
- **Next:** [06. Dropbox Cloud Storage](./06-dropbox-cloud-storage.md).

## 3. Core Concepts Explained from Zero
- **Geospatial Indexing:**
  - **Geohash:** Encodes `(lat, lon)` into a string (`9q8yy`). Nearby points share a prefix.
  - **Google S2 / Uber H3:** Divides the Earth into hierarchical cells (squares in S2, **hexagons in H3**—hexagons have uniform distance to all 6 neighbors).
- **Redis GEO (`GEOADD`, `GEOSEARCH`):** Stores live driver coordinates in memory for sub-millisecond radius queries.

## 4. Deep Dive: Internals & Under the Hood
1. **Location Ingestion:** Active drivers send `(lat, lon)` every 4s $\rightarrow$ **Location Service** $\rightarrow$ updates **Redis GEO** (with 15s TTL) + streams to **Kafka** for ETA/ML.
2. **Ride Matching:** Rider requests ride $\rightarrow$ **Dispatch Service** queries Redis `GEOSEARCH` within 3 km $\rightarrow$ filters available drivers $\rightarrow$ acquires a **distributed lock** on the chosen driver $\rightarrow$ sends push offer.

## 5. Code Examples
```java
// Redis GEOADD & GEOSEARCH (Spring Data Redis)
public void updateDriverLocation(String driverId, double lon, double lat) {
    redis.opsForGeo().add("drivers:active", new Point(lon, lat), driverId);
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    D[Driver App - GPS 4s] --> LS[Location Service]
    LS --> R[(Redis GEO)]
    LS --> K[Kafka -> Analytics/ETA]
    Rider[Rider App] --> Disp[Dispatch Service]
    Disp -->|GEOSEARCH| R
    Disp -->|Lock & Offer| D
```

## 7. Real-World Usage
- **Uber:** Created **H3** hexagonal spatial index for surge pricing and dispatch matching.

## 8. Market Standard & Best Practices
1. Keep live driver locations in **in-memory** stores (Redis) with short TTLs, not in PostgreSQL.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Naive `SQRT((x2-x1)^2 + (y2-y1)^2)` SQL Scans:** Full table scan on millions of drivers. Always use spatial indexes (H3, S2, Geohash, PostGIS).

## 10. Performance, Security, and Scalability Considerations
- Partition dispatch by **city / region** so San Francisco traffic never affects Tokyo.

## 11. Comparison with Alternatives
| Spatial Index | Shape | Uniform Neighbor Distance? |
| :--- | :--- | :--- |
| **Geohash** | Rectangles | No |
| **Google S2** | Squares on sphere | No |
| **Uber H3** | Hexagons | **Yes** |

## 12. What's New & Upcoming
- **Uber H3** is now open-source and widely adopted for mobility, delivery, and telecom coverage maps.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Why not store live 4-second GPS pings in PostgreSQL?* — Write amplification and disk I/O; use Redis GEO in memory.
2. **Intermediate:** *Why does Uber prefer H3 hexagons over squares?* — Every neighbor is equidistant from the center, making radius/surge math cleaner.
3. **Advanced:** *How do you prevent two riders from being matched to the same driver?* — Acquire an atomic Redis lock (`SET driver:123 locked NX PX 10000`) during the offer window.

## 14. Hands-On Exercises & Mini Projects
1. Use Redis `GEOADD` and `GEOSEARCH` in Docker to find drivers within 5 km.

## 15. Cheat Sheet
- **Redis GEO / H3** + **4s GPS pings** + **Distributed Lock** for atomic matching.

## 16. References
- Uber Engineering — *H3: Uber's Hexagonal Hierarchical Spatial Index*
