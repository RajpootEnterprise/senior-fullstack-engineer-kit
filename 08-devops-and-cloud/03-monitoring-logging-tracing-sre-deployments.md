# Monitoring, Logging, Tracing, SRE Practices, and Deployment Strategies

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
Shipping code safely requires **zero-downtime deployment strategies** (Rolling, Blue-Green, Canary), **feature flags**, and **blameless postmortems**.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02. CI/CD, Terraform & AWS Core Services](./02-cicd-terraform-aws-core-services.md).
- **Next:** Testing & Code Quality — [09-testing-and-code-quality/01-testing-pyramid-tdd-contract-performance.md](../09-testing-and-code-quality/01-testing-pyramid-tdd-contract-performance.md).

## 3. Core Concepts Explained from Zero
- **Rolling Deployment:** Replaces old Pods gradually. Zero extra infra, slower rollback.
- **Blue-Green Deployment:** Two identical environments; switch LB traffic from Blue $\rightarrow$ Green. Instant rollback, 2x infra cost during deploy.
- **Canary Deployment:** Route 1% $\rightarrow$ 10% $\rightarrow$ 50% $\rightarrow$ 100% of traffic to the new version while watching error/latency SLOs.

## 4. Deep Dive: Internals & Under the Hood
- **Decouple Deploy from Release:** Deploy code behind a **Feature Flag** (LaunchDarkly, Unleash) so you can turn a broken feature off in 1 second without redeploying.

## 5. Code Examples
```yaml
# Argo Rollouts Canary Strategy (Kubernetes)
strategy:
  canary:
    steps:
      - setWeight: 5
      - pause: { duration: 5m }
      - setWeight: 25
      - pause: { duration: 10m }
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    LB[Load Balancer] -->|95%| V1[Stable v1]
    LB -->|5%| V2[Canary v2]
```

## 7. Real-World Usage
- **Blameless Postmortems:** Focus on *systemic fixes* (missing alerts, missing circuit breakers), never blaming individuals.

## 8. Market Standard & Best Practices
1. Alert on **symptoms** (user-facing 5xx/latency burn rate), not noisy causes (CPU at 75%).

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Deploying database-breaking schema changes in the same step as app code.

## 10. Performance, Security, and Scalability Considerations
- Automated canary analysis rolls back automatically if p99 or 5xx spikes.

## 11. Comparison with Alternatives
| Strategy | Rollback Speed | Extra Cost |
| :--- | :--- | :--- |
| **Rolling** | Medium | None |
| **Blue-Green** | **Instant** | 2x during deploy |
| **Canary** | Fast | Minimal |

## 12. What's New & Upcoming
- **GitOps (ArgoCD / Flux):** Git is the single source of truth; cluster state continuously reconciles to match Git.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Blue-Green vs Canary?* — Blue-Green switches 100% of traffic at once; Canary shifts traffic gradually (1% $\rightarrow$ 100%).
2. **Intermediate:** *What is GitOps?* — Managing K8s deployments declaratively via Git PRs with an in-cluster controller (ArgoCD).
3. **Advanced:** *How do you make deployments safe with DB schema changes?* — Backward-compatible Expand & Contract migrations + Feature Flags.

## 14. Hands-On Exercises & Mini Projects
1. Set up a 2-replica rolling update in Kubernetes and test zero-downtime with `hey`.

## 15. Cheat Sheet
- **Canary** + **Feature Flags** + **GitOps (ArgoCD)** + **Blameless Postmortems**.

## 16. References
- Google SRE Workbook — *Postmortem Culture*
