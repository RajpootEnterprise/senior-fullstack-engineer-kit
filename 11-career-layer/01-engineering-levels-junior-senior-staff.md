# Engineering Levels: Junior -> Senior -> Staff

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
Advancing from **Junior** to **Senior** and **Staff** isn't about memorizing more syntax—it's about **scope of ownership, handling ambiguity, technical trade-offs, and multiplying your team**.

## 2. Prerequisites & Learning Path
- **Prerequisites:** All technical tracks.
- **Next:** [02. Interview Prep, Projects & Resume Guide](./02-interview-prep-projects-and-resume-guide.md).

## 3. Core Concepts Explained from Zero
- **Junior (L3):** Executes well-defined tasks with guidance; focuses on writing clean, tested code.
- **Mid-Level (L4):** Owns features end-to-end (design, code, tests, deploy, monitor).
- **Senior (L5):** Owns entire systems/services, handles ambiguous requirements, mentors others, and makes sound architectural trade-offs.
- **Staff (L6+):** Multi-team technical strategy, RFCs, resolving org-wide bottlenecks, and aligning tech with business goals.

## 4. Deep Dive: Internals & Under the Hood
- **Writing RFCs / Design Docs:** State the **Problem**, **Goals/Non-Goals**, **Proposed Architecture**, **Alternatives Considered**, and **Operational/Rollout Plan**.

## 5. Code Examples
```markdown
# Minimal RFC / Design Doc Template
1. Context & Problem
2. Goals & Non-Goals
3. Proposed Design (Diagrams + API + DB Schema)
4. Alternatives Considered & Trade-offs
5. Rollout, Monitoring & Rollback Plan
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Jr[Junior: Tasks] --> Mid[Mid: Features] --> Sr[Senior: Systems] --> Staff[Staff: Multi-Team Strategy]
```

## 7. Real-World Usage
- Keep a **Brag Document** (weekly log of shipped projects, incidents resolved, and metrics improved) for performance reviews.

## 8. Market Standard & Best Practices
1. Communicate trade-offs clearly to both engineers and product managers.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Hero Coding:** Working 80 hours alone instead of unblocking and mentoring the team.

## 10. Performance, Security, and Scalability Considerations
- Staff engineers optimize **organizational velocity**, not just code micro-benchmarks.

## 11. Comparison with Alternatives
| Level | Scope | Ambiguity |
| :--- | :--- | :--- |
| **Junior** | Task | Low |
| **Senior** | Service / Team | High |
| **Staff** | Multi-Team / Org | Very High |

## 12. What's New & Upcoming
- AI coding assistants raise the bar: **system design, debugging, and architectural judgment** matter more than ever.

## 13. Interview Questions (Beginner to Advanced)
1. **Behavioral:** *Tell me about a time you disagreed with a technical decision.* — Use **STAR** (Situation, Task, Action, Result) with data.

## 14. Hands-On Exercises & Mini Projects
1. Start a `brag-doc.md` and write a 1-page RFC for your next project.

## 15. Cheat Sheet
- **Senior** = Ownership + Trade-offs + Mentorship. **Staff** = Multi-team leverage + RFCs.

## 16. References
- Will Larson, *Staff Engineer* | Tanya Reilly, *The Staff Engineer's Path*
