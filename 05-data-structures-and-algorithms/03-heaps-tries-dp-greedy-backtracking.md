# DSA: Heaps, Tries, Dynamic Programming, Greedy, and Backtracking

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
**Heaps** (`PriorityQueue`) solve Top-K and scheduling problems; **Tries** power autocomplete; **Dynamic Programming (DP)** optimizes overlapping subproblems; **Greedy** and **Backtracking** handle optimization and combinatorial search.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02. Linked Lists, Stacks, Queues, Trees & Graphs](./02-linked-lists-stacks-queues-trees-graphs.md).
- **Next:** Computer Fundamentals — [06-computer-fundamentals/01-operating-systems-processes-threads-memory.md](../06-computer-fundamentals/01-operating-systems-processes-threads-memory.md).

## 3. Core Concepts Explained from Zero
- **Heap (`PriorityQueue`):** $O(\log N)$ insert/poll, $O(1)$ peek min/max. For **Top-K Largest**, maintain a **Min-Heap** of size $K$.
- **Dynamic Programming:** Memoization (Top-Down) or Tabulation (Bottom-Up) when a problem has **overlapping subproblems** + **optimal substructure**.

## 4. Deep Dive: Internals & Under the Hood
- **1D Space-Optimized DP:** Many 2D DP tables (`dp[i][j]`) only depend on the previous row, reducing space from $O(N \cdot M)$ to $O(M)$.

## 5. Code Examples
```java
// Top-K Frequent Elements using Min-Heap — O(N log K)
PriorityQueue<Map.Entry<Integer, Integer>> minHeap =
        new PriorityQueue<>(Comparator.comparingInt(Map.Entry::getValue));
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Rec[Recursion] -->|Add Cache| Memo[Top-Down Memoization]
    Memo -->|Flip to Loops| Tab[Bottom-Up Tabulation]
```

## 7. Real-World Usage
- Task schedulers (Min-Heap), autocomplete (Trie), and diff algorithms (LCS DP).

## 8. Market Standard & Best Practices
1. For DP, always start by defining the **state** (`dp[i] = ...`) and **recurrence relation** before writing code.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Using a Max-Heap of size $N$ for Top-K ($O(N \log N)$) instead of a Min-Heap of size $K$ ($O(N \log K)$).

## 10. Performance, Security, and Scalability Considerations
- Backtracking is exponential ($O(2^N)$ or $O(N!)$)—prune invalid branches early.

## 11. Comparison with Alternatives
| Technique | When to Use |
| :--- | :--- |
| **Greedy** | Local optimal choice leads to global optimum |
| **DP** | Need to explore all subproblems & memoize |
| **Backtracking** | Generate all valid combinations/permutations |

## 12. What's New & Upcoming
- Classic algorithmic foundations remain unchanged.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Climbing Stairs?* — Fibonacci DP in $O(N)$ time, $O(1)$ space.
2. **Intermediate:** *Merge K Sorted Lists?* — Min-Heap of size $K$ in $O(N \log K)$.
3. **Advanced:** *0/1 Knapsack / Coin Change?* — 1D DP array iterating weights/amounts.

## 14. Hands-On Exercises & Mini Projects
1. Solve: Top K Frequent Elements, Coin Change, Word Search (Backtracking).

## 15. Cheat Sheet
- Top-K $\rightarrow$ **Min-Heap** | Prefix $\rightarrow$ **Trie** | Overlapping Subproblems $\rightarrow$ **DP**.

## 16. References
- NeetCode 150 | *Elements of Programming Interviews in Java*
