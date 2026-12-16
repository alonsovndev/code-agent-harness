---
name: create-pr
description: "Prepare or create a pull request from a working branch into `main` using the GitHub workflow."
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules and its **pr-readiness** output contract. Preserve this workflow's original arguments, approvals, and tool-specific mechanics; no cross-provider invocation is implied.

Use this skill when the user invokes `$create-pr` or asks for this workflow. Apply any scope, options, and details supplied with the invocation.

Prepare or create a pull request from a working branch into `main` using the GitHub workflow.

Use the `git-create-pr`, `gh-prs`, and `git-repo-flow` skills.

Run read-only preflight first. Choose the PR target from detected topology: fork mode targets `upstream`, direct mode targets `origin`. Target `main` for every working branch (`feat/*`, `fix/*`, `refactor/*`, `chore/*`, `hotfix/*`, or other working branches). Run the independent read-only preflight commands (status, branch, remotes, log, `gh auth status`, existing-PR check) as one parallel batch. Inspect staged, unstaged, and untracked changes. The invocation itself pre-approves committing, pushing, and PR creation — do not ask for approval again inside this flow. If changes are pending, commit them first: split them into logical Conventional Commits per the `git-commit` skill, split silently, and stop to ask only if changes cannot be grouped confidently or secrets are detected — never stage secrets. If the working tree is clean, continue without creating a commit. After committing, derive the PR title and body from the complete branch changes; the title must be a Conventional Commit (`type(scope): summary`, scope optional) because it becomes the squash commit, and a single commit uses its subject. Push the working branch and create the PR, unless an existing PR is found; follow the skill's existing-PR flow rather than create a duplicate. Refuse to start on `main`, `master`, or a detached HEAD; tell the user to run `$start-work` first. Push only from a named working branch (`feat/*`, `fix/*`, `refactor/*`, `chore/*`, `hotfix/*`, or another named branch) — never push a protected branch. Retain local and remote branches; branch deletion is manual and user-only. Still gated: force-push, PR edits, comments, and merges require explicit approval. Report the result: PR created or not (never claim success unless the command succeeded), PR URL, title, base ← head, verification status, and a one-line change summary; list commit subjects only when there is more than one commit.
