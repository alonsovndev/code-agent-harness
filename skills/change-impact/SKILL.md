---
name: change-impact
description: "Use to map code and data blast radius before making a feature, API change, refactor, migration or hotfix, including affected files, consumers, tests and rollback considerations."
argument-hint: "Describe proposed change or provide paths, API or schema name."
user-invocable: true
---

# Change Impact Analysis

This skill is a **read-only pre-change** assessment. Start with local code, project instructions, README and architecture docs.

1. Trace direct call sites/importers, API contracts/clients, events/messages, persistence/schema, background workers, permissions, config, deploy scripts and tests only as relevant to the request.
2. Distinguish directly observed dependencies from hypothetical external consumers; never assert exhaustive coverage when downstream integrations are not visible.
3. Identify migration/backward-compatibility and security concerns, likely regressions, expected test seams, operational/rollback impact and effort.
4. Recommend narrowly scoped change options with concrete paths and validation plan. If speculative, label TBD.
5. No code changes, migrations, commits, network calls or deployment. Use `workflow-contracts` evidence statuses; proposed checks are NOT RUN.

Expected format: Change and assumptions; Affected areas (path/symbol/evidence); API/data/infra risks; Suggested strategy; Verification plan; Unknowns and next safe action.

Antigravity entry point: `/change-impact`. Other CLIs expose impact-analysis through their canonical command wrappers.
