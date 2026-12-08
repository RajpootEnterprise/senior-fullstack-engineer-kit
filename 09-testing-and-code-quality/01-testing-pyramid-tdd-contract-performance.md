# Testing Pyramid: Unit, Integration, Contract, E2E, and Performance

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
A balanced test suite catches bugs fast without slowing down CI. The **Testing Pyramid** (or **Testing Trophy**) prioritizes fast unit & integration tests, **Consumer-Driven Contract Tests** (Pact) for microservices, and **k6/Gatling** load tests.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02-java/09-testing-junit5-mockito-testcontainers.md](../02-java/09-testing-junit5-mockito-testcontainers.md).
- **Next:** [02. Clean Code, Refactoring & Code Reviews](./02-clean-code-refactoring-code-reviews.md).

## 3. Core Concepts Explained from Zero
- **Unit Tests:** Fast, isolated, test business logic.
- **Integration Tests:** Test DB/Kafka/HTTP wiring (Testcontainers).
- **Contract Tests (Pact):** Verify that Provider APIs don't break Consumer expectations without spinning up all microservices.
- **E2E Tests (Playwright):** Test critical user journeys in a real browser.
- **Performance Tests (k6):** Measure p95/p99 latency under load.

## 4. Deep Dive: Internals & Under the Hood
- **TDD (Red-Green-Refactor):** Write a failing test $\rightarrow$ write minimal code to pass $\rightarrow$ refactor cleanly.

## 5. Code Examples
```javascript
// k6 Load Test Script
import http from 'k6/http';
import { check } from 'k6';
export const options = { vus: 50, duration: '30s' };
export default function () {
  const res = http.get('http://localhost:8080/api/health');
  check(res, { 'status is 200': (r) => r.status === 200 });
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart TD
    E2E[E2E - Few, Slow] --> Int[Integration / Contract - Testcontainers / Pact]
    Int --> Unit[Unit Tests - Many, Fast]
```

## 7. Real-World Usage
- Run Unit + Testcontainers on every PR; run k6 load tests nightly or before major releases.

## 8. Market Standard & Best Practices
1. Test **behavior**, not internal implementation details.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Ice-Cream Cone Anti-Pattern:** Mostly slow, flaky E2E tests and almost no unit/integration tests.

## 10. Performance, Security, and Scalability Considerations
- Flaky tests destroy developer trust—quarantine or fix them immediately.

## 11. Comparison with Alternatives
| Layer | Speed | Confidence |
| :--- | :--- | :--- |
| **Unit** | Milliseconds | Logic |
| **Integration (Testcontainers)** | Seconds | Wiring + SQL |
| **E2E (Playwright)** | Minutes | Full user flow |

## 12. What's New & Upcoming
- **Playwright** and **k6** have become the modern industry standards for E2E and load testing.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Unit vs Integration test?* — Unit isolates a class with mocks; Integration tests real DB/network wiring.
2. **Intermediate:** *What is Contract Testing?* — Verifies API producer/consumer compatibility independently without full-environment E2E tests.
3. **Advanced:** *How do you test microservices without an unstable shared staging environment?* — Testcontainers + Pact Contract Tests + Ephemeral PR environments.

## 14. Hands-On Exercises & Mini Projects
1. Run a `k6` load test against a local Spring Boot endpoint.

## 15. Cheat Sheet
- **Unit** + **Testcontainers** + **Pact** + **Playwright** + **k6**.

## 16. References
- Martin Fowler, *The Practical Test Pyramid*
