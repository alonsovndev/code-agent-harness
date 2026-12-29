# Curated community skills catalog

This folder is **reference metadata**, not a vendored skills library. No third-party prompts, scripts, executable code, binaries, credentials, downloaded archives or license text are bundled.

`community-skills.json` has a versioned schema and two collections:

- `skills`: stable local IDs, explicit upstream `owner/repo`, exact skill name, skills.sh URL, category, description and **recommended installation scope** (`global` or `project`).
- `profiles`: lists of skill IDs grouped by workflow: **frontend**, **backend**, **mobile**, **devops**, **ai-agents**, and **planning**.

All entries are **unverified for legal/compliance/security purposes**. `verified_listing_date` means that the skill's listing/identifier was publicly discoverable on that date, not that any specific version was downloaded, installed, reviewed or approved.

## Using profiles

```bash
cah skills catalog
cah skills profiles
cah skills profile frontend
cah skills plan frontend --agent claude --agent codex
```

A plan is **read-only** and prints one `cah skills add` command per suggested skill. It never runs the marketplace CLI, installs skills, auto-switches models, or changes a project's rules. The profile is a starting point: skip unrelated skills and verify that their requirements match your project. For example, SEO is unnecessary for many internal-only frontend tools, and Expo CI/CD guidance applies only to Expo-based projects.

**Scope policy:** cross-project skills can be installed once globally and discovered by all compatible tools/projects. Project-local skills remain under the selected repository. For project installs, change directory to the **target application** before running a suggested command, not this harness.

The [backend installation recommendations](../docs/backend-workflows.md#recommended-community-skills) prioritize PostgreSQL, root-cause debugging and project-scoped security review; architecture and TDD supplements remain optional.

## Contributing a catalog entry

1. Verify the **original upstream repository**, the exact skill name and corresponding skills.sh listing URL. Avoid forks and aliases unless explicitly justified.
2. Add a concise, neutral description and select global/project recommendation based on portability. Do **not** copy its contents into `skills/`.
3. Confirm there is no collision with first-party skill names in `skills/` or workflow skills in `adapters/codex/skills/`.
4. Document any meaningful limitations, project-specific assumptions, or special permissions in the description or associated docs.
5. Run `python3 scripts/test-community-catalog.py`, `bash scripts/test-community-skills.sh`, and the platform test suite. Native Windows uses `scripts/windows/community-catalog.ps1`.

## Security, licensing, and versions

A listing in this file is **not** a security endorsement, license clearance, or approved software bill of materials. Listed skills retain their respective upstream licenses; the catalog does not grant redistribution rights. Review a skill's current upstream license, dependency chain, shell scripts, generated files, network calls, environment access and prompt-injection surface before using it. skills.sh entries can evolve independently of Code Agent Harness; version pins and reproducible snapshots are not guaranteed by this catalog. Prefer upstream audit tools and code review when installing or updating.

No installation, downloading or auditing occurs during `cah install` or when running `cah skills plan`. Preview a selected printed command by appending `--dry-run`; this previews the delegated invocation, not a security audit. Only after reviewing the actual upstream content, license and intended scope, execute the chosen command explicitly and review the upstream audit findings. See [Third-party skills guide](../docs/third-party-skills.md).

The [mobile installation recommendations](../docs/mobile-workflows.md#recommended-community-skills) distinguish reusable React Native guidance from project-scoped Expo framework and conditional service guidance.

See the [planning installation recommendations](../docs/planning-workflows.md#recommended-community-skills) for optional idea discovery, prompt refinement and consequential architecture decisions.
