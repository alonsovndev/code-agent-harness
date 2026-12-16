# Quality Gates

All changes must satisfy required gates. Conditional gates apply when their triggers are relevant.

## Required Gates (All Changes)

| Gate | Check | How to Verify |
|---|---|---|
| **Lint** | Code style and static analysis pass | `npm run lint`, `ruff check`, `eslint`, or project equivalent |
| **Format** | Code formatting matches project config | `npm run format`, `ruff format`, `prettier`, or project equivalent |
| **Type Check** | No type errors in touched files | `tsc --noEmit`, `pyright`, `mypy`, or project equivalent |
| **Tests** | Tests pass for touched areas | `npm test`, `pytest`, or project equivalent; or document why tests don't exist |
| **Build** | Project builds without errors | `npm run build`, `vite build`, or project equivalent |

If no test framework, lint config, or build script exists, state that explicitly and use the best available smoke test or manual verification.

## Conditional Gates (Trigger When Relevant)

| Trigger | Gate | Check |
|---|---|---|
| API request/response surface changes | **API Contract** | Request/response schemas match, status codes correct, error contract consistent |
| Auth, permissions, secrets, tokens, agent tool permissions, or trust-boundary changes | **Security** | `security-reviewer` assesses credible attack paths, least privilege, and missing security checks; no live scanning without approval |
| Database schema or query changes | **Migration Safety** | Migration is reversible, non-destructive or phased, indexes added concurrently if needed |
| Query or hot-path changes | **Performance** | No N+1 patterns, indexes fit queries, no unnecessary allocations or re-renders |
| New external service calls | **Resilience** | Timeouts configured, retries bounded, circuit breaker or fallback considered |
| Behavior changes with missing tests, regressions, or flaky checks | **Test Evidence** | `test-engineer` identifies observable cases, selects appropriate checks, and reports actual execution status |
| UI component changes | **Accessibility** | Interactive elements have accessible names, keyboard navigation works, color contrast sufficient |
| React Native native-module, navigation or offline storage changes | **Mobile Device & Sync** | Validate platform build prerequisites, safe areas/permissions, local data durability, reconnect/conflict behavior as applicable; mark untested devices blocked/not run |
| MCP tools, agent permissions or multi-project workers | **Agent Tool Boundaries** | Validate schemas, denied/malformed calls, project-scoped paths, prompt-injection handling and approval before external mutations |
| Production release, rollout, hotfix or migration | **Release Readiness** | `release-engineer` confirms immutable target, gate evidence, environment compatibility, recovery path and post-deploy smoke checks |

## Independent Verification

- `test-engineer` reviews test sufficiency and may implement regression tests only when asked. A proposed test is not a passing check; record executed commands and outcomes separately.
- `security-reviewer` performs read-only threat-focused assessment for triggered security surfaces. A documented review is not a substitute for required automated security checks.
- `release-engineer` evaluates deployment readiness separately from code-review and CI. Its GO/NO-GO/BLOCKED report is advisory, and GO is not permission to deploy or tag.
- `react-native` checks require distinct evidence for lint/tests, device runs, and Android/iOS builds. Offline sync checks apply only where the feature actually uses offline storage.
- `agent-systems` security boundaries must be enforced by the real executing tool/sandbox, not only by a model prompt; run focused denial tests before trusting new permissions.
- Keep `code-review` as the general post-change gate; delegate to specialists only when the trigger applies, preferably in a short serial handoff.
- A confirmed critical/blocking vulnerability, failing required test, or unverified mandatory gate prevents merge readiness. Mark unavailable checks `blocked` and explain the impact rather than relabeling them `skipped`.

## Cross-harness evidence reporting

When presenting checks through different coding assistants, use the `workflow-contracts` skill: **PASS** (observed success), **FAIL** (observed failure), **BLOCKED** (missing prerequisite), **SKIPPED** (not applicable, with reason), and **NOT RUN** (applicable, not attempted, with reason). These are *reporting labels*; the gate status values below remain authoritative for readiness. A required check marked BLOCKED or NOT RUN does not count as a passing gate.

## Clean Architecture Gates

When working with Clean Architecture / Hexagonal / DDD:

| Gate | Check |
|---|---|
| **Layer Placement** | Code is in the correct layer (domain, application, infrastructure, presentation) |
| **Dependency Direction** | No inner layer imports an outer layer; dependencies point inward |
| **Domain Purity** | Domain has no framework, ORM, HTTP, or infrastructure dependencies |
| **Use Case Design** | Each use case orchestrates one workflow via ports, not concrete adapters |
| **Composition Root** | Concrete wiring happens in one place; no hidden service locators |
| **Testability** | Domain and application logic can be tested without database, network, or framework startup |
| **DTO Boundaries** | External contracts don't leak ORM or domain internals unintentionally |

## Gate Status Values

- **pass**: Check ran and succeeded
- **fail**: Check ran and failed — must be fixed
- **skipped**: Check not applicable — reason documented
- **blocked**: Check cannot run — missing config, dependency, or environment

## Reporting

After each implementation step, report gate status:

```
## Quality Gates
- Lint: pass | fail | skipped (reason) | blocked (reason)
- Format: pass | fail | skipped (reason) | blocked (reason)
- Type Check: pass | fail | skipped (reason) | blocked (reason)
- Tests: pass | fail | skipped (reason) | blocked (reason)
- Build: pass | fail | skipped (reason) | blocked (reason)
- [Conditional gates as applicable]
```

A change is merge-ready only when all required gates are **pass** or **skipped** (with reason), and all triggered conditional gates are **pass** or **skipped** (with reason).
