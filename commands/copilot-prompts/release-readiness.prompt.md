---
description: "Review release readiness, deployment safety, migration compatibility, and rollback evidence without releasing."
name: "Release Readiness"
argument-hint: "Provide version/commit, target repository and environment, deployed baseline, and optional CI or artifact evidence."
agent: "release-engineer"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules and its **release-assessment** output contract. Preserve this workflow's original arguments, approvals, and tool-specific mechanics; no cross-provider invocation is implied.
Use the `release-operations` skill and follow the read-only release readiness contract.

Arguments: $ARGUMENTS

- Ground the target in a real commit and identify deployed baseline; unknowns are TBD.
- Prefer local repository checks. Contact remote CI or release APIs only with explicit authorization.
- Check approvals, target CI, immutable artifacts, environment compatibility, migration safety, health and recovery steps.
- Provide evidence per gate and a GO / NO-GO / BLOCKED decision.
- No merges, tags, publishing, deployments, CI triggers, infrastructure applies, migrations, or rollbacks. Execution requires a separate user approval.
