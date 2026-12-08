# AI & LLM Integration: RAG, Vector Search, Agents, and MCP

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
Modern backend engineers increasingly build **AI-native features**: **RAG (Retrieval-Augmented Generation)** to ground LLMs in private company data, **Tool-Calling Agents**, and **MCP (Model Context Protocol)** servers.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [04-databases/04-vector-databases-data-modeling-migrations.md](../04-databases/04-vector-databases-data-modeling-migrations.md).
- **Next:** [02. Event-Driven AI & Platform Engineering](./02-event-driven-ai-and-platform-engineering.md).

## 3. Core Concepts Explained from Zero
- **RAG:** Chunk documents $\rightarrow$ embed into vectors $\rightarrow$ store in `pgvector`/Qdrant $\rightarrow$ on user query, retrieve top-K chunks $\rightarrow$ inject into LLM prompt.
- **Structured Outputs:** Force LLMs to return valid JSON matching a JSON Schema.
- **MCP (Model Context Protocol):** Open standard for connecting AI agents to tools, databases, and APIs cleanly.

## 4. Deep Dive: Internals & Under the Hood
- **Hybrid Search + Reranking:** Combine **Vector Search (semantic)** + **BM25 (keyword)**, then pass top-20 results through a **Cross-Encoder Reranker** for high accuracy.

## 5. Code Examples
```java
// Spring AI RAG Pattern (Conceptual)
List<Document> docs = vectorStore.similaritySearch(SearchRequest.query(userQuestion).withTopK(5));
String answer = chatClient.prompt()
        .user(u -> u.text("Answer using context:\n{ctx}\nQuestion: {q}")
                .param("ctx", docs)
                .param("q", userQuestion))
        .call().content();
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Q[User Query] --> Emb[Embedding Model]
    Emb --> VDB[(Vector DB: pgvector)]
    VDB -->|Top-K Chunks| Prompt[LLM Prompt]
    Prompt --> LLM[Gemini / GPT / Claude]
    LLM -->|Stream SSE| User[User]
```

## 7. Real-World Usage
- Internal docs assistants, customer support copilots, and code-search agents.

## 8. Market Standard & Best Practices
1. Always **stream** LLM responses via SSE.
2. Evaluate RAG quality with **groundedness / faithfulness** metrics.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Naive fixed-size chunking that cuts tables or code blocks in half.

## 10. Performance, Security, and Scalability Considerations
- **Prompt Injection:** Never trust user input; enforce **RBAC/tenant filters** on vector DB queries *before* passing chunks to the LLM.

## 11. Comparison with Alternatives
| Approach | Best For |
| :--- | :--- |
| **Prompting** | General reasoning |
| **RAG** | Private, up-to-date knowledge |
| **Fine-Tuning** | Specific style/domain format |

## 12. What's New & Upcoming
- **MCP (Model Context Protocol)** and **Agentic Workflows** are rapidly standardizing how backends expose tools to LLMs.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is RAG?* — Retrieving relevant private documents and injecting them into the LLM prompt to reduce hallucinations.
2. **Intermediate:** *Why Hybrid Search?* — Vector search handles synonyms; BM25 handles exact IDs/acronyms.
3. **Advanced:** *How do you prevent data leaks in multi-tenant RAG?* — Apply `WHERE tenant_id = ?` metadata filtering inside the vector search query.

## 14. Hands-On Exercises & Mini Projects
1. Build a Spring AI + `pgvector` Q&A endpoint over your own Markdown notes.

## 15. Cheat Sheet
- **RAG** = Chunk + Embed + Hybrid Search + Prompt + Stream SSE.

## 16. References
- Spring AI Docs | Model Context Protocol (MCP) Spec
