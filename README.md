# Senior Full-Stack & Backend Engineer Knowledge Base

A complete, self-contained, book-quality knowledge base taking you from **absolute basics to industry-standard Senior/Staff engineering**—covering **System Design**, **Java (8–21+)**, **Spring Ecosystem**, **Databases**, **DSA**, **Computer Fundamentals**, **API Security**, **DevOps/Cloud**, **Testing**, **AI/LLM Engineering**, and **Career Growth**.

---

## Suggested Study Order
1. **Computer Fundamentals** (`06-computer-fundamentals/`) — OS, Networking, Concurrency Theory
2. **Java & Spring Ecosystem** (`02-java/`, `03-spring-ecosystem/`) — Core Java $\rightarrow$ JVM $\rightarrow$ Spring Boot 3
3. **Databases** (`04-databases/`) — SQL/MVCC $\rightarrow$ Indexing $\rightarrow$ NoSQL $\rightarrow$ Vector DBs
4. **System Design** (`01-system-design/`) — Fundamentals $\rightarrow$ Building Blocks $\rightarrow$ Distributed Systems $\rightarrow$ Case Studies
5. **API Design, DevOps, Testing & AI** (`07-` through `10-`)
6. **DSA & Career Layer** (`05-`, `11-`)

---

## Full Navigable Index

### 1. System Design (`01-system-design/`)
- **Fundamentals:** [Scalability/Availability](./01-system-design/01-fundamentals/01-scalability-availability-reliability.md) | [Latency/Throughput](./01-system-design/01-fundamentals/02-latency-throughput-back-of-envelope.md) | [CAP/PACELC](./01-system-design/01-fundamentals/03-cap-pacelc-consistency-models.md) | [SLA/SLO/SLI](./01-system-design/01-fundamentals/04-sla-slo-sli-error-budgets.md)
- **Building Blocks:** [Load Balancers & DNS](./01-system-design/02-building-blocks/01-load-balancers-reverse-proxy-dns.md) | [CDN & API Gateway](./01-system-design/02-building-blocks/02-cdn-and-api-gateway.md) | [Caching & Redis](./01-system-design/02-building-blocks/03-caching-strategies-and-redis-internals.md) | [Sharding & Consistent Hashing](./01-system-design/02-building-blocks/04-databases-sharding-replication-consistent-hashing.md) | [Kafka & RabbitMQ](./01-system-design/02-building-blocks/05-message-queues-and-streaming-kafka-rabbitmq.md) | [S3 & Elasticsearch](./01-system-design/02-building-blocks/06-blob-storage-and-search-elasticsearch.md) | [Rate Limiting, Locks & IDs](./01-system-design/02-building-blocks/07-rate-limiting-distributed-locks-id-generation.md) | [Idempotency](./01-system-design/02-building-blocks/08-idempotency-and-unique-constraints.md)
- **Distributed Systems:** [Consensus/Raft/Paxos](./01-system-design/03-distributed-systems/01-consensus-raft-paxos-leader-election.md) | [Gossip & CRDTs](./01-system-design/03-distributed-systems/02-gossip-vector-clocks-crdts.md) | [2PC, Saga & Outbox](./01-system-design/03-distributed-systems/03-distributed-transactions-2pc-saga-outbox.md) | [Event Sourcing & CQRS](./01-system-design/03-distributed-systems/04-event-sourcing-and-cqrs.md) | [Resilience & Backpressure](./01-system-design/03-distributed-systems/05-delivery-semantics-backpressure-resilience.md)
- **Architecture Styles:** [Monolith vs Microservices](./01-system-design/04-architecture-styles/01-monolith-modular-monolith-microservices-soa.md) | [EDA, Serverless & Cells](./01-system-design/04-architecture-styles/02-event-driven-serverless-cell-based.md) | [Multi-Region & DR](./01-system-design/04-architecture-styles/03-multi-region-and-disaster-recovery.md)
- **Case Studies:** [URL Shortener](./01-system-design/05-case-studies/01-url-shortener.md) | [Twitter Feed](./01-system-design/05-case-studies/02-twitter-news-feed.md) | [WhatsApp](./01-system-design/05-case-studies/03-whatsapp-chat-system.md) | [YouTube/Netflix](./01-system-design/05-case-studies/04-youtube-netflix-video-streaming.md) | [Uber](./01-system-design/05-case-studies/05-uber-ride-matching.md) | [Dropbox](./01-system-design/05-case-studies/06-dropbox-cloud-storage.md) | [Payment System](./01-system-design/05-case-studies/07-payment-system.md) | [Notifications & Rate Limiter](./01-system-design/05-case-studies/08-notification-and-rate-limiter.md) | [Web Crawler & Typeahead](./01-system-design/05-case-studies/09-web-crawler-and-typeahead.md) | [Ticket Booking & Cache](./01-system-design/05-case-studies/10-ticket-booking-and-distributed-cache.md)
- **LLD & Cross-Cutting:** [SOLID & Design Patterns](./01-system-design/06-lld-and-cross-cutting/01-solid-design-patterns-uml-machine-coding.md) | [Observability, Security & FinOps](./01-system-design/06-lld-and-cross-cutting/02-observability-security-cost-optimization.md)

