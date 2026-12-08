# Case Study: Design a Web Crawler & Search Typeahead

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
- **Web Crawler:** Discovers and downloads billions of web pages politely, avoiding infinite loops and duplicate content.
- **Typeahead (Autocomplete):** Returns top-$K$ search suggestions in `< 50 ms` as a user types each character.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [08. Notification System & Rate Limiter](./08-notification-and-rate-limiter.md).
- **Next:** [10. Ticket Booking & Distributed Cache](./10-ticket-booking-and-distributed-cache.md).

## 3. Core Concepts Explained from Zero
- **Web Crawler:**
  - **URL Frontier:** Priority + politeness queue (1 request per domain every $N$ seconds, respecting `robots.txt`).
  - **URL Deduplication:** **Bloom Filter** (space-efficient probabilistic set) + hash table.
- **Typeahead:**
  - **Trie (Prefix Tree):** Stores prefixes; each node caches the **top 10** most popular queries for that prefix for $O(L)$ lookup ($L$ = prefix length).

## 4. Deep Dive: Internals & Under the Hood
- **Typeahead Updates:** Don't update the Trie on every single search! Log queries to Kafka $\rightarrow$ aggregate hourly/daily via MapReduce/Flink $\rightarrow$ rebuild Trie snapshot and swap atomically.

## 5. Code Examples
```java
// Minimal Trie Node with Top-K Cache
import java.util.*;

class TrieNode {
    Map<Character, TrieNode> children = new HashMap<>();
    List<String> topQueries = new ArrayList<>();
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    F[URL Frontier] --> DL[HTML Downloader]
    DL --> Parse[Content Parser & Link Extractor]
    Parse --> BF{Bloom Filter: Seen?}
    BF -->|No| F
```

## 7. Real-World Usage
- **Google Search:** Uses distributed crawlers + Trie/prefix-cached autocomplete.

## 8. Market Standard & Best Practices
1. Always respect `robots.txt` and `Crawl-Delay` in crawlers.
2. Debounce typeahead keystrokes on the frontend (`200–300 ms`) to cut QPS by 70%.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Crawler Traps:** Infinite calendar URLs (`/calendar/2099/12/31`). *Fix:* Cap URL depth and detect repeating path segments.

## 10. Performance, Security, and Scalability Considerations
- Cache popular prefixes (`a`, `ab`, `app`) in CDN/Redis.

## 11. Comparison with Alternatives
| Typeahead Storage | Lookup Speed | Update Cost |
| :--- | :--- | :--- |
| **SQL `LIKE 'app%'`** | Slow at scale | Low |
| **Trie + Top-K Cache** | **`O(L)` (< 10 ms)** | Batch rebuild |

## 12. What's New & Upcoming
- Semantic/vector query suggestions alongside prefix matching.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Why use a Bloom Filter in a web crawler?* — Checks if a URL was already crawled using tiny memory.
2. **Intermediate:** *How do you make Trie lookups $O(L)$?* — Precompute and store the top-K results at every Trie node.
3. **Advanced:** *How do you enforce crawler politeness?* — Route URLs by `hash(domain)` to dedicated per-domain queues with rate limits.

## 14. Hands-On Exercises & Mini Projects
1. Build an in-memory Trie that returns top-5 suggestions for any prefix.

## 15. Cheat Sheet
- **Crawler:** Frontier (politeness) + Bloom Filter (dedup) + `robots.txt`.
- **Typeahead:** Frontend debounce + Trie with cached Top-K + Offline batch rebuild.

## 16. References
- Alex Xu, *System Design Interview*, Ch. 9 & 13
