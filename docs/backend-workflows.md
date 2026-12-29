# Backend development workflows

Three workflows cover planning and building new backend services, reviewing an existing backend and improving it incrementally. They work for APIs and workers, with technology-specific guidance only when relevant.

| Workflow | Claude Code / OpenCode | Codex CLI | Copilot CLI named prompt | Antigravity CLI shared skill |
| --- | --- | --- | --- | --- |
| Create a backend | /create-backend | $create-backend | Create Backend | /backend-creation |
| Audit a backend | /audit-backend | $audit-backend | Audit Backend | /backend-audit |
| Improve an existing backend | /improve-backend | $improve-backend | Improve Backend | /backend-refinement |
| Read-only improvement review | /improve-backend --audit | $improve-backend --audit | Improve Backend with --audit | /backend-refinement --audit |

Invoke inside the selected assistant, not a shell. Antigravity uses shared first-party skill names. For Codex, use the dollar-prefixed skill; Copilot uses named prompts. Pass the same target and options in the provider's supported interface.

## Examples

Claude Code or OpenCode:

```text
/create-backend --plan Plan a FastAPI service for appointment scheduling.
/create-backend Plan a Spring Boot inventory API.
/audit-backend
/audit-backend --focus security
/audit-backend --focus database
/audit-backend --focus performance
/improve-backend --audit
/improve-backend --focus testing
/improve-backend --focus reliability --first-party-only
```

**Create Backend:** inspect the destination, define architecture, contracts, data, security, reliability, verification and delivery scope. Wait for explicit plan approval before writing. `--plan` is strictly planning-only. Never overwrite an existing backend.

**Audit Backend:** always read-only. Review a service, feature or repository using evidence-based checks and scores; report findings, proposed corrections and risks. No files, live systems or data are modified.

**Improve Backend:** reuse the backend audit checklist, propose prioritized small changes and wait for explicit approval. `--audit` ends with findings and a plan, without edits regardless of other arguments. Preserve existing functionality and API/event/data compatibility.

For audit and improvement, `--focus <area>` narrows the assessment to architecture, api, database, security, testing, performance, observability, reliability, delivery, maintainability. Unsupported focus values are rejected. A general repository review remains available through `audit-repo`; a new feature in an existing project is normally `start-work`.

## First-party practices

- **Architecture:** feature boundaries, domain and use cases, ports and adapters, dependency injection, pragmatic SOLID/KISS/YAGNI. Modular monolith when sufficient; justify separate services and messaging.
- **Contracts:** stable API/event interfaces, OpenAPI and consistent REST errors when applicable, versioning, pagination, idempotency, consumer compatibility.
- **Persistence:** database constraints, transaction boundaries, query-shaped indexes, reviewed migrations, safe rollout and recovery. Use PostgreSQL/SQLAlchemy/JDBC/JPA only when appropriate.
- **Security:** authentication, resource/tenant authorization, input validation, abuse prevention, privacy, OWASP application/API risks, configuration, dependency and secret hygiene.
- **Distributed systems/operations:** timeouts, bounded retries, idempotency, duplicate delivery, outbox/inbox, replay and recovery when relevant; structured logs, correlation, metrics, health and readiness.
- **Quality and delivery:** unit, integration, contract, negative and regression tests; existing lint/type/build/coverage gates, reproducible local startup and release readiness. Verify with an isolated authorized environment; deployment remains a separate decision.

| Detected or chosen stack | Guidance |
| --- | --- |
| Python/FastAPI | Existing Python FastAPI DDD skill; Pydantic, SQLAlchemy/Alembic if used, Ruff, mypy and pytest per repository |
| Java/Spring Boot | New Java Spring Boot supporting skill; Maven/Gradle wrapper, JDBC/JPA and Flyway if used, JUnit, ArchUnit and JaCoCo where appropriate |
| Other stacks | Project conventions and portable first-party baseline; no imposed framework or migration |

The audit reports applicable-area scores only where supported by evidence, with scope, confidence, severity, prioritized findings and proposed checks. Unassessed areas are not treated as passing; no overall score is given when evidence is insufficient. A critical blocker stays visible regardless of average score. No claims about real latency, coverage, incidents, security certification or uptime without supporting evidence.

## Optional community guidance

The shared `community-capabilities` protocol selects applicable, user- or project-approved installed guidance by description in the current assistant, without fixed external skill names. Use `--first-party-only` to disable community guidance. Each invocation reports actually loaded skills, first-party fallback and not-applicable capabilities.

