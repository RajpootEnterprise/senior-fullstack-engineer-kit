# 04. Databases — SQL & NoSQL

## Indexing Rules of Thumb
- **Composite Index Order:** Put equality columns first, range columns last (e.g., `(status, created_at)`).
- **Avoid `SELECT *`:** Fetch only needed columns to reduce I/O and enable covering indexes.
- **Use `EXPLAIN ANALYZE`:** Verify index usage and watch out for sequential scans on large tables.

## Included Code
- [`indexing-and-queries.sql`](./indexing-and-queries.sql) — Composite index, keyset pagination, and `EXPLAIN ANALYZE` examples.