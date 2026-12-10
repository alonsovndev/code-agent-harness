# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- `/start-work` (`$start-work` in Codex, `Start Work` in Copilot): one entry point that takes pasted context or a card id, sizes the work, writes a plan to `specs/` and waits for approval when the work is large, then creates a `feature/fix/chore/hotfix` branch, implements, commits, and suggests `/create-pr`. `--plan` stops after writing the spec.
- GitHub Actions CI that runs `scripts/test-all.sh` (self-tests, content lint, and shellcheck) on every pull request and push to `main`.
- `scripts/lint-content.py`: checks that every original skill has `name` and `description` frontmatter with `name` matching its directory, and that every backticked skill or agent reference resolves.

### Changed

- **Breaking:** `/start-feature`, `/spec-clarify`, and `/spec-write` are replaced by `/start-work` in every harness. Use `/start-work --plan` to only write a spec. Rerun `./scripts/install.sh` so Codex drops the old workflow skills.
- Self-tests copy the clone with `tar` when `rsync` is missing, instead of `cpio`, which many systems no longer ship.
- `CONTRIBUTING.md` lists the self-test dependencies.

### Fixed

- The `bug-finder` agent referred to the `clean-architecture-ddd` skill as an agent.
- Existing shellcheck findings in the scripts.

## [0.1.0] - not yet tagged

First release candidate, covering the work merged through PR #11.

### Added

- Portable agents, skills, slash commands, instructions, and model profiles for Claude Code, Codex CLI, OpenCode, GitHub Copilot CLI, and Antigravity CLI.
- `scripts/install.sh`, `scripts/uninstall.sh`, and `scripts/verify.sh` with a terminal menu and repeatable `--harness` flags or `--all` to choose which tools to configure, plus `--dry-run` (PR #4).
- Cross-harness parity checks for agents and commands in `verify.sh`.
- Orchestration docs: subagent router, quality gates, handoff contract, and feature, bugfix, api-change, refactor, and hotfix task templates.
- `scripts/install-skills.sh` for third-party skills from skills.sh and `scripts/install-plugins.sh` for Claude Code plugins.
- `scripts/test-all.sh` entrypoint for the install, verify, and launcher self-tests.
- `CONTRIBUTING.md`, `THIRD_PARTY_NOTICES.md`, and an MIT license.

### Changed

- Rebranded as Code Agent Harness (PR #3).
- Moved to a trunk-based flow on `main` and removed the `promote-release` and `sync-dev` commands (PR #6).
- Third-party skills are installed from upstream instead of committed (PR #7, #8, #9).
- Renamed the `frontend-design` skill and agent to `ui-polish`.
- Substantial work requires a dedicated branch; removed the shared Python venv policy (PR #11).

[Unreleased]: https://github.com/alonsovndev/code-agent-harness/compare/main...HEAD
[0.1.0]: https://github.com/alonsovndev/code-agent-harness/tree/main
