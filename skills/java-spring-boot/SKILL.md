---
name: java-spring-boot
description: "First-party backend guidance for Java/Spring Boot services, explicit dependency wiring, REST, JDBC/JPA, Flyway, Maven, JUnit, ArchUnit and JaCoCo. Apply only to an appropriate supported Java stack."
user-invocable: false
---
# Java and Spring Boot

This is supporting guidance for Java projects, not a separate named workflow. Use the `clean-architecture-ddd`, `api-design`, `relational-db-orm` and `test-strategy` skills where applicable. Read project instructions, build manifests, source layout, runtime profiles and tests before prescribing a change.

- **Toolchain:** use the repository's supported JDK and Spring Boot versions, build wrapper (Maven or Gradle), dependency management and local/CI toolchain. For greenfield Java, prefer a supported LTS JDK compatible with the chosen framework, Maven Wrapper, explicit dependency management and consistent CI; do not impose version changes or a different build tool on existing code.
- **Architecture:** in feature-oriented Clean Architecture, keep domain and application code independent of Spring, HTTP, ORM and infrastructure. Use focused command/result types and constructor-injected ports; construct concrete adapters in a composition root. Thin controllers translate transport DTOs and delegate to use cases. Use JPA/JDBC adapters only where they protect a meaningful boundary; do not impose DDD on unrelated simple or legacy projects.
- **Contracts:** follow the established API versioning, naming, validators, pagination, security and response/error shape. For a new HTTP contract, consider RFC 9457 problem details and OpenAPI. Map application/domain failures to HTTP centrally and protect against internal information leakage. Review consumer compatibility.
- **Persistence:** choose JDBC or JPA/Hibernate based on the existing architecture and workload. Protect invariants in code and schema, keep transaction ownership explicit, consider lazy loading/N+1 and connection lifecycle. Use the existing migration system (e.g. Flyway); review migrations and recovery before rollout, not auto-schema changes at production startup. Use disposable isolated databases for authorized integration tests.
- **Configuration and operations:** validate typed settings/profile configuration; prefer external secret injection, avoid logging values; secure non-public routes and restrict API docs/management endpoints by deployment needs. Provide distinct liveness/readiness checks, correlated structured logs and bounded network calls; do not assume a particular cloud or observability vendor. Apply outbox/consumer idempotency only when messaging is used.
- **Verification:** prefer repository quality commands and tests. For a new Maven service, consider JUnit, AssertJ/Mockito where useful, ArchUnit for architecture checks, Checkstyle/Spotless and JaCoCo. Preserve existing coverage requirements and test integration via the real supported database when needed. Maven `./mvnw verify` (Windows `mvnw.cmd verify`) or documented repository CI command should match CI gates; use the Gradle equivalent if that is the established build.

Do not install dependencies, apply migrations, run external integrations or change deployment settings without the required approval. Report what was verified and any runtime gap.
