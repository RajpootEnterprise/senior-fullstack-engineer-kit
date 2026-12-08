# 01. System Design Cheat Sheet

## Core Building Blocks
- **Load Balancer (L4 vs L7):** Distributes traffic across healthy instances; L7 supports path/header routing and TLS termination.
- **Caching (Cache-Aside, Write-Through, Write-Back):** Use Redis/Memcached for hot reads; always set a TTL and handle cache stampedes (mutex/jitter).
- **Rate Limiting:** Token Bucket (allows bursts), Leaky Bucket (smooth rate), Sliding Window Log/Counter.
- **Message Queues (Kafka / RabbitMQ):** Decouple slow/async work (emails, video processing, webhooks) from the request path.

## CAP Theorem
During a network partition (**P**), choose between:
- **CP (Consistency + Partition Tolerance):** Banking, inventory locks.
- **AP (Availability + Partition Tolerance):** Social feeds, analytics, caching.

## Scaling Checklist
1. **Stateless app servers** (store sessions in Redis/JWT, not in-memory).
2. **Database read replicas** for read-heavy workloads.
3. **CDN** for static assets and edge caching.
4. **Database sharding / partitioning** when a single primary hits write or storage limits.