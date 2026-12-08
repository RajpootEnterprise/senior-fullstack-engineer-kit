# Spring Security: JWT, OAuth2, OIDC, and Method Security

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
**Spring Security** secures endpoints using a chain of Servlet Filters (`SecurityFilterChain`), supporting **Stateless JWTs**, **OAuth2 / OIDC** (Keycloak, Auth0, Google), and **`@PreAuthorize`** method security.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [05. Spring Data JPA](./05-spring-data-jpa-hibernate-transactions.md).
- **Next:** [07. Spring Cloud: Gateway, Config & Resilience4j](./07-spring-cloud-gateway-config-resilience4j.md).

## 3. Core Concepts Explained from Zero
- **Authentication vs. Authorization:** Who are you? vs. What are you allowed to do?
- **JWT (JSON Web Token):** `Header.Payload.Signature`—stateless, signed token verified without a DB lookup.
- **OAuth2 + OIDC:** OAuth2 delegates authorization (Access Token); OIDC adds identity (`id_token`).

## 4. Deep Dive: Internals & Under the Hood
- `DelegatingFilterProxy` $\rightarrow$ `FilterChainProxy` $\rightarrow$ `SecurityFilterChain` $\rightarrow$ `AuthenticationManager` $\rightarrow$ `SecurityContextHolder` (stores `Authentication` for the current request).

## 5. Code Examples
```java
@Configuration
@EnableMethodSecurity
public class SecurityConfig {
    @Bean
    SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        return http
                .csrf(csrf -> csrf.disable())
                .sessionManagement(sm -> sm.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers("/actuator/health", "/public/**").permitAll()
                        .anyRequest().authenticated())
                .oauth2ResourceServer(oauth2 -> oauth2.jwt(Customizer.withDefaults()))
                .build();
    }
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Req[HTTP + Bearer JWT] --> Filter[BearerTokenAuthenticationFilter]
    Filter -->|Verify Signature via JWKS| Auth[SecurityContextHolder]
    Auth --> Ctrl[@PreAuthorize Controller]
```

## 7. Real-World Usage
- **OAuth2 Resource Server:** Microservices validate JWTs locally using the Identity Provider's public **JWKS** endpoint.

## 8. Market Standard & Best Practices
1. Never store passwords in plain text—use **BCrypt** or **Argon2**.
2. Keep JWT access tokens short-lived (`5–15 min`) and use **HttpOnly, Secure** cookies for refresh tokens.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Putting sensitive data (SSN, passwords) inside JWT payloads (JWTs are Base64-encoded, **not** encrypted!).

## 10. Performance, Security, and Scalability Considerations
- Cache JWKS public keys so every request doesn't call the Identity Provider.

## 11. Comparison with Alternatives
| Auth | State | Revocation |
| :--- | :--- | :--- |
| **Session Cookie** | Stateful (Redis) | Instant |
| **JWT** | Stateless | Needs short TTL / denylist |

## 12. What's New & Upcoming
- Spring Security 6+ uses lambda DSL (`csrf(csrf -> csrf.disable())`) and removed `WebSecurityConfigurerAdapter`.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Is a JWT encrypted?* — No, it is signed (JWS) and Base64Url-encoded; anyone can decode the payload.
2. **Intermediate:** *How do you revoke a compromised JWT?* — Short TTL (5–15 min) + Redis denylist for revoked `jti`s.
3. **Advanced:** *How does `SecurityContextHolder` work with Virtual Threads?* — Uses `ThreadLocal` by default; Spring Security 6+ propagates it across async/virtual thread boundaries via `DelegatingSecurityContextExecutor`.

## 14. Hands-On Exercises & Mini Projects
1. Secure a Spring Boot API with `@PreAuthorize("hasRole('ADMIN')")` and a JWT Resource Server.

## 15. Cheat Sheet
- `SecurityFilterChain` + `STATELESS` + `oauth2ResourceServer().jwt()` + `@EnableMethodSecurity`.

## 16. References
- Spring Security 6 Reference Documentation
