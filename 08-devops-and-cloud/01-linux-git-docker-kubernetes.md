# DevOps: Linux, Git, Docker, and Kubernetes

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
Modern backend engineers ship code in **Docker** containers orchestrated by **Kubernetes**, using **Git** workflows and **Linux** CLI debugging.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [07-api-design-and-security/02-owasp-top10-auth-secrets-zero-trust.md](../07-api-design-and-security/02-owasp-top10-auth-secrets-zero-trust.md).
- **Next:** [02. CI/CD, Terraform & AWS Core Services](./02-cicd-terraform-aws-core-services.md).

## 3. Core Concepts Explained from Zero
- **Docker:** Packages app + runtime into immutable layers. Use **multi-stage builds** and **non-root users**.
- **Kubernetes (K8s):**
  - **Pod:** Smallest deployable unit (1+ containers).
  - **Deployment:** Manages ReplicaSets and rolling updates.
  - **Service:** Stable virtual IP + DNS for Pods.
  - **HPA (Horizontal Pod Autoscaler):** Scales Pods based on CPU/memory/custom metrics.

## 4. Deep Dive: Internals & Under the Hood
- **K8s Probes:** `livenessProbe` (restart stuck container) vs. `readinessProbe` (remove from Service endpoints until ready).

## 5. Code Examples
```yaml
# Kubernetes Deployment Snippet with Probes & Resource Limits
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-api
spec:
  replicas: 3
  template:
    spec:
      containers:
        - name: app
          image: ghcr.io/org/order-api:1.0.0
          resources:
            requests: { cpu: "250m", memory: "512Mi" }
            limits:   { cpu: "1000m", memory: "1Gi" }
          readinessProbe:
            httpGet: { path: /actuator/health/readiness, port: 8080 }
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Ing[Ingress] --> Svc[K8s Service]
    Svc --> P1[Pod 1]
    Svc --> P2[Pod 2]
    Svc --> P3[Pod 3]
```

## 7. Real-World Usage
- `kubectl logs`, `kubectl describe pod`, `kubectl top pods` for daily debugging.

## 8. Market Standard & Best Practices
1. Always set `resources.requests` and `resources.limits` on every Pod.
2. Never use `:latest` image tags in production—pin immutable digests or semver tags.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Running containers as `root` or without `readinessProbe` (causes 502s during rolling deploys).

## 10. Performance, Security, and Scalability Considerations
- Use **PodDisruptionBudgets (PDB)** so cluster upgrades never take down all replicas at once.

## 11. Comparison with Alternatives
| Platform | Best For |
| :--- | :--- |
| **Kubernetes (EKS/GKE)** | Multi-service orchestration at scale |
| **AWS ECS / Cloud Run** | Simpler container hosting |

## 12. What's New & Upcoming
- **Gateway API** in Kubernetes is replacing legacy `Ingress` resources.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *`livenessProbe` vs `readinessProbe`?* — Liveness restarts unhealthy Pods; Readiness controls whether traffic is routed to the Pod.
2. **Intermediate:** *How do you shrink a Docker image?* — Multi-stage build + Alpine/Distroless base + `.dockerignore`.
3. **Advanced:** *What happens during `kubectl rollout` with zero downtime?* — New Pods pass `readinessProbe` before old Pods receive `SIGTERM` and drain in-flight requests.

## 14. Hands-On Exercises & Mini Projects
1. Containerize a Spring Boot app with a multi-stage `Dockerfile` and run it in `kind` or `minikube`.

## 15. Cheat Sheet
- Multi-stage Docker + Non-root + K8s `requests/limits` + `readinessProbe` + PDB.

## 16. References
- Kubernetes Official Documentation
