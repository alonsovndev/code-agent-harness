---
name: setup-workspace
description: "Scaffold a project workspace folder holding sibling BE/FE/docs repos."
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Use this skill when the user invokes `$setup-workspace` or asks for this workflow. Apply any scope, options, and details supplied with the invocation.

Scaffold a project workspace folder holding sibling BE/FE/docs repos.

Use the `workspace-setup` skill.

Required behavior:

- Refuse to run with Code Agent Harness itself as the target workspace, regardless of its clone directory name.
- Discover the workspace's immediate subdirectories read-only first. A subdirectory with
  `.git` is a sub-repo; classify it FE/BE/Docs using the same heuristics as
  `ai-repo-setup` (package.json+react/vite, pyproject.toml/requirements.txt+fastapi,
  docs-heavy). Ask the user only when a sub-repo's role is ambiguous — never guess
  silently, and allow "Other" or "skip" per sub-repo.
- Never clone, `git init`, or otherwise create or modify a sub-repo — the user
  provisions BE/FE/docs repos themselves before running this command.
- Generate/update `AGENTS.md` and `CLAUDE.md` at the workspace root listing each detected
  sub-repo and its role/stack skill, noting each sub-repo keeps its own
  AGENTS.md/CLAUDE.md (generated separately via `$setup-ai` run inside it, not by
  this command). Each file has a generated region and a custom region delimited by
  `<!-- workspace-setup:custom:start -->` / `<!-- workspace-setup:custom:end -->`
  markers; preserve the custom region verbatim on re-run, and stop to ask before
  touching either file if it already exists without markers.
- Ensure `specs/` exists at the workspace root as the shared cross-repo planning folder
  (same `specs/.gitignore` convention as `spec-planning`), for plans written by
  `$start-work --plan`.
- Do not generate `.github/copilot-instructions.md` or any per-sub-repo file — this
  command only scaffolds the workspace root.
- Report detected sub-repos and their classification, any `TBD` items, any
  not-yet-a-repo subdirectories, and what was created/updated/left untouched.
