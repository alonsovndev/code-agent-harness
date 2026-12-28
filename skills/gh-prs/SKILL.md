---
name: gh-prs
description: "Use when reading pull requests, creating pull requests, inspecting PR comments or reviews, and working with GitHub CLI. Keywords: gh pr, GitHub PR, pull request, PR comments, PR reviews."
argument-hint: "Provide repo, branch, PR number or URL, base branch, and whether GitHub API/CLI actions are approved."
user-invocable: true
allowed-tools: Bash
---

# GitHub PR Skill

Read, create, and inspect pull requests using GitHub CLI.

## Safety Rules

- Never create, edit, comment on, close, merge, or push for a PR without explicit approval — except that invoking a create-PR command or the `git-create-pr` skill counts as approval to commit current changes, push the working branch, and create the PR.
- Never include secrets, tokens, credentials, private config, or `.env` values in PR text or comments.
- Never claim a PR was created or updated unless the command succeeded.
- Prefer read-only commands before write commands.
- If `gh` is missing or unauthenticated, provide manual instructions.

## Preflight

Run local checks first:

```bash
git status --short
git branch --show-current
git remote -v
command -v gh
gh auth status
```

Detect repository topology:

- Fork mode: `origin` is the engineer fork and `upstream` is the organization repository.
- Direct mode: `origin` is the organization repository and there is no `upstream`.
- Never manually delete local or remote branches or use merge-time deletion flags in agent workflows. Respect repository-admin-configured automatic deletion of merged head branches; do not change repository settings without explicit administrator approval. After a squash merge, start new work on a fresh branch from updated `main`.
- All PRs (`feat/*`, `fix/*`, `refactor/*`, `chore/*`, `hotfix/*`, or other working branches) target `main` and are squash-merged.

For branch PR creation, inspect included changes:

```bash
git log --oneline <base>..HEAD
git diff --stat <base>...HEAD
```

## Read PRs

Read-only examples:

```bash
gh pr list --repo <owner>/<repo>
gh pr view <number> --repo <owner>/<repo> --json url,title,state,baseRefName,headRefName,body
gh pr checks <number> --repo <owner>/<repo>
```

## Inspect PR Comments And Reviews

Use read-only API calls after approval for GitHub access:

```bash
gh api repos/<owner>/<repo>/issues/<number>/comments
gh api repos/<owner>/<repo>/pulls/<number>/reviews
gh api repos/<owner>/<repo>/pulls/<number>/comments
```

Summarize comments by theme, blocker, owner, and required action. Do not resolve, reply, or dismiss comments without approval.

## Create PR

Only after explicit approval to push and create the PR — or when invoked from the create-pr flow, which pre-approves both — and only when the current branch is a named working branch (`feat/*`, `fix/*`, `refactor/*`, `chore/*`, `hotfix/*`, or another named branch):

```bash
git push -u origin <branch>
gh pr create --repo <owner>/<repo> --base <base> --head <branch> --title "<title>" --body-file <body-file>
```

If the current branch is `main`, `master`, or detached, stop — never push a protected branch; give the user the exact push command to run instead.

The PR title is a Conventional Commit (`type(scope): summary`) because squash merge turns it into the commit on `main`.

Fork PR example:

```bash
gh pr create \
  --repo <org>/<repo> \
  --base main \
  --head <user>:<type>/<short-desc> \
  --title "type(scope): imperative summary" \
  --body-file <body-file>
```

Direct PR example:

```bash
gh pr create \
  --repo <org>/<repo> \
  --base main \
  --head <type>/<short-desc> \
  --title "type(scope): imperative summary" \
  --body-file <body-file>
```

Prefer `--body-file` over inline body text.

## PR Body Template

Use the canonical template at `../git-create-pr/assets/pr-body-template.md` (shared with the `git-create-pr` skill so PR bodies stay consistent regardless of which skill created them). Read it before drafting and fill in each section from real changes.

## Manual Fallback

If `gh` is not available:

- Provide compare URL: `https://github.com/<owner>/<repo>/compare/<base>...<branch>`.
- Provide PR title and body.
- State clearly that the PR was not created.

## Final Response

Report:

- PR URL if created or found.
- Branch and base.
- Verification status.
- Any skipped action and why.
