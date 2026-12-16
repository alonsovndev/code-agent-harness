---
name: tag-release
description: "Check readiness and create the vX.Y.Z production tag from `main`."
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Use this skill when the user invokes `$tag-release` or asks for this workflow. Apply any scope, options, and details supplied with the invocation.

Check readiness and create the vX.Y.Z production tag from `main`.

Use the `git-repo-flow`, `gh-prs`, and `pr-review` skills.

Run read-only checks first. Verify the release commit is merged on `main`, release tag assumptions, approvals, unresolved threads, CI status, and validation evidence. Require explicit approval before creating the release tag, merging, or calling GitHub APIs. Never push the release tag yourself — create the tag locally and give the user the exact command to run (`git push <remote> vX.Y.Z`).
