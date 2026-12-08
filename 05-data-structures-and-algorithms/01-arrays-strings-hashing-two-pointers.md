# DSA: Arrays, Strings, Hashing, and Two Pointers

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
Arrays, Strings, HashMaps, Two Pointers, and Sliding Window account for **~40% of all coding interview questions** and power everyday backend data processing.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02-java/02-collections-internals-hashmap-concurrenthashmap.md](../02-java/02-collections-internals-hashmap-concurrenthashmap.md).
- **Next:** [02. Linked Lists, Stacks, Queues, Trees & Graphs](./02-linked-lists-stacks-queues-trees-graphs.md).

## 3. Core Concepts Explained from Zero
- **Hashing:** $O(1)$ average lookup (Two Sum, Group Anagrams, Subarray Sum Equals K with Prefix Sum).
- **Two Pointers:** Converging (`left`, `right`) on sorted arrays or fast/slow pointers.
- **Sliding Window:** Fixed or variable window `[left, right]` for substring/subarray problems in $O(N)$.

## 4. Deep Dive: Internals & Under the Hood
- **Sliding Window Invariant:** Expand `right` to include elements; shrink `left` while the window condition is violated. Each element enters and leaves the window at most once $\rightarrow O(N)$ total!

## 5. Code Examples
```java
// Java 21: Longest Substring Without Repeating Characters — O(N)
import java.util.HashMap;
import java.util.Map;

public class SlidingWindow {
    public static int lengthOfLongestSubstring(String s) {
        Map<Character, Integer> lastSeen = new HashMap<>();
        int left = 0, maxLen = 0;
        for (int right = 0; right < s.length(); right++) {
            char c = s.charAt(right);
            if (lastSeen.containsKey(c)) {
                left = Math.max(left, lastSeen.get(c) + 1);
            }
            lastSeen.put(c, right);
            maxLen = Math.max(maxLen, right - left + 1);
        }
        return maxLen;
    }
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    L[left pointer] -->|Shrink when invalid| W[Window]
    R[right pointer] -->|Expand each step| W
```

## 7. Real-World Usage
- Rate-limiting sliding windows, log stream deduplication, and text search.

## 8. Market Standard & Best Practices
1. State **Time & Space complexity** before coding in interviews.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- String concatenation inside a loop (`s += c` is $O(N^2)$); always use `StringBuilder`.

## 10. Performance, Security, and Scalability Considerations
- Arrays have superior CPU cache locality compared to linked structures.

## 11. Comparison with Alternatives
| Pattern | Time | Space |
| :--- | :--- | :--- |
| **Brute Force Nested Loop** | $O(N^2)$ | $O(1)$ |
| **HashMap / Sliding Window** | **$O(N)$** | $O(N)$ / $O(1)$ |

## 12. What's New & Upcoming
- Java 21 `StringBuilder.repeat()` and `SequencedCollection` simplify array/string manipulation.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Two Sum in $O(N)$?* — Store `target - nums[i]` in a `HashMap`.
2. **Intermediate:** *Container With Most Water?* — Two pointers moving the shorter wall inward.
3. **Advanced:** *Minimum Window Substring?* — Variable sliding window with character frequency map.

## 14. Hands-On Exercises & Mini Projects
1. Solve: Two Sum, Valid Anagram, 3Sum, Longest Substring Without Repeating Characters.

## 15. Cheat Sheet
- Sorted? **Two Pointers / Binary Search**. Subarray/Substring? **Sliding Window / Prefix Sum**.

## 16. References
- NeetCode 150 | *Cracking the Coding Interview*
