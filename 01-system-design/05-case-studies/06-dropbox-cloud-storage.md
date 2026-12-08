# Case Study: Design Dropbox / Google Drive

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
Cloud storage (Dropbox, Google Drive) syncs files across devices reliably while minimizing bandwidth using **chunking**, **deduplication**, and **delta sync**.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [05. Uber Ride Matching](./05-uber-ride-matching.md).
- **Next:** [07. Payment System](./07-payment-system.md).

## 3. Core Concepts Explained from Zero
- **Chunking:** Split large files into `4 MB` blocks. If you edit 1 line in a 100 MB file, only **1 chunk (4 MB)** is uploaded!
- **Deduplication:** Hash each chunk (`SHA-256`). If the chunk hash already exists in S3, skip uploading it.
- **Metadata DB:** Stores `(file_id, version, chunk_hashes[])` in SQL (ACID).

## 4. Deep Dive: Internals & Under the Hood
- **Sync Conflict:** If two devices edit the same file offline, create a conflicted copy (`file (conflicted copy).txt`) rather than silently overwriting.

## 5. Code Examples
```java
// SHA-256 Chunk Hasher (Java 21)
import java.security.MessageDigest;
import java.util.HexFormat;

public class ChunkHasher {
    public static String sha256(byte[] chunk) throws Exception {
        byte[] hash = MessageDigest.getInstance("SHA-256").digest(chunk);
        return HexFormat.of().formatHex(hash);
    }
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Client[Desktop Client] -->|1. Split 4MB Chunks + SHA-256| API[Metadata Service]
    API -->|2. Missing Chunks| S3[(S3 Block Storage)]
    API -->|3. Commit Version| DB[(Metadata SQL)]
    API -->|4. Notify Other Devices| WS[WebSocket / Long Poll]
```

## 7. Real-World Usage
- **Dropbox:** Uses `4 MB` block-level sync, S3/Magic Pocket storage, and MySQL metadata.

## 8. Market Standard & Best Practices
1. Compress and encrypt chunks client-side before uploading.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Re-uploading the entire 2 GB file on a 1-byte edit.

## 10. Performance, Security, and Scalability Considerations
- Content-addressed storage (`SHA-256` key) gives free deduplication across users.

## 11. Comparison with Alternatives
| Sync Method | Bandwidth | Complexity |
| :--- | :--- | :--- |
| **Whole-file upload** | High | Low |
| **4 MB Chunking + Delta** | **Low** | Medium |

## 12. What's New & Upcoming
- Content-defined chunking (Rabin fingerprinting) handles insertions/shifts better than fixed 4 MB boundaries.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Why split files into chunks?* — Resumable uploads, delta sync, and deduplication.
2. **Intermediate:** *How do you notify other devices of changes?* — WebSockets or HTTP Long Polling.
3. **Advanced:** *How do you handle offline edit conflicts?* — Optimistic concurrency (`expected_version`) + save conflicted copy.

## 14. Hands-On Exercises & Mini Projects
1. Write a CLI that splits a file into 4 MB chunks and computes SHA-256 hashes.

## 15. Cheat Sheet
- **4 MB Chunks** + **SHA-256 Deduplication** + **S3** + **SQL Metadata** + **WebSocket Sync**.

## 16. References
- Alex Xu, *System Design Interview*, Ch. 15 (Google Drive)
