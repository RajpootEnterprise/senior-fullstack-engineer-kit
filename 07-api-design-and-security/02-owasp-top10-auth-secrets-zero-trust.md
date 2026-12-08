# Security: OWASP Top 10, Auth Patterns, Secrets, and Zero Trust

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
Security is not a feature you bolt on at the end. Every senior engineer must defend against the **OWASP Top 10**, manage **secrets** properly, and design for **Zero Trust** ("never trust, always verify").

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01. API Design](./01-rest-graphql-grpc-versioning-pagination.md).
- **Next:** DevOps & Cloud — [08-devops-and-cloud/01-linux-git-docker-kubernetes.md](../08-devops-and-cloud/01-linux-git-docker-kubernetes.md).

## 3. Core Concepts Explained from Zero
- **Broken Access Control (OWASP #1):** Always verify `resource.ownerId == currentUser.id` (IDOR prevention), not just "is logged in".
- **Injection (SQLi):** Always use **parameterized queries / prepared statements**, never string concatenation.
- **XSS & CSRF:** Escape output + Content-Security-Policy (XSS); `SameSite=Lax/Strict` cookies + CSRF tokens (CSRF).
- **SSRF (Server-Side Request Forgery):** Never let users pass arbitrary URLs (`http://169.254.169.254/latest/meta-data/`) for your server to fetch without allowlisting.

## 4. Deep Dive: Internals & Under the Hood
- **Secrets Management:** Never commit `.env` or API keys to Git. Use **AWS Secrets Manager**, **HashiCorp Vault**, or **Kubernetes External Secrets** with automatic rotation.

## 5. Code Examples
```java
// Safe Parameterized Query (prevents SQL Injection)
PreparedStatement ps = conn.prepareStatement("SELECT * FROM users WHERE email = ?");
ps.setString(1, userInputEmail);
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Client -->|TLS 1.3| GW[API Gateway + WAF]
    GW -->|mTLS + JWT| Svc[Microservice]
    Svc -->|IAM Role| Vault[Secrets Manager / KMS]
```

## 7. Real-World Usage
- **Zero Trust:** Every internal service-to-service call requires **mTLS** + short-lived **JWT/SPIFFE** identity, even inside the VPC.

## 8. Market Standard & Best Practices
1. Enable **Dependabot / Trivy / Snyk** in CI to catch vulnerable dependencies.
2. Hash passwords with **Argon2id** or **BCrypt** (cost $\ge 12$).

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Checking authorization only in the React frontend (attackers call your API directly with `curl`).

## 10. Performance, Security, and Scalability Considerations
- Rate-limit login/OTP endpoints to prevent credential stuffing.

## 11. Comparison with Alternatives
| Threat | Defense |
| :--- | :--- |
| **SQL Injection** | Parameterized queries |
| **IDOR** | Server-side ownership check |
| **XSS** | Output encoding + CSP |

## 12. What's New & Upcoming
- **Passkeys (WebAuthn / FIDO2):** Phishing-resistant passwordless authentication replacing SMS OTPs.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *How do you prevent SQL Injection?* — Prepared statements / parameterized queries.
2. **Intermediate:** *What is IDOR?* — Insecure Direct Object Reference: accessing `/orders/102` belonging to another user because the server didn't check ownership.
3. **Advanced:** *How do you prevent SSRF?* — Block private/link-local IP ranges (`169.254.0.0/16`, `10.0.0.0/8`, `127.0.0.1`), disable redirects, and use an allowlist.

## 14. Hands-On Exercises & Mini Projects
1. Run `trivy fs .` or `gitleaks` on a repo to scan for CVEs and leaked secrets.

## 15. Cheat Sheet
- **Parameterized Queries** + **Ownership Checks (IDOR)** + **Vault/Secrets Manager** + **mTLS**.

## 16. References
- OWASP Top 10 (https://owasp.org/Top10/)
