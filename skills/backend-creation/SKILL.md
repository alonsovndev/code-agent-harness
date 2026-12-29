---
name: backend-creation
description: "Plan and build a new backend service, API or worker with stack-appropriate architecture, security, persistence, reliability, tests and delivery after explicit plan approval."
argument-hint: "Backend purpose, consumers, requirements, target directory and stack; optional --plan or --first-party-only"
user-invocable: true
---
# Create Backend

Apply the `workflow-contracts`, `spec-planning`, and `community-capabilities` skills. Use this for a greenfield API, service or worker, or an independently scoped new backend in a larger workspace.

## Plan before writing

- Inspect the destination, project instructions, branch, existing manifests, architecture decisions, local templates and related consumers without editing. If the request would overwrite an existing backend, stop and suggest the backend refinement or audit workflow. Clarify missing requirements, including what is explicitly out of scope.
- Identify business capabilities, domain rules, consumer contracts, trust boundaries, data ownership and retention, integrations, expected workload, and deployment constraints. Record unknowns as TBD rather than inventing service-level objectives or infrastructure.
- Prefer the simplest architecture that satisfies the requirements (often a modular monolith). Choose the stack based on team skills, ecosystem, runtime, operations and cost; preserve the user's preferences. Python/FastAPI and Java/Spring Boot are supported first-party paths, not requirements. Apply `python-fastapi-ddd` or `java-spring-boot` only for the matching stack. Reuse an approved local template when appropriate; cloning a remote template or adding dependencies requires authorization.
- Resolve applicable architecture, api, database, security, testing, performance, observability, reliability, delivery, maintainability and stack capabilities. Support `--first-party-only`; use the first-party checklist below and the baseline in `backend-audit` for applicable areas even if no community guidance is available.
- Plan the contract and core domain/use cases before implementation. For HTTP REST, apply `api-design` and `rest-api`; define versioning, validation, pagination, consistent errors (e.g. RFC 9457 for a new compatible API), auth and OpenAPI. For other protocols, document their corresponding contracts instead.
- Select persistence only if needed. When relational data fits, apply `database-design` and `relational-db-orm`: constraints, transaction boundaries, query-shaped indexes, versioned migrations and recovery. Use PostgreSQL where justified, not as an automatic dependency.
- Plan typed validated configuration, least-privilege access, sensitive-data redaction, defense against abuse, request correlation, liveness/readiness, bounded retries/timeouts, and operational failure handling as applicable. For remote or asynchronous boundaries, define ownership, delivery and ordering semantics, idempotency, dead-letter/replay and transactional outbox only where needed; do not introduce a broker or microservices by default.
- Plan feature slices with unit, integration, contract and negative/security tests; use the project's quality gates, reproducible local startup, explicit migration execution, CI and the smallest suitable deployment profile. Plan safe rollout and rollback; no real deployment is implied.
- Present scope, stack and architecture rationale, contracts, data and security plan, phased implementation, acceptance criteria, capability usage and expected verification. **Stop for explicit approval before writing files, scaffolding, installing dependencies or creating a branch.** With `--plan`, stop after the plan regardless of approval; continue only via a new implementation request.

## Implement after approval

Follow repository rules and the `git-repo-flow` skill where applicable. Implement the approved scope in thin vertical slices, using existing libraries and conventions. Keep the domain independent of frameworks and infrastructure when the chosen architecture requires it, and keep transport handling and dependency wiring separate from business rules. No automatic third-party skill installation, commit, push, PR, release, deployment or live migration. Approval of a plan does not separately authorize external services, dependency changes, secret access or production operations.

Apply the `test-strategy` and `quality-gates` skills. Run the actual repository lint, format check, type check/compile, unit and applicable integration/contract tests, build and local smoke checks. Use only authorized isolated test resources; do not run against production. Review code, contract changes and documentation after implementation. Report missing checks without weakening gates.

## Required output

Scope, stack and architecture decisions, contracts and data/security considerations, plan or implementation outcome, approval status, actual capability usage, changed files (if any), evidence-backed verification, risks and next action.
