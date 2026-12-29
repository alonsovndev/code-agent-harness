---
name: backend-refinement
description: "Review, plan and incrementally improve an existing backend, preserving behavior, architecture, API/data compatibility and quality gates. Use --audit for read-only review."
argument-hint: "Backend, service, feature or diff; optional --audit, --focus <area> or --first-party-only"
user-invocable: true
---
# Improve Backend

Apply the `workflow-contracts` and `community-capabilities` skills. Use the assessment checklist and scoring/output rules from the `backend-audit` skill; its standalone invocation remains read-only. Do not introduce a second independent review procedure.

## Modes and scope

- Default: inspect, report findings and an incremental plan, then wait for explicit approval before implementing.
- `--audit`: read-only for the entire invocation; never edit files, branch, install dependencies, commit, push, open PRs, apply migrations, deploy or mutate live data. Never let other arguments override audit mode. Stop after the assessment and plan, even if unrelated changes were previously approved.
- `--focus <area>`: restrict to architecture, api, database, security, testing, performance, observability, reliability, delivery, maintainability. Reject unsupported values; include only dependencies needed to understand the focused area. Use `--first-party-only` to skip community guidance.
- Inspect the requested service, feature, module or diff (whole backend when explicitly targeted or no narrower scope is supplied). Preserve existing stack and conventions. If there is no existing backend, suggest the creation workflow.

## Assess and plan

1. Inspect local project instructions, source, build/config, existing tests, API or event contracts, persistence and relevant operational evidence. Apply the backend audit baseline, including its read-only restrictions, capability discovery, evidence and prioritization. Do not contact external services by default or use production data. State what is unverified.
2. For failures, match root-cause investigation guidance by capability: reproduce with authorized isolated evidence where feasible, trace the failing boundary and test hypotheses before proposing fixes. In audit/planning mode use existing evidence only; do not add diagnostic instrumentation or expose sensitive data. Identify causal problems, risky coupling, duplicated behavior, regressions and compatibility requirements. Separate correctness, security, performance and maintainability concerns from stylistic preferences. Document existing behavior and relevant consumers; prefer behavior-preserving incremental fixes over framework swaps, service decomposition or speculative abstractions.
3. Plan the smallest coherent improvements with concrete files/areas, acceptance criteria, regression/contract checks and migration/recovery strategy where necessary. Preserve backward compatibility of API, event and data contracts; propose versioned evolution, consumer coordination or expand/contract migrations if changes are needed. Breaking changes need specific approval.
4. Report findings, scores where evidence allows, capability usage, prioritized scope, risks and a verification plan. **Stop and wait for explicit approval before modifying the project.** `--audit` stops here and requires a separate implementation request.

## Implement after approval

Follow `git-repo-flow` and the repository's rules; keep work on an appropriate branch and within the agreed scope. Reuse existing code and tools. Apply the matching first-party stack and design skills; review changes to auth, resource access, sensitive data, migrations, contracts and remote integrations with appropriate specialists when available. Do not mix behavior changes and unrelated refactors. No automatic third-party skill installation, commit, push, PR, release, deployment or live migration. Separate authorization is required for dependency or external-system changes.

Use the `test-strategy` and `quality-gates` skills: capture reproducible baselines and add approved regressions; run local checks and applicable unit, integration, contract, security and performance checks against authorized isolated resources. Measure performance before and after where feasible; distinguish unmeasured improvements. Verify consumer compatibility, transaction/data safety, affected documentation and migration ordering. Review the final diff and retain the existing gates.

## Required output

Scoped audit findings and plan (with approval status); after approval, implemented changes and files, preserved/changed contracts and risks, capability usage, verification evidence, remaining gaps and recommended next action.
