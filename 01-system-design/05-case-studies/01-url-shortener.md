# Case Study: Design a URL Shortener (TinyURL / bit.ly)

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
A URL shortener maps a long URL (`https://example.com/very/long/path?query=1`) to a short 7-character alias (`https://sho.rt/aB3xY9z`) and redirects users with minimal latency.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02-building-blocks/03-caching-strategies-and-redis-internals.md](../02-building-blocks/03-caching-strategies-and-redis-internals.md), [07-rate-limiting-distributed-locks-id-generation.md](../02-building-blocks/07-rate-limiting-distributed-locks-id-generation.md).
- **Next:** [02. Design Twitter / News Feed](./02-twitter-news-feed.md).

## 3. Core Concepts Explained from Zero
- **Capacity Estimation:** 100M new URLs/month $\approx 40$ writes/sec. 100:1 read/write ratio $\rightarrow 4,000$ reads/sec (Peak ~12k).
- **Short Code Length:** Base62 (`a-z`, `A-Z`, `0-9`) with 7 characters = $62^7 \approx 3.5 \text{ trillion}$ unique URLs.

## 4. Deep Dive: Internals & Under the Hood
- **301 vs. 302 Redirect:**
  - `301 Moved Permanently`: Browser caches the redirect; reduces server load, but **breaks click analytics**.
  - `302 Found`: Browser hits your server every time; enables **accurate click analytics**.
- **ID Generation:** Use a **Snowflake / Distributed Counter + Base62 encoding** (zero collisions) rather than random MD5 truncation.

## 5. Code Examples
```java
// Java 21: Base62 Encoder for Distributed IDs
public class Base62 {
    private static final String ALPHABET = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";

    public static String encode(long id) {
        StringBuilder sb = new StringBuilder();
        while (id > 0) {
            sb.append(ALPHABET.charAt((int) (id % 62)));
            id /= 62;
        }
        return sb.reverse().toString();
    }
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    C[Client] -->|GET /aB3xY9z| LB[Load Balancer]
    LB --> App[Redirect Service]
    App -->|1. Check| Redis[(Redis Cache)]
    Redis -->|Miss| DB[(Sharded SQL / DynamoDB)]
    App -->|Async Click Event| Kafka[Kafka -> Analytics]
```

## 7. Real-World Usage
- **bit.ly / TinyURL:** Cache hot links in Redis/CDN; log clicks asynchronously via Kafka.

## 8. Market Standard & Best Practices
1. Validate URLs against phishing/malware blocklists.
2. Rate-limit `POST /shorten` per IP/API key.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Using `301` when you need click tracking.

## 10. Performance, Security, and Scalability Considerations
- 80/20 rule: 20% of URLs generate 80% of traffic—cache them in Redis with LRU eviction.

## 11. Comparison with Alternatives
| Approach | Collision Risk | Predictable? |
| :--- | :--- | :--- |
| **Hash + Truncate** | Yes (needs DB check) | No |
| **Counter + Base62** | None | Yes (unless scrambled) |

## 12. What's New & Upcoming
- Edge redirects via Cloudflare Workers / KV for `< 10 ms` global redirects.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *301 vs 302?* — 301 is cached by browser (faster, no analytics); 302 hits server (analytics).
2. **Intermediate:** *Why Base62?* — URL-safe (`a-zA-Z0-9`), $62^7 \approx 3.5\text{T}$ combinations.
3. **Advanced:** *How do you handle custom aliases?* — Store in the same table with a `UNIQUE` index on `short_code`.

## 14. Hands-On Exercises & Mini Projects
1. Build `POST /shorten` and `GET /{code}` in Spring Boot + Redis.

## 15. Cheat Sheet
- Base62 (7 chars = 3.5T) + Redis Cache-Aside + `302` for analytics + Kafka for click logs.

## 16. References
- Alex Xu, *System Design Interview*, Ch. 8
