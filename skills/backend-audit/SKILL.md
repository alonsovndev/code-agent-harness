---
name: backend-audit
description: "Evidence-based read-only review of an existing backend for architecture, API contracts, database, security, testing, performance, observability, reliability, delivery and maintainability."
argument-hint: "Repository, service, module or diff; optional --focus <area> or --first-party-only"
user-invocable: true
---
# Audit Backend

Apply the `workflow-contracts` and `community-capabilities` skills. This workflow assesses existing backends; it is always read-only, not a fix or release workflow.

## Scope and evidence

- Establish target, business context, deployment/runtime, consumers, stack, architecture, data stores, integrations and available evidence. Inspect repository instructions, manifests, entry points, representative business logic, tests, contracts, migrations, configuration, CI and operational docs relevant to the target. Do not assume all services expose HTTP or need a database.
- Default to all applicable areas. `--focus <area>` limits the assessment to one of: architecture, api, database, security, testing, performance, observability, reliability, delivery, maintainability. Reject unsupported values and list the supported choices. Accept a specific service, feature, module or diff; state exclusions. If no backend exists, suggest backend creation.
- Resolve requested capabilities and matching stack guidance by installed approved skills, with first-party fallback. Respect `--first-party-only`. Use `python-fastapi-ddd` or `java-spring-boot` only if the detected stack fits; otherwise use applicable project rules and the portable checklist.
- No file edits, branch creation, installations, commits, PRs, deployment, migrations, schema/data mutations or writes to any service. Inspect existing local or user-supplied evidence; never contact a database, live API, broker, cloud account or authenticated system or run active/load/security scans without separate explicit authorization and a confirmed safe scope. Do not run tests or tools that write artifacts or mutate state in audit mode. Redact sensitive values rather than reading secret files or displaying credentials.

## First-party baseline

Assess each selected and applicable area, independently of external skill availability. These are review criteria, not instructions to edit.

| Area | Review criteria and supporting guidance |
| --- | --- |
| **Architecture** | Feature boundaries, dependency direction, domain invariants, use cases, ports/adapters, composition root and ownership. Apply `clean-architecture-ddd` if relevant; prefer KISS/YAGNI and justify any distribution or abstraction. |
| **API** | Contract and consumer compatibility (REST, RPC, event or other protocol), request/response validation, status/error semantics, versioning, pagination, idempotency and documentation. Use `api-design` and `rest-api` for HTTP REST only. |
| **Database** | Schema constraints, migrations and data integrity, transaction scope, isolation, concurrency, N+1, bounded queries, indexes shaped to known access patterns, pooling and recovery. Use `database-design` and `relational-db-orm` for relational systems; never infer live query plans. |
| **Security** | Trust boundaries, authentication, resource/tenant authorization and deny-by-default permissions, injection, request validation, abuse limits, token/session handling, CORS/CSRF where appropriate, privacy and secrets hygiene, dependency risks. Apply `security-basics` and `secure-code-generation` with OWASP application/API risk guidance; never claim certification. |
| **Testing** | Domain/use-case behavior, negative cases, contract/integration and persistence tests, regression coverage, reliable fixtures, architecture guards and existing coverage gates. Apply `test-strategy` and `quality-gates`; inspect actual results if supplied. |
| **Performance** | Query shapes and N+1, unbounded work, resource limits, concurrency, blocking I/O, connection pooling, caching tradeoffs and workload assumptions. Distinguish measured latency/throughput/resource consumption from static hypotheses; no invented benchmarks. |
| **Observability** | Structured logs, correlation/request IDs, redaction of secrets/PII, actionable metrics, tracing, error reporting, health/readiness and alerting. Use `sentry-observability` when applicable; do not require any monitoring vendor. |
| **Reliability** | Transactions, failure isolation, timeouts, bounded retries/backoff, idempotency, duplicate delivery, ordering and consistency, graceful shutdown, recovery and degraded behavior. For events and queues assess contract evolution, outbox/inbox, dead-letter and replay when relevant; do not demand a broker. |
| **Delivery** | Validated environment-specific config, least privilege, reproducible build, CI quality gates, image/runtime policies, explicit safe migrations, smoke checks, rollback/recovery. Apply `container-runtime`, `github-actions`, `terraform` or `release-operations` guidance only for the relevant technology; no infrastructure changes. |
| **Maintainability** | Descriptive names, cohesive modules, unnecessary coupling/duplication/abstractions, dead code, dependency hygiene and accurate docs; apply `programming-principles` and `code-generation-style`. Preserve project conventions and distinguish preferences from defects. |

## Required output

- Scope, detected stack, inspection evidence and limitations.
- Capability usage report (used, first-party fallback, not applicable).
- Per-area 1–10 scores, with rubric: 1–3 critical gaps, 4–6 significant gaps, 7–8 adequate with improvements, 9–10 strong observed evidence. Mark inapplicable areas N/A and unassessed applicable areas NOT ASSESSED with a reason. Score only sufficiently evidenced areas; never invent missing data, uptime, coverage, vulnerabilities or performance metrics. If enough evidence exists, report the arithmetic mean of scored areas (one decimal), coverage of the assessment and confidence; otherwise withhold the overall score. Never average away a critical blocker.
- Findings ordered by severity and impact, with exact file/line or artifact evidence, consequence, proposed correction and confidence; separate confirmed defects from hypotheses and optional preferences.
- Prioritized improvement plan with acceptance criteria, suggested verification, dependencies and risk. Identify compatibility/security/recovery blockers independently of scores.
- Verification status and next action: suggest backend refinement or the appropriate start-work entry point for approved fixes; do not implement findings.
