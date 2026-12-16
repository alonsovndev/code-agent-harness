---
description: "Check readiness and create the vX.Y.Z production tag from main"
name: "Tag Release"
argument-hint: "Release version, target repo, and candidate branch details"
agent: "tech-lead"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.
Use the `git-repo-flow`, `gh-prs`, and `pr-review` skills to check release readiness.

Requirements:
- Run read-only checks first.
- Verify the release commit is merged on `main` and the release tag assumptions.
- Confirm main HEAD versus latest release tag for hotfixes.
- Check PR approvals, unresolved threads, CI status, and verification evidence when data is available.
- Require explicit approval before creating the release tag, merging, or calling GitHub APIs.
- Never push the release tag yourself — create the tag locally and give the user the exact command to run (`git push <remote> vX.Y.Z`).

Arguments: $ARGUMENTS