### 2. Java (`02-java/`)
[Fundamentals & Generics](./02-java/01-language-fundamentals-oop-generics.md) | [Collections Internals](./02-java/02-collections-internals-hashmap-concurrenthashmap.md) | [Streams, Records & Sealed](./02-java/03-streams-lambdas-optional-records-sealed.md) | [Exceptions, NIO & Modules](./02-java/04-exceptions-io-nio-modules.md) | [Concurrency & Executors](./02-java/05-concurrency-threads-executors-completablefuture.md) | [Virtual Threads & JMM](./02-java/06-locks-atomics-jmm-virtual-threads-structured-concurrency.md) | [JVM, GC & JFR](./02-java/07-jvm-internals-memory-gc-jit-jfr.md) | [Reflection & Build Tools](./02-java/08-reflection-annotations-serialization-build-tools.md) | [Testing & Testcontainers](./02-java/09-testing-junit5-mockito-testcontainers.md) | [Java 8 to Latest LTS](./02-java/10-java-8-to-latest-lts-and-upcoming-releases.md)

### 3. Spring Ecosystem (`03-spring-ecosystem/`)
[Spring Core & AOP](./03-spring-ecosystem/01-spring-core-ioc-di-aop-proxies.md) | [Boot Internals & Native](./03-spring-ecosystem/02-spring-boot-internals-autoconfig-actuator-native.md) | [MVC, REST & Validation](./03-spring-ecosystem/03-spring-mvc-rest-validation-exception-handling.md) | [WebFlux & Reactor](./03-spring-ecosystem/04-spring-webflux-reactive-reactor.md) | [Data JPA & Transactions](./03-spring-ecosystem/05-spring-data-jpa-hibernate-transactions.md) | [Spring Security & OAuth2](./03-spring-ecosystem/06-spring-security-jwt-oauth2-oidc.md) | [Spring Cloud & Resilience4j](./03-spring-ecosystem/07-spring-cloud-gateway-config-resilience4j.md) | [Messaging, Batch & Cache](./03-spring-ecosystem/08-messaging-batch-scheduling-caching.md) | [OTel & Spring AI](./03-spring-ecosystem/09-observability-micrometer-opentelemetry-spring-ai.md) | [Boot 2 -> 3 Migration](./03-spring-ecosystem/10-spring-boot-migration-and-roadmap.md)

### 4. Databases (`04-databases/`)
[SQL & MVCC](./04-databases/01-sql-internals-postgres-mysql-mvcc.md) | [Indexing & Query Plans](./04-databases/02-indexing-query-plans-partitioning-replication.md) | [NoSQL (Mongo/Cassandra/Dynamo)](./04-databases/03-nosql-mongodb-cassandra-dynamodb-redis.md) | [Vector DBs & Migrations](./04-databases/04-vector-databases-data-modeling-migrations.md)

### 5. Data Structures & Algorithms (`05-data-structures-and-algorithms/`)
[Arrays, Strings & Sliding Window](./05-data-structures-and-algorithms/01-arrays-strings-hashing-two-pointers.md) | [Trees, Graphs & Stacks](./05-data-structures-and-algorithms/02-linked-lists-stacks-queues-trees-graphs.md) | [Heaps, Tries, DP & Backtracking](./05-data-structures-and-algorithms/03-heaps-tries-dp-greedy-backtracking.md)

### 6. Computer Fundamentals (`06-computer-fundamentals/`)
[Operating Systems](./06-computer-fundamentals/01-operating-systems-processes-threads-memory.md) | [Networking (TCP/HTTP3/gRPC)](./06-computer-fundamentals/02-networking-tcp-http-tls-dns-websockets-grpc.md) | [Concurrency Theory & Compilers](./06-computer-fundamentals/03-concurrency-theory-and-compilers-basics.md)

### 7. API Design & Security (`07-api-design-and-security/`)
[REST, GraphQL & gRPC](./07-api-design-and-security/01-rest-graphql-grpc-versioning-pagination.md) | [OWASP Top 10 & Zero Trust](./07-api-design-and-security/02-owasp-top10-auth-secrets-zero-trust.md)

### 8. DevOps & Cloud (`08-devops-and-cloud/`)
[Linux, Git, Docker & K8s](./08-devops-and-cloud/01-linux-git-docker-kubernetes.md) | [CI/CD, Terraform & AWS](./08-devops-and-cloud/02-cicd-terraform-aws-core-services.md) | [SRE & Deployments](./08-devops-and-cloud/03-monitoring-logging-tracing-sre-deployments.md)

### 9. Testing & Code Quality (`09-testing-and-code-quality/`)
[Testing Pyramid & k6](./09-testing-and-code-quality/01-testing-pyramid-tdd-contract-performance.md) | [Clean Code & Reviews](./09-testing-and-code-quality/02-clean-code-refactoring-code-reviews.md)

### 10. Modern Additions (`10-modern-additions/`)
[AI, RAG, Agents & MCP](./10-modern-additions/01-ai-llm-rag-vector-search-agents-mcp.md) | [Event-Driven AI & Platform Eng](./10-modern-additions/02-event-driven-ai-and-platform-engineering.md)

### 11. Career Layer (`11-career-layer/`)
[Junior -> Senior -> Staff](./11-career-layer/01-engineering-levels-junior-senior-staff.md) | [Interview Prep & Resume](./11-career-layer/02-interview-prep-projects-and-resume-guide.md)
