# Real engineering workflows

Examples are **illustrative prompts**, not claims of a recorded live vendor demo. Commands run *inside* the selected AI coding CLI in the existing project's checkout, after the harness is installed.

![Daily workflow from context recovery to human review](../assets/workflow.svg)

## Scenario A — pick up where you left off

**Situation:** you return to an unfinished FastAPI feature after a few days.

Claude or OpenCode:

~~~text
/resume-work
~~~

Codex:

~~~text
$resume-work
~~~

**Expected result:** a read-only summary of observed repo/branch status, committed/uncommitted paths, known checks, unknown acceptance criteria (TBD), and one suggested next action. No code changes.

## Scenario B — evaluate a booking API change

~~~text
/impact-analysis Change the appointment booking limit. Identify affected endpoints, validation, persistence, concurrent requests and regression tests.
~~~

**Expected result:** concrete dependencies found in the repo, risks/unknown external clients, proposed change strategy and tests not yet run. This command does not edit implementation or database schema.

## Scenario C — implement with quality gates

~~~text
/start-work Add API validation for missing service selection. Follow existing patterns and cover the error path with regression tests.
~~~

Then:

~~~text
/verify-changes --plan
~~~

If it is safe to run checks locally:

~~~text
/verify-changes
~~~

**Expected result:** affected files, implementation progress and actual PASS/FAIL/BLOCKED/SKIPPED/NOT RUN evidence. Start-work may propose a plan and await approval for large work; verification can create local caches.

## Scenario D — review the PR before merging

~~~text
/review-pr 42
~~~

**Expected result:** findings-first assessment (path/line, impact, mitigation), checks actually observed and remaining risk. It does not submit a GitHub review or merge automatically.

## Scenario E — investigate red CI

~~~text
/debug-ci 123456789
~~~

**Expected result:** an exact run/job/step, redacted evidence, confirmed vs suspected root cause, and suggested correction. Requires authorized access to GitHub; a missing log is **BLOCKED**, not a successful check.

## Scenario F — switch from Claude to Codex

In Claude:

~~~text
/handoff-work
~~~

Copy its Markdown output. Exit Claude, start Codex in the same checkout, and paste the handoff with:

~~~text
Inspect the repository state and this handoff. Confirm branch and diff before continuing. Do not overwrite existing work or assume tests passed without evidence.
~~~

The provider chat itself **does not transfer**.

## Scenario G — generate missing tests

~~~text
/generate-tests --plan appointments
~~~

If the plan looks right, invoke without `--plan` to authorize scoped test-file changes. Do not alter production code or packages without separate approval.

## Scenario H — assess dependencies before an upgrade

~~~text
/review-dependencies
~~~

**Expected result:** observed manifests/lockfiles, potential risks with confidence labels, required registry/advisory checks, and a phased suggestion. It cannot identify all current vulnerabilities offline and does not perform upgrades.

## Tool differences

Use `$command-name` for the corresponding Codex workflow skill, named Copilot prompts, and the closest first-party skills for Antigravity. For the full mapping, see [Harness matrix](harness-matrix.md).

Never assume the assistant has provider credentials, live network access, GitHub privileges or the same model behavior as another CLI.
