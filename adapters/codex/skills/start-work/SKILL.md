---
name: start-work
description: "Start new work from pasted context or a card id: size it, plan large work in specs/ for approval, then branch, implement, commit, and suggest /create-pr."
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules and its **work-completion** output contract. Preserve this workflow's original arguments, approvals, and tool-specific mechanics; no cross-provider invocation is implied.

Use this skill when the user invokes `$start-work` or asks for this workflow. Apply any scope, options, and details supplied with the invocation.

Start new work from pasted context or a card id: size it, plan large work in specs/ for approval, then branch, implement, commit, and suggest /create-pr.

Use the `spec-planning` skill for planning, the `git-repo-flow` skill to create the branch, and the `git-commit` skill for commits.

## 1. Understand the work

- Add `--plan` (for example `$start-work --plan <context>`) to stop after writing the spec, with no branch or code changes. Use it for planning only, including cross-repo plans from a workspace root.
- The arguments hold either pasted context (a description, acceptance criteria, a bug report) or a card or ticket id (for example `#123`, `PROJ-42`, a Linear or Jira key, or an issue URL).
- For an id, fetch the card with whatever is available: `gh issue view <n>` for a GitHub issue, or a connected tracker tool. If nothing can read it, ask the user to paste the card's contents. Never guess what a card says.
- If the arguments are empty, ask what has to be done.
- Run read-only preflight: status, current branch, remotes, recent log. Skim `README.md`, `AGENTS.md`, or `CLAUDE.md` and the code the work touches.
- If something that would change scope or acceptance criteria is unclear, ask at most 3 questions before going on. Large work gets a fuller round in step 3.

## 2. Classify and size it

- Pick the branch type following `git-repo-flow`: `feat` (new capability), `fix` (bug), `refactor` (behavior-preserving restructure), `chore` (maintenance), `docs`, `test`, `perf`, `style`, `build`, `ci`, `revert`, or `hotfix` (urgent production fix). Respect explicit project conventions and explain your choice in one line.
- Treat the work as **large** when any of these hold: it touches several modules or layers, changes a public API, schema, or data migration, needs more than one PR to land safely, or has open design choices. Otherwise it is **small**.

## 3. Plan large work before coding

- For large work, say so, explain why in one or two lines, and suggest writing a plan. Wait for the user to agree; if they decline, go on to step 4 with a short inline plan instead. With `--plan`, skip the suggestion and plan regardless of size.
- Refine first (the `spec-planning` skill's Step 1): ask at most 5 targeted questions that would change scope, constraints, or acceptance criteria, skipping anything already answered, then recap the Refined Requirement (objective, scope in and out, constraints, non-functional requirements, assumptions marked `TBD`, acceptance criteria, open risks).
- Then write the plan to `specs/<YYYY-MM-DD>-<slug>.md` following the `spec-planning` skill's template (refined requirement, then phases with task, context, constraints, inputs, expected output, done criteria, and suggested owner). Ensure `specs/` exists with a `specs/.gitignore` containing `*` and `!.gitignore`, so plans stay local. Never overwrite an existing spec without asking.
- Report the spec path and stop. With `--plan`, the command ends here. Do not create a branch or edit code until the user approves the plan. Apply any changes they ask for to the spec first.
- Without `--plan`, small work skips this step; state the plan in three to five bullets and continue.

## 4. Create the branch

- Stop and ask if the working tree is dirty.
- Detect fork mode (`origin` + `upstream`) or direct mode (`origin` only), then branch from an up-to-date `main`:
  - Direct mode: `git fetch origin && git checkout main && git pull --ff-only origin main && git checkout -b <type>/<short-desc>`.
  - Fork mode: `git fetch upstream && git checkout main && git merge --ff-only upstream/main && git checkout -b <type>/<short-desc>`.
- Name it `<type>/<short-desc>` in kebab-case, or `<type>/<ticket>-<short-desc>` when there is a card id.
- Never run `git feature`, `git resync`, or `reset --hard` yourself: they hard-reset and force-push `main`.

## 5. Implement

- Do the work phase by phase (following the approved spec when there is one), keeping to its scope.
- Run the project's checks (tests, lint, type check, build) for what you changed, and fix failures you caused.
- Do not push.

## 6. Commit

- Commit with Conventional Commits (`type(scope): description`) per the `git-commit` skill, one logical change per commit. Never stage secrets or unrelated files.
- Reference the card id in the commit body when there is one.

## 7. Hand off

- Report: the branch, the spec path (if any), commit subjects, and check results.
- Suggest the next command to open the pull request: `$create-pr`. Do not push or open the PR unless the user asks.
