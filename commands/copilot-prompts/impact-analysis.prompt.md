---
description: "Map potentially affected modules, contracts, data, infrastructure and tests before a code change."
name: "Impact Analysis"
argument-hint: "<requested change or affected path(s)>"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Use the `change-impact` skill and `workflow-contracts` reporting expectations.

## Intent
Assess the blast radius of a proposed feature, migration, refactor, bugfix or hotfix **before changing code**.

## Procedure
1. Read project rules, existing architecture docs and the `change-impact` skill; parse specific request and assumptions.
2. Trace call sites, imports, public interfaces, API consumers, event schemas, database models/migrations, caches, auth boundaries, configuration, deployment scripts and tests **only where relevant**. Avoid reading secrets.
3. Separate confirmed references discovered in the repository from potential external consumers (TBD). Quote precise paths/symbols; prefer direct call graphs where observable.
4. Identify compatibility risks, data migration/rollback concerns, side effects, operational impact, and scope-sensitive tests.
5. Compare safe change strategies and propose phased steps when needed. Remain **read-only:** do not modify code, schema, tests, branches or remote state.

## Required output
### Proposed change and assumptions
### Dependency and affected-area map
Explicit paths/interfaces and their impact.
### Risks and compatibility
Severity and observed evidence vs TBD external consumers.
### Recommended change strategy
Small safe phases and rollback considerations.
### Verification plan
Focused tests/quality gates with NOT RUN until actually executed.
### Open questions and next action.

Arguments: $ARGUMENTS
