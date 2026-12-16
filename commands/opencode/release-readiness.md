---
description: Assess a proposed release against CI, artifacts, deployment and rollback gates without executing changes.
agent: release-engineer
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules and its **release-assessment** output contract. Preserve this workflow's original arguments, approvals, and tool-specific mechanics; no cross-provider invocation is implied.

Usage: Release version/commit, environment, deployed baseline, and relevant artifacts or test evidence.

Arguments: $ARGUMENTS

Use the `release-operations` skill. This is an assessment-only workflow: no merge, tag creation or push, CI dispatch, deployment, database migration, or rollback.

Identify the immutable target commit, deployment environment and current baseline; mark unknowns TBD. Inspect local evidence and require explicit approval before any external lookup. Check target commit CI and approvals, artifact integrity, migration safety, health checks, and rollback feasibility. Distinguish application rollback from data recovery. Report gate evidence as PASS / FAIL / BLOCKED / N/A plus GO / NO-GO / BLOCKED decision. Do not imply the release has been deployed.
