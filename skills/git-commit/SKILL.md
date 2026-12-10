---
name: git-commit
description: 'Execute git commit with conventional commit message analysis, intelligent staging, and message generation. Use when user asks to commit changes, create a git commit, or mentions "/commit". Supports: (1) Auto-detecting type and scope from changes, (2) Generating conventional commit messages from diff, (3) Interactive commit with optional type/scope/description overrides, (4) Intelligent file staging for logical grouping'
license: MIT
allowed-tools: Bash
---

# Git Commit with Conventional Commits

## Overview

Create standardized, semantic git commits using the Conventional Commits specification. Analyze the actual diff to determine appropriate type, scope, and message.

Invoking a create-PR command or skill counts as an explicit request to commit the current changes, including splitting them into logical commits. All other commit safety rules still apply — never commit on a protected branch, never stage secrets.

## Conventional Commit Format

```
<type>[optional scope]: <description>

[optional body]

[optional footer(s)]
```

The commit subject MUST match this format. Do not create commits with generic subjects such as `Add changes`, `Update files`, or `Initial setup`.

## Commit Types

| Type       | Purpose                        |
| ---------- | ------------------------------ |
| `feat`     | New feature                    |
| `fix`      | Bug fix                        |
| `docs`     | Documentation only             |
| `style`    | Formatting/style (no logic)    |
| `refactor` | Code refactor (no feature/fix) |
| `perf`     | Performance improvement        |
| `test`     | Add/update tests               |
| `build`    | Build system/dependencies      |
| `ci`       | CI/config changes              |
| `chore`    | Maintenance/misc               |
| `revert`   | Revert commit                  |

## Breaking Changes

```
# Exclamation mark after type/scope
feat!: remove deprecated endpoint

# BREAKING CHANGE footer
feat: allow config to extend other configs

BREAKING CHANGE: `extends` key behavior changed
```

## Workflow

### 0. Check Current Branch

```bash
git branch --show-current
```

If the command fails or returns an empty branch name (detached HEAD), `main`, or `master`, stop before staging. Do not change the index or working tree. Tell the user to create or switch to a named working branch (see the `git-repo-flow` skill or `/start-work`). Any other named branch is allowed.

### 1. Analyze Diff

```bash
# If files are staged, use staged diff
git diff --staged

# If nothing staged, use working tree diff
git diff

# Also check status
git status --porcelain
```

### 2. Stage Files (if needed)

If nothing is staged or you want to group changes differently:

```bash
# Stage specific files
git add path/to/file1 path/to/file2

# Stage by pattern
git add *.test.*
git add src/components/*

# Interactive staging
git add -p
```

**Never commit secrets** (.env, credentials.json, private keys).

### 3. Generate Commit Message

Analyze the diff to determine:

- **Type**: What kind of change is this?
- **Scope**: What area/module is affected?
- **Description**: One-line summary of what changed (present tense, imperative mood, <72 chars)

Before committing, validate that the final subject starts with an allowed type and optional scope:

```bash
# Valid examples
feat(harness): add portable coding-agent configuration
fix(api): handle missing user id
docs: update README
```

If the subject does not include a Conventional Commit type, stop and rewrite it before running `git commit`. Never add AI or tool co-author trailers or signatures (e.g., `Co-authored-by: ...`) to commit subjects, bodies, or footers.

### 4. Execute Commit

Recheck the current branch immediately before `git commit`; stop if the check fails or the branch is empty, `main`, or `master`.

```bash
# Single line
git commit -m "<type>[scope]: <description>"

# Multi-line with body/footer
git commit -m "$(cat <<'EOF'
<type>[scope]: <description>

<optional body>

<optional footer>
EOF
)"
```

## Best Practices

- One logical change per commit
- Present tense: "add" not "added"
- Imperative mood: "fix bug" not "fixes bug"
- Reference issues: `Closes #123`, `Refs #456`
- Keep description under 72 characters
- Never add AI or tool co-author trailers or attribution footers (e.g. `Co-authored-by: Claude <...>`, `Co-authored-by: Copilot <...>`, `Co-authored-by: Cursor <...>`, `Co-authored-by: OpenCode <...>`, `Co-authored-by: Gemini <...>`)

## Fork Workflow Examples

Use scopes that match the service or layer when helpful:

```bash
feat(store): add publication-outcomes POST endpoint
fix(publisher): handle Recyda 429 with backoff
chore(ci): add Vela architecture guard
docs: add fork setup steps
```

## Git Safety Protocol

- NEVER stage or commit on `main`, `master`, or a detached HEAD
- NEVER push commits on `main`, `master`, or a detached HEAD — not even with explicit approval. Push only from a named working branch (`feature/*`, `fix/*`, `hotfix/*`, `chore/*`, or another named branch) when the user explicitly asks; if a protected branch needs a push, give the user the exact command to run
- NEVER update git config
- NEVER run destructive commands (--force, hard reset) without explicit request
- NEVER skip hooks (--no-verify) unless user asks
- NEVER force push to main/master
- NEVER add AI or tool co-author trailers or signatures (e.g., `Co-authored-by: ...`)
- If commit fails due to hooks, fix and create NEW commit (don't amend)
