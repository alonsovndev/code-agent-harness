---
name: git-commit
description: "Use when preparing a deliberate Git commit on a working branch. Covers review of pending changes, selective staging, message quality, and safe execution."
argument-hint: "Optional scope or paths to include in this commit."
user-invocable: true
---
# Commit a Reviewed Change

Use the repository's Git conventions. A commit is complete when the recorded snapshot matches the requested work.

## Preconditions

1. Identify the active branch with git branch --show-current. Do not commit on main, master, or detached HEAD.
2. Inspect git status --short and compare both staged and unstaged changes.
3. Check for unrelated local edits, unintended deletions, generated files, and sensitive configuration.
4. If the change set is ambiguous, describe the file selection before staging.

## Prepare the snapshot

- Stage only paths relevant to the request. Prefer explicit file paths or interactive staging.
- Review git diff --cached --stat and git diff --cached before creating the commit.
- Never stage passwords, tokens, provider credentials, or environment files.
- Leave unrelated user changes in place. Do not reset or discard them.
- Respect existing hooks and repository checks.

## Message

Use Conventional Commits by default; follow explicit repository-specific conventions when they differ. Inspect recent commits and any commitlint configuration.

```text
type(scope): imperative summary
```

Scope is optional. Choose the type by the actual change, not the branch prefix:

| Type | Meaning | Example |
|------|---------|---------|
| feat | New capability | `feat(cli): add validation command` |
| fix | Correct a defect | `fix(auth): reject expired tokens` |
| refactor | Restructure without changing behavior | `refactor(parser): extract token reader` |
| chore | Routine maintenance | `chore: update editor settings` |
| docs | Documentation | `docs: explain local setup` |
| test | Add or improve tests | `test(api): cover missing fields` |
| perf | Performance improvement | `perf(search): reduce duplicate queries` |
| style | Formatting without semantic changes | `style: normalize indentation` |
| build | Build system or build dependencies | `build: update packaging configuration` |
| ci | Continuous integration | `ci: add smoke test job` |
| revert | Revert a previous change | `revert: undo validation change` |

- Use lowercase type, a meaningful scope if helpful, an imperative verb, and a concise subject without a trailing period. Aim for about 50–72 characters; respect project lint limits.
- Keep one logical change per commit. Separate independent changes when safe; never include unrelated staged work.
- Add a body after a blank line when the motivation or trade-off needs explanation. Put issue references in the body or footer (for example `Refs: #42`).
- Mark breaking changes with `!` before the colon or a `BREAKING CHANGE:` footer; explain the compatibility impact and migration when useful.
- A `hotfix/` branch normally uses a `fix` commit; do not use `hotfix` as the default commit type.
- Do not add AI/tool attribution trailers. Preserve required human sign-off or project-mandated trailers.

Reference: [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/).

## Execute

Check the branch again immediately before running git commit. On failure, explain the error and address the underlying problem without rewriting past commits unless instructed.

Report the new SHA and subject, plus any changes still uncommitted. A commit request is not a request to push. Never force-push a protected branch or rewrite another contributor's work.

Follow the repository's policies on attribution and commit trailers.
