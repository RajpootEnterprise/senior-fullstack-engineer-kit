# 02. Backend — Java & Spring Boot

## Production Best Practices
- **Avoid N+1 Queries:** Use `@EntityGraph` or `JOIN FETCH` instead of lazy-loading inside loops.
- **Global Exception Handling:** Centralize errors with `@RestControllerAdvice` and return consistent `ProblemDetail` / JSON payloads.
- **Idempotency:** Use idempotency keys for payment/order creation endpoints.
- **Graceful Shutdown:** Enable `server.shutdown=graceful` so in-flight requests finish before container termination.

## Included Code
- [`RateLimiterFilter.java`](./RateLimiterFilter.java) — Lightweight in-memory Token Bucket filter for Spring Boot APIs.