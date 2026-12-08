# Case Study: Design a Notification System & Distributed Rate Limiter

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
A **Notification System** delivers millions of Push, SMS, and Email alerts reliably without spamming users. A **Distributed Rate Limiter** protects every API from abuse across a fleet of servers.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [07. Payment System](./07-payment-system.md).
- **Next:** [09. Web Crawler & Typeahead](./09-web-crawler-and-typeahead.md).

## 3. Core Concepts Explained from Zero
- **Notification Channels:** APNs (iOS), FCM (Android), Twilio (SMS), SendGrid/SES (Email).
- **Priority Queues:** Separate **OTP/Security** (high priority, `< 2s`) from **Marketing** (low priority, batchable).
- **User Preferences & Rate Limiting:** Check opt-out settings and cap promotional notifications (e.g., max 3/day).

## 4. Deep Dive: Internals & Under the Hood
- **Decoupled Workers:** API pushes `NotificationEvent` to Kafka $\rightarrow$ **Preference/Template Worker** $\rightarrow$ channel-specific queues (`push_q`, `sms_q`, `email_q`) $\rightarrow$ **Sender Workers** with exponential backoff + DLQ.

## 5. Code Examples
```java
// Priority-aware Notification Event (Java 21)
public record NotificationEvent(String eventId, String userId, String channel, String priority, String templateId) {}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    API[Notification API] --> K[Kafka]
    K --> W[Preference & Template Worker]
    W --> PQ[Push Queue] --> FCM[APNs / FCM]
    W --> SQ[SMS Queue] --> Twilio[Twilio]
    W --> EQ[Email Queue] --> SES[SES / SendGrid]
```

## 7. Real-World Usage
- **Airbnb / Uber:** Route OTPs through dedicated high-priority queues with multi-provider SMS failover.

## 8. Market Standard & Best Practices
1. Deduplicate by `eventId` so retries never send duplicate OTPs/emails.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Sharing one queue for marketing blasts and password-reset OTPs (marketing delays OTPs!).

## 10. Performance, Security, and Scalability Considerations
- Honor unsubscribe/opt-out preferences before sending.

## 11. Comparison with Alternatives
| Channel | Latency | Cost |
| :--- | :--- | :--- |
| **Push (APNs/FCM)** | `< 1s` | Free |
| **Email (SES)** | Seconds | Very Low |
| **SMS (Twilio)** | Seconds | High |

## 12. What's New & Upcoming
- Unified notification platforms (Knock, Novu) abstracting multi-channel routing and preferences.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *How do you prevent marketing emails from delaying OTPs?* — Separate priority queues.
2. **Intermediate:** *How do you prevent duplicate notifications?* — Idempotency key (`eventId`) checked in Redis/DB.
3. **Advanced:** *How do you handle third-party provider outages (e.g., Twilio down)?* — Circuit breaker + automatic failover to a secondary SMS provider.

## 14. Hands-On Exercises & Mini Projects
1. Build a priority-queue notification dispatcher with RabbitMQ/Kafka.

## 15. Cheat Sheet
- **Separate Priority Queues** + **User Preferences** + **Idempotency** + **DLQ**.

## 16. References
- Alex Xu, *System Design Interview*, Ch. 10
