# Spring Cloud: Gateway, Config, Discovery, and Resilience4j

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
**Spring Cloud** provides the building blocks for distributed microservices: **Spring Cloud Gateway** (routing/rate-limiting), **Config Server** (centralized config), **Service Discovery** (Eureka/Kubernetes DNS), and **Resilience4j** (circuit breakers).

## 2. Prerequisites & Learning Path
- **Prerequisites:** [06. Spring Security](./06-spring-security-jwt-oauth2-oidc.md).
- **Next:** [08. Messaging, Batch, Scheduling & Caching](./08-messaging-batch-scheduling-caching.md).

## 3. Core Concepts Explained from Zero
- **Spring Cloud Gateway:** Non-blocking API Gateway with `Predicates` (match path/headers) and `Filters` (strip prefix, rate limit, add headers).
- **Service Discovery:** In Kubernetes, **Kubernetes Services (CoreDNS)** replaces Eureka; outside K8s, Eureka/Consul tracks instance IPs.

## 4. Deep Dive: Internals & Under the Hood
- **Spring Cloud Config:** Pulls `application.yml` from a Git repo and broadcasts updates via `/actuator/refresh` or Spring Cloud Bus.

## 5. Code Examples
```yaml
resilience4j:
  circuitbreaker:
    instances:
      inventory:
        slidingWindowSize: 10
        failureRateThreshold: 50
        waitDurationInOpenState: 10s
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Client --> GW[Spring Cloud Gateway]
    GW --> S1[Order Service]
    S1 -->|Resilience4j| S2[Inventory Service]
```

## 7. Real-World Usage
- **Kubernetes-native teams** often use Ingress/Envoy + K8s ConfigMaps instead of Eureka + Config Server, while keeping **Spring Cloud Gateway** and **Resilience4j**.

## 8. Market Standard & Best Practices
1. Don't add Eureka/Config Server if you already run on Kubernetes (use K8s native Services & ConfigMaps).

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Putting heavy database calls inside Spring Cloud Gateway filters.

## 10. Performance, Security, and Scalability Considerations
- Validate JWTs once at the Gateway and propagate user claims/headers internally (or use mTLS).

## 11. Comparison with Alternatives
| Need | Spring Cloud | Kubernetes Native |
| :--- | :--- | :--- |
| **Discovery** | Eureka | K8s Service / CoreDNS |
| **Config** | Config Server | ConfigMap / Secrets |

## 12. What's New & Upcoming
- **Spring Cloud Gateway MVC** (alongside WebFlux Gateway) supports Virtual Threads.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *What is Spring Cloud Gateway?* — A non-blocking API Gateway for routing, filtering, and rate limiting.
2. **Intermediate:** *Do you need Eureka on Kubernetes?* — No, K8s Services + CoreDNS handle discovery natively.
3. **Advanced:** *How does Resilience4j differ from Hystrix?* — Resilience4j is lightweight, functional, and actively maintained; Hystrix is deprecated.

## 14. Hands-On Exercises & Mini Projects
1. Configure a Spring Cloud Gateway route with `RequestRateLimiter` backed by Redis.

## 15. Cheat Sheet
- Gateway + Resilience4j + K8s-native Discovery/Config.

## 16. References
- Spring Cloud Documentation
