# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed

- Prepare v0.3.2 as the first release from the recreated repository; keep package identifiers, CLI name, Homebrew tap and version sequence.
- Restore CI, release automation and published WinGet smoke testing; correct release and historical evidence references.
- Preserve historical attribution, privacy and security policies, provenance and owner approval gates. No claim of legal clearance.
- Reject publication of versions below v0.3.2 and skip public tap updates from private-repository tag events.

## Historical development notes (through v0.3.1)

Earlier releases v0.1.0, v0.1.1, v0.2.0, v0.3.0 and v0.3.1 are retained in the private archive. The notes below are retained as historical development notes, not reconstructed per-version release notes.

### Added

- Native Windows 11 PowerShell installation, verification and safe uninstall using fingerprinted managed copies; Windows cah CLI and checksummed no-clone release bootstrap, plus isolated PowerShell 7/5.1 CI tests.
- First-party `workflow-contracts` skill with provider-neutral evidence/permission rules and output templates; canonical command wrappers now reference the shared contract, with a human-driven AI-tool switching/handoff guide and automated cross-harness contract checks.
- Original first-party `react-native` and `agent-systems` subagents for all five supported CLIs, opt-in `react-native-expo` and `agent-systems-design` skills, mobile/offline and agent-sandbox routing/gates, and cross-harness contract tests.
- Read-only `release-engineer` subagent for all five CLIs, `release-operations` shared skill, `/release-readiness` workflow (with cross-harness adapters), and an evidence-based deployment/rollback runbook.
- Original first-party `test-engineer` and read-only `security-reviewer` subagents for all five supported CLIs; routing, verification gates, Copilot registry/budgets, and parity tests updated.
- Checksummed GitHub Release bootstrap and `cah` CLI for no-clone installation, verification, and versioned updates.
- Release workflow for publishing tagged source archives and SHA-256 checksums.
- Offline bootstrap smoke tests and Ubuntu/macOS CI matrix.

- `/start-work` (`$start-work` in Codex, `Start Work` in Copilot): one entry point that takes pasted context or a card id, sizes the work, writes a plan to `specs/` and waits for approval when the work is large, then creates a `feature/fix/chore/hotfix` branch, implements, commits, and suggests `/create-pr`. `--plan` stops after writing the spec.
- GitHub Actions CI that runs `scripts/test-all.sh` (self-tests, content lint, and shellcheck) on every pull request and push to `main`.
- `scripts/lint-content.py`: checks that every original skill has `name` and `description` frontmatter with `name` matching its directory, and that every backticked skill or agent reference resolves.

### Changed

- Track displaced user config paths and restore backed-up files, directories and symlinks on uninstall, without overwriting changed user destinations.
- Prepared an intended first-party distribution by replacing previously adapted commit and interface-review instructions; provenance review remains open.
- Removed community skill and marketplace plugin installers, external skill references, and associated runtime checks.
- **Breaking:** `/start-feature`, `/spec-clarify`, and `/spec-write` are replaced by `/start-work` in every harness. Use `/start-work --plan` to only write a spec. Rerun `./scripts/install.sh` so Codex drops the old workflow skills.
- Self-tests copy the clone with `tar` when `rsync` is missing, instead of `cpio`, which many systems no longer ship.
- `CONTRIBUTING.md` lists the self-test dependencies.

### Fixed

- The `bug-finder` agent referred to the `clean-architecture-ddd` skill as an agent.
- Existing shellcheck findings in the scripts.

## Historical v0.1.0 initial development

Initial development, including work through historical PR #11.

### Added

- Portable agents, skills, slash commands, instructions, and model profiles for Claude Code, Codex CLI, OpenCode, GitHub Copilot CLI, and Antigravity CLI.
- `scripts/install.sh`, `scripts/uninstall.sh`, and `scripts/verify.sh` with a terminal menu and repeatable `--harness` flags or `--all` to choose which tools to configure, plus `--dry-run` (PR #4).
- Cross-harness parity checks for agents and commands in `verify.sh`.
- Orchestration docs: subagent router, quality gates, handoff contract, and feature, bugfix, api-change, refactor, and hotfix task templates.
- `scripts/test-all.sh` entrypoint for the install, verify, and launcher self-tests.
- `CONTRIBUTING.md`, `THIRD_PARTY_NOTICES.md`, and an MIT license.

### Changed

- Rebranded as Code Agent Harness (PR #3).
- Moved to a trunk-based flow on `main` and removed the `promote-release` and `sync-dev` commands (PR #6).
- Included an original first-party interface review workflow named `ui-polish`.
- Substantial work requires a dedicated branch; removed the shared Python venv policy (PR #11).

[Unreleased]: https://github.com/alonsovndev/code-agent-harness/compare/main...HEAD
