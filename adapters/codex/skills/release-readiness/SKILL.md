---
name: release-readiness
description: "Assess release readiness, CI, immutable artifacts, migration safety, deployment, and rollback without publishing or deploying."
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules and its **release-assessment** output contract. Preserve this workflow's original arguments, approvals, and tool-specific mechanics; no cross-provider invocation is implied.

Use this skill for `$release-readiness` or when the user asks for release preflight analysis. Use the shared `release-operations` skill and the read-only `release-engineer` agent when available.

This is an evidence-only GO / NO-GO / BLOCKED check. Identify target commit, environment and deployed baseline, then assess tests, approvals, artifact integrity, migration compatibility, health checks, monitoring, backups and rollback. Mark unavailable evidence BLOCKED and unknown facts TBD. Do not merge, create/push tags, trigger workflows, deploy, run migrations or roll back. External lookups require separate authorization. Return the `release-operations` readiness report and proposed recovery plan; only execute release actions on a subsequent explicit request.
