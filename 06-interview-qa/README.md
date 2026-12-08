# 06. Senior Full-Stack Engineer Interview Q&A

### 1. How do you fix the N+1 query problem in JPA/Hibernate?
Use `JOIN FETCH` in JPQL or `@EntityGraph` on the repository method so related entities are fetched in a single SQL query instead of 1 parent query + N child queries.

### 2. Offset pagination vs. Keyset (Cursor) pagination?
`OFFSET` scans and discards `N` rows, getting slower as pages grow. **Keyset pagination** (`WHERE created_at < last_seen ORDER BY created_at DESC LIMIT 20`) uses an index and stays `O(log N)` regardless of page depth.

### 3. How do you prevent race conditions when two users book the last item?
Use **pessimistic locking** (`SELECT ... FOR UPDATE`) or **optimistic locking** (`@Version` column in JPA) combined with an idempotency key.

### 4. Why use a multi-stage Dockerfile?
It separates the build environment (JDK, Maven, Node) from the runtime environment (minimal JRE/Alpine), reducing image size and attack surface.

### 5. When should you use `useMemo` / `useCallback` in React?
Only when passing callbacks/objects to memoized children (`React.memo`) or when computing genuinely expensive derived data—overusing them adds memory overhead and complexity.