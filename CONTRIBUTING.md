# Contributing

This repo stores portable configuration for AI coding agents, not application code. See `AGENTS.md` for canonical files and gotchas.

## Prerequisites

`git`, `bash`, `python3` (verify and menu tests), `gh` (PR flow), and the CLI of each harness you install (`claude`, `codex`, `opencode`, `copilot`, `agy`).

The self-tests (`scripts/test-all.sh`) also need:

- `python3` 3.11 or newer, for `tomllib` (Codex agent checks) and the content lint.
- `rsync` or `tar` to copy the clone into a temporary fixture. `tar` ships with macOS and most Linux distributions.
- `shellcheck` (optional locally; skipped when missing). CI always runs it, so install it (`brew install shellcheck`, `apt install shellcheck`, or `pip install shellcheck-py`) to catch findings before you push.

## Public documentation and diagrams

The README is the project's public landing page. Keep the [quickstart](docs/quickstart.md), [example workflows](docs/example-workflows.md), [architecture overview](docs/architecture-overview.md), and [harness matrix](docs/harness-matrix.md) consistent with actual command behavior. Original SVGs in `assets/` must be readable without external scripts, fonts or image services. The `scripts/test-public-docs.py` guard checks links, diagrams and the stated command count. Keep installation instructions and catalog approval status consistent with published releases.

For Windows contributor setup, see [Native Windows guide](docs/windows.md); this file's Bash checks refer to macOS/Linux/WSL2.

## Workflow

1. Start with `/start-work <context or card id>`: it sizes the work, writes a plan to `specs/` for approval when the work is large, then branches from `main`, implements, and commits. To create a branch without invoking an optional Git alias, update local `main` safely (`git fetch origin`, `git pull --ff-only origin main` from a clean `main`) and run `git switch -c feat/<short-name>`. Use `feat/*`, `fix/*`, `refactor/*`, `chore/*`, or another appropriate type; never commit on `main`. Avoid force-reset/force-push aliases.
2. Make one concern per branch.
3. Verify: `./scripts/verify.sh --all`, then `./scripts/test-all.sh`. CI runs `test-all.sh` (self-tests, content lint, and shellcheck) on every pull request, so run it locally first.
4. Commit with a conventional message (`type(scope): summary`, scope optional) and open a PR into `main` with `/create-pr`.

## Adding an agent

Add it to every harness in the same change, or `verify.sh` fails parity:

- `agents/claude/<name>.md`
- `agents/opencode/<name>.md`
- `agents/copilot/<name>.agent.md`, plus an entry in the Agent Registry in `adapters/copilot/instructions/copilot-instructions.md`
- `agents/antigravity/<name>/agent.md`
- `agents/codex/<name>.toml`
- A routing row in `orchestration/router.md`

## Adding a command

- `commands/claude/<name>.md`
- `commands/opencode/<name>.md`
- `commands/copilot-prompts/<name>.prompt.md`
- `adapters/codex/skills/<name>/SKILL.md`

Reference only skills and agents that exist; skills live under `skills/`, agents under `agents/`. `scripts/lint-content.py` fails on a backticked `` `name` skill `` or `` `name` agent `` reference that does not resolve.

## Adding a skill

Create `skills/<name>/SKILL.md` with `name` and `description` frontmatter. The `name` must match the directory; `scripts/lint-content.py` checks both. Only independently authored skills that contributors have rights to license are accepted into the first-party payload. Do not copy employer/client templates or external skill instructions into the payload. Community references and user-initiated installations remain separate; any proposed change to this distribution policy requires a separate rights review.

## Instructions

`instructions/AGENTS.md` is the shared payload; `instructions/CLAUDE.md` is the Claude Code variant and may differ (it omits the Orchestration section and `vertical-slicing`). Keep the shared rules consistent between them.

## Contribution rights and provenance

By submitting a contribution intended for inclusion, you confirm you have the right to submit it under the repository's [MIT license](LICENSE), subject to separately identified and approved third-party terms. This is not copyright assignment. If your employer or client may own the work, obtain necessary permission before submitting it.

Document exact source/revision, applicable license, notices and changes for any externally derived material. Obtain maintainer review before copying or adapting outside text, prompts, skills, code or artwork. For AI-assisted contributions, review output and disclose material provenance uncertainties; AI assistance does not grant rights to third-party material. Do not copy proprietary or confidential instructions, even if generated or paraphrased using AI.

See [Content and contribution policy](CONTENT_PROVENANCE.md) and [Third-party notices](THIRD_PARTY_NOTICES.md). If rights are unclear, do not merge until resolved. Use [SECURITY.md](SECURITY.md) for security reports and [PRIVACY.md](PRIVACY.md) for data handling.

## Never commit

Secrets, credentials, `.env` files, auth/session/cache/telemetry files, or machine-local state.

Keep local and remote branches after merge. Branch deletion is manual and performed only by the user.
