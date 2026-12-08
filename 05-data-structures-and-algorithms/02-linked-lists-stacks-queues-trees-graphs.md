# DSA: Linked Lists, Stacks, Queues, Trees, and Graphs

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
**Stacks/Queues** (`ArrayDeque`), **Trees** (BST, DFS/BFS), and **Graphs** (Topological Sort, Union-Find, Dijkstra) model hierarchies, dependencies, and networks.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01. Arrays, Strings, Hashing & Two Pointers](./01-arrays-strings-hashing-two-pointers.md).
- **Next:** [03. Heaps, Tries, DP, Greedy & Backtracking](./03-heaps-tries-dp-greedy-backtracking.md).

## 3. Core Concepts Explained from Zero
- **Monotonic Stack:** Finds next greater/smaller element in $O(N)$.
- **BFS (Queue):** Shortest path in unweighted graphs & level-order tree traversal.
- **DFS (Recursion/Stack):** Connected components, cycle detection, tree height.
- **Topological Sort (Kahn's Algorithm):** Orders DAG dependencies (build systems, course prerequisites).

## 4. Deep Dive: Internals & Under the Hood
- **Union-Find (Disjoint Set):** With **path compression** + **union by rank**, checks connectivity in $O(\alpha(N)) \approx O(1)$ amortized time.

## 5. Code Examples
```java
// BFS Level-Order Traversal (Java 21)
public List<List<Integer>> levelOrder(TreeNode root) {
    List<List<Integer>> res = new ArrayList<>();
    if (root == null) return res;
    Queue<TreeNode> q = new ArrayDeque<>();
    q.add(root);
    while (!q.isEmpty()) {
        int size = q.size();
        List<Integer> level = new ArrayList<>();
        for (int i = 0; i < size; i++) {
            TreeNode node = q.poll();
            level.add(node.val);
            if (node.left != null) q.add(node.left);
            if (node.right != null) q.add(node.right);
        }
        res.add(level);
    }
    return res;
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    A[Task A] --> B[Task B]
    A --> C[Task C]
    B --> D[Task D]
    C --> D
```

## 7. Real-World Usage
- Maven/Gradle dependency resolution (Topological Sort), social network mutual friends (BFS), and Google Maps routing (Dijkstra/A*).

## 8. Market Standard & Best Practices
1. Always use `ArrayDeque` instead of legacy `Stack` or `LinkedList` for stacks/queues in Java.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Forgetting a `visited` set in graph BFS/DFS (infinite loops on cycles!).

## 10. Performance, Security, and Scalability Considerations
- Deep recursion ($> 10,000$ nodes) can cause `StackOverflowError`—use iterative DFS with `ArrayDeque`.

## 11. Comparison with Alternatives
| Traversal | Data Structure | Best For |
| :--- | :--- | :--- |
| **BFS** | `Queue` | Shortest unweighted path |
| **DFS** | Recursion / `Stack` | Cycles, paths, topological sort |

## 12. What's New & Upcoming
- Standard graph algorithms remain timeless; modern Java `ArrayDeque` is the fastest queue/stack implementation.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Detect a cycle in a Linked List?* — Floyd's Tortoise & Hare (slow + fast pointers).
2. **Intermediate:** *Course Schedule (Cycle in Directed Graph)?* — Kahn's BFS Topological Sort or 3-color DFS.
3. **Advanced:** *Shortest path with weighted edges?* — Dijkstra's algorithm with `PriorityQueue`.

## 14. Hands-On Exercises & Mini Projects
1. Implement **LRU Cache** (`HashMap` + Doubly Linked List) in $O(1)$.

## 15. Cheat Sheet
- `ArrayDeque` for Stack/Queue | `visited` set for Graphs | Kahn's for DAGs.

## 16. References
- CLRS, *Introduction to Algorithms*
