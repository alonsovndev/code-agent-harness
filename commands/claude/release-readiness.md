---
description: "Assess a proposed release against CI, artifact, deployment, and rollback gates without publishing or deploying."
argument-hint: "Release version/commit, target environment, deployed baseline, and optional evidence or paths"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules and its **release-assessment** output contract. Preserve this workflow's original arguments, approvals, and tool-specific mechanics; no cross-provider invocation is implied.

Run a **read-only release-readiness assessment**. Do not tag, merge, dispatch CI, deploy, or roll back.

Apply the `release-operations` skill and use the `release-engineer` subagent when available. Use `quality-gates`, `github-actions`, and `git-repo-flow` when relevant.

Arguments: $ARGUMENTS

1. Resolve target repo, version/commit, environment, deployed baseline, and relevant artifacts; mark unknown items TBD. Do not invent infrastructure details.
2. Inspect available local Git and workflow evidence first. Ask permission before contacting an external system, unless already explicitly authorized by the user.
3. Assess approvals and CI results for the **exact target commit**, artifact origin/integrity, compatibility of database and API changes, health checks, and permissions.
4. Prepare pre-deploy safeguards, sequential rollout, targeted smoke tests, rollback trigger, previous compatible artifact, and data-recovery considerations.
5. Return the skill's evidence table and GO / NO-GO / BLOCKED decision. A missing mandatory gate must be BLOCKED, not PASS.
6. Do not call `tag-release` or perform release actions. Keep approval and execution as separate user decisions.
