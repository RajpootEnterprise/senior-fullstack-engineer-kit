# Case Study: Design Twitter / News Feed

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
Designing a social **News Feed** (Twitter/X, Instagram) is the classic **fan-out** problem: when a user posts, how do we deliver it to followers' timelines in `< 200 ms`—especially when a celebrity has 50 million followers?

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01. URL Shortener](./01-url-shortener.md).
- **Next:** [03. WhatsApp Chat System](./03-whatsapp-chat-system.md).

## 3. Core Concepts Explained from Zero
- **Fan-out on Write (Push):** When Alice tweets, push `tweet_id` into every follower's Redis timeline list immediately. Fast reads ($O(1)$), slow writes for celebrities.
- **Fan-out on Read (Pull):** When Bob opens his feed, query tweets from everyone he follows and merge-sort. Fast writes, slow reads.
- **Hybrid Approach (Industry Standard):** Push for normal users (`< 10k` followers); Pull for celebrities (`>= 10k` followers) and merge at read time.

## 4. Deep Dive: Internals & Under the Hood
- Store only `(tweet_id, author_id, timestamp)` in Redis `ZSET` (`timeline:<user_id>`), capped at 500–800 items, and hydrate full tweet objects from a tweet cache.

## 5. Code Examples
```java
// Redis ZSET Timeline Push (Spring Data Redis)
public void pushToFollowerTimeline(String followerId, String tweetId, long timestamp) {
    String key = "timeline:" + followerId;
    redis.opsForZSet().add(key, tweetId, timestamp);
    redis.opsForZSet().removeRange(key, 0, -801); // Keep latest 800
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Post[Post Tweet] --> DB[(Tweet DB)]
    Post --> K[Kafka]
    K --> Fanout[Fan-out Workers]
    Fanout -->|Normal User| Redis[(Follower Redis ZSETs)]
    Read[Get Feed] --> Redis
    Read -->|Merge Celebrity Tweets| Celeb[(Celebrity Cache)]
```

## 7. Real-World Usage
- **Twitter/X & Instagram:** Hybrid fan-out + ML ranking service on top of candidate generation.

## 8. Market Standard & Best Practices
1. Cap timeline cache size (e.g., 800 tweets) and paginate with cursor (`max_id`).

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Pushing a celebrity's tweet to 50M Redis lists synchronously—blocks workers for minutes.

## 10. Performance, Security, and Scalability Considerations
- Shard `tweets` by `tweet_id` (Snowflake) so time-range queries stay fast.

## 11. Comparison with Alternatives
| Model | Read Latency | Write Cost | Celebrity Safe? |
| :--- | :--- | :--- | :--- |
| **Fan-out on Write** | Ultra-low | High | No |
| **Fan-out on Read** | High | Low | Yes |
| **Hybrid** | Low | Balanced | **Yes** |

## 12. What's New & Upcoming
- Vector/embedding-based "For You" feeds alongside chronological "Following" feeds.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Push vs Pull fan-out?* — Push pre-computes timelines on write; Pull computes on read.
2. **Intermediate:** *How do you handle celebrities?* — Hybrid: skip fan-out on write for celebrities and merge their tweets on read.
3. **Advanced:** *How do you hydrate 50 tweets without N+1 queries?* — Batch `MGET` in Redis, falling back to `WHERE id IN (...)` in DB.

## 14. Hands-On Exercises & Mini Projects
1. Implement a Redis `ZSET` timeline with `ZADD` and `ZREVRANGE`.

## 15. Cheat Sheet
- **Hybrid Fan-out** = Push for normal users, Pull for celebrities, Redis `ZSET` for timelines.

## 16. References
- Alex Xu, *System Design Interview*, Ch. 11
