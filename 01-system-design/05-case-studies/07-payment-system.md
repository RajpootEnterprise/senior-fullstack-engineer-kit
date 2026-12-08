# Case Study: Design a Payment System (Stripe / Razorpay)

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
A payment system must **never lose money, never double-charge, and always maintain a balanced audit trail**. It combines **Idempotency**, **Double-Entry Bookkeeping**, **PSP (Payment Service Provider) integration**, and **Reconciliation**.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [06. Dropbox Cloud Storage](./06-dropbox-cloud-storage.md), [02-building-blocks/08-idempotency-and-unique-constraints.md](../02-building-blocks/08-idempotency-and-unique-constraints.md).
- **Next:** [08. Notification System & Rate Limiter](./08-notification-and-rate-limiter.md).

## 3. Core Concepts Explained from Zero
- **Pay-in vs. Pay-out:** Collecting money from a customer vs. settling funds to a merchant's bank account.
- **Double-Entry Ledger:** Every transaction creates **two** immutable entries: a **Debit** (`-$100` from Buyer) and a **Credit** (`+$100` to Merchant). The sum of all entries is always `0`.
- **Reconciliation:** Nightly batch job comparing your internal ledger against the PSP/bank settlement file to catch discrepancies.

## 4. Deep Dive: Internals & Under the Hood
- **Store Money as Integers (Minor Units):** Never use `float`/`double` (`0.1 + 0.2 = 0.30000000000000004`). Store `$10.50` as `1050` (`BIGINT`) + `currency = 'USD'`.

## 5. Code Examples
```sql
-- Double-Entry Ledger Table (PostgreSQL)
CREATE TABLE ledger_entries (
    id          BIGINT PRIMARY KEY,
    tx_id       UUID NOT NULL,
    account_id  UUID NOT NULL,
    amount      BIGINT NOT NULL, -- positive = credit, negative = debit (in cents)
    currency    CHAR(3) NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

## 6. Architecture & Flow Diagrams
```mermaid
sequenceDiagram
    participant C as Checkout
    participant Pay as Payment Service
    participant DB as Ledger DB (ACID)
    participant PSP as Stripe / PSP

    C->>Pay: POST /pay (Idempotency-Key)
    Pay->>DB: Record EXECUTING
    Pay->>PSP: Charge Card
    PSP-->>Pay: Succeeded
    Pay->>DB: Double-Entry Ledger + COMPLETED
    Pay-->>C: 200 OK
```

## 7. Real-World Usage
- **Uber / Airbnb / Stripe:** Use immutable double-entry ledgers + asynchronous webhook verification + nightly reconciliation.

## 8. Market Standard & Best Practices
1. Never store raw card numbers (PAN/CVV)—use PSP tokenization to stay **PCI-DSS** compliant.
2. Always use `Idempotency-Key` on payment APIs.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Using `DOUBLE` or `FLOAT` for currency.
- Updating `balance` in place without an immutable ledger.

## 10. Performance, Security, and Scalability Considerations
- Verify PSP webhook signatures (`HMAC-SHA256`) before trusting payment status updates.

## 11. Comparison with Alternatives
| Approach | Auditability | Precision |
| :--- | :--- | :--- |
| **Single `balance` column** | Poor | Risky |
| **Double-Entry Ledger (`BIGINT`)** | **Complete** | **Exact** |

## 12. What's New & Upcoming
- **TigerBeetle:** Purpose-built distributed financial accounting database capable of 1M+ TPS.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Why store money as integers (cents) instead of floats?* — Floating-point rounding errors.
2. **Intermediate:** *What is double-entry bookkeeping?* — Every transfer records both a debit and an equal credit; sum is always zero.
3. **Advanced:** *How do you handle a timeout from Stripe where you don't know if the charge succeeded?* — Mark as `PENDING`, retry with the same `Idempotency-Key`, and reconcile via webhooks/settlement reports.

## 14. Hands-On Exercises & Mini Projects
1. Implement a double-entry transfer in PostgreSQL with `CHECK (amount <> 0)` and a transaction.

## 15. Cheat Sheet
- `BIGINT` cents + `Idempotency-Key` + **Double-Entry Ledger** + **PCI Tokenization** + **Reconciliation**.

## 16. References
- Alex Xu, *System Design Interview Vol. 2*, Ch. 11 (Payment System)