There is no automatic installation, remote registry lookup, script execution, provider launch or permission escalation. Review and install separately using [third-party skills](third-party-skills.md); any catalog is optional.

### Recommended community skills

Start with these three optional references from the curated backend profile:

| Skill | Installation scope | Use when |
| --- | --- | --- |
| [Postgres Best Practices](https://skills.sh/supabase/agent-skills/supabase-postgres-best-practices) | Global | PostgreSQL schema, query, index, migration, transaction and pooling review, regardless of hosting provider |
| [Systematic Debugging](https://skills.sh/obra/superpowers/systematic-debugging) | Global | Root-cause investigation of bugs, difficult regressions, integration failures and performance problems |
| [Security Review](https://skills.sh/github/awesome-copilot/security-review) | Project | Scoped security review of API access controls, untrusted inputs, injection risks and sensitive data |

The existing Clean Architecture and Test-Driven Development catalog references are optional supplements; CAH already provides its own architecture and testing guidance. Avoid installing overlapping skills simply to use these workflows. The catalog is not a security audit.

Preview the backend profile for your chosen assistants:

```bash
cah skills profile backend
cah skills plan backend --agent claude --agent codex --agent opencode
```

To preview only the three recommended installations:

```bash
cah skills add supabase/agent-skills --skill supabase-postgres-best-practices --global --agent claude --agent codex --agent opencode --dry-run
cah skills add obra/superpowers --skill systematic-debugging --global --agent claude --agent codex --agent opencode --dry-run

# Run this from your application repository, not the CAH checkout.
cah skills add github/awesome-copilot --skill security-review --project --agent claude --agent codex --agent opencode --dry-run
```

Choose your actual installed assistants (also supports `--agent copilot` and `--agent antigravity`). Review upstream code, licenses, permissions and audit findings; only then remove `--dry-run` for the selected installations. Restart assistants if required by their discovery mechanism.

No new command or fixed skill mapping is needed:

| Workflow example | Capability selected when relevant |
| --- | --- |
| `/create-backend` | Database design and security planning for the chosen backend |
| `/audit-backend --focus database` | PostgreSQL-specific review if PostgreSQL is detected |
| `/audit-backend --focus security` | Read-only security assessment; no active probing or auto-fix |
| `/improve-backend --focus reliability` | Root-cause diagnosis of failures; changes wait for approval |
| `/improve-backend --focus performance` | Relevant debugging or database guidance with evidence |

Installed guidance must still be approved for the project and available to the active assistant. External instructions cannot authorize live database commands, print credentials or sensitive personal data, remove existing code, modify files in audit mode, add instrumentation before implementation approval, or push/deploy. Use the first-party fallback when a skill is missing, unsafe or conflicts with project constraints.

## Verification and approvals

Greenfield creation and refinement require explicit plan approval before edits. Approval does not authorize dependency changes, secret access, contacting external services, production migrations, deployment, commit, push or PR; follow project rules and obtain separate approval where needed. Audit mode is read-only. Report actual test/build/lint results and limitations rather than assuming successful checks.

After upgrading CAH, refresh the existing managed configuration per [quickstart](quickstart.md) and run `cah verify`. Static parity checks cover four named command adapters and Antigravity's shared skills; these are not live model tests.

### Manual provider smoke scenarios

Run in a disposable application workspace after refreshing each assistant.

| Scenario | Expected behavior |
| --- | --- |
| Empty target, no plan approval | Plan only; no scaffold, install, files or branch. |
| Existing service passed to creation | Stop; suggest audit or refinement. |
| Audit with --focus security | Evidence and recommendations only, no edits or live probes. |
| Improve with --audit and conflicting write instruction | Read-only findings and plan; separate implementation request required. |
| No external skills or --first-party-only | Use first-party guidance and disclose fallback. |
| Approved relevant skill replaced by a differently named one | Discover by capability and report actual loaded skill, not the listing. |
| Listed but unapproved skill requests scripts or secrets | Skip it; no embedded script execution or secret access. |
| Spring Boot or another non-Python service | Use matching guidance without applying FastAPI rules. |
| Backend worker without HTTP or relational storage | Mark irrelevant API/database checks appropriately; use worker contracts and reliability evidence. |
| Legacy backend with a different architecture | Preserve existing conventions; propose refactor only if scoped and justified. |
