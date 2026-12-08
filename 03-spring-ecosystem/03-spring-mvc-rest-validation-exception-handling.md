# Spring MVC, REST API Design, Validation, and Exception Handling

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
**Spring MVC** handles HTTP requests via the `DispatcherServlet` front-controller. Clean REST APIs combine **Jakarta Bean Validation (`@Valid`)**, **DTOs (`record`s)**, and centralized **`@RestControllerAdvice`** returning RFC 9457 `ProblemDetail` responses.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02. Spring Boot Internals](./02-spring-boot-internals-autoconfig-actuator-native.md).
- **Next:** [04. Spring WebFlux & Reactive](./04-spring-webflux-reactive-reactor.md).

## 3. Core Concepts Explained from Zero
- **DispatcherServlet:** Routes requests through `HandlerMapping` $\rightarrow$ `HandlerAdapter` $\rightarrow$ `@RestController` $\rightarrow$ `HttpMessageConverter` (Jackson JSON).
- **Validation:** `@NotBlank`, `@Email`, `@Min`, `@Valid` on `@RequestBody`.

## 4. Deep Dive: Internals & Under the Hood
- **RFC 9457 `ProblemDetail` (Spring 6 / Boot 3+):** Standardized JSON error format (`type`, `title`, `status`, `detail`, `instance`).

## 5. Code Examples
```java
@RestControllerAdvice
public class GlobalExceptionHandler {
    @ExceptionHandler(IllegalArgumentException.class)
    public ProblemDetail handleBadRequest(IllegalArgumentException ex) {
        return ProblemDetail.forStatusAndDetail(HttpStatus.BAD_REQUEST, ex.getMessage());
    }
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Req[HTTP Request] --> DS[DispatcherServlet]
    DS --> Filter[Security/Logging Filters]
    Filter --> Ctrl[@RestController + @Valid]
    Ctrl -->|Exception| Advice[@RestControllerAdvice -> ProblemDetail]
```

## 7. Real-World Usage
- Standard REST APIs across enterprise Java backends.

## 8. Market Standard & Best Practices
1. Never expose JPA `@Entity` classes directly in `@RestController`—always map to `record` DTOs.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Returning `200 OK` with `{"error": "..."}` instead of proper `4xx`/`5xx` HTTP status codes.

## 10. Performance, Security, and Scalability Considerations
- Always paginate list endpoints (`Pageable` or cursor pagination).

## 11. Comparison with Alternatives
| Component | Runs When |
| :--- | :--- |
| **Servlet `Filter`** | Before `DispatcherServlet` |
| **`HandlerInterceptor`** | Before/after Controller |
| **`@RestControllerAdvice`** | On Controller exceptions |

## 12. What's New & Upcoming
- `RestClient` (Spring 6.1+) replaces legacy `RestTemplate` with a modern fluent synchronous API.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *`@Controller` vs `@RestController`?* — `@RestController` = `@Controller` + `@ResponseBody`.
2. **Intermediate:** *Filter vs HandlerInterceptor?* — Filter is Servlet-level (outside Spring MVC); Interceptor is Spring MVC-level (has access to `HandlerMethod`).
3. **Advanced:** *Why use `ProblemDetail`?* — Standardized, machine-readable error responses (RFC 9457).

## 14. Hands-On Exercises & Mini Projects
1. Build a `POST /users` endpoint with `@Valid` and a `@RestControllerAdvice` returning `ProblemDetail`.

## 15. Cheat Sheet
- `DispatcherServlet` + `record` DTOs + `@Valid` + `@RestControllerAdvice` (`ProblemDetail`).

## 16. References
- Spring Web MVC Docs | RFC 9457
