# Third-party skills and Code Agent Harness

Code Agent Harness is intended to distribute only first-party skill implementations, workflows and safety contracts that contributors have rights to license. It **does not bundle, audit, or automatically install** skills from skills.sh or other registries.

## Ownership model

- The repository's `skills/<name>/` folders are reserved for first-party source files. Keep external implementations out of this tree; a file's location is not proof of ownership. See [content provenance](../CONTENT_PROVENANCE.md) for the release-owner review.
- On macOS, Linux, and WSL2, each first-party skill is individually linked into the shared user-level discovery directories. The parent directories are real directories and remain user-owned.
- On native Windows, each first-party skill is individually copied and tracked by the existing backup/fingerprint ledger. The parent directories are left available for other tools.
- Code Agent Harness never claims, replaces, or deletes unowned skills, even if their names conflict with a first-party skill. Rename or remove the conflicting installation explicitly.
- OpenCode also reads the first-party repository `skills/` path in generated configuration; its own external discovery directories are separate.

## Upgrade existing installations first

Before installing third-party global skills, upgrade Code Agent Harness:

```bash
# From an up-to-date Code Agent Harness checkout
./scripts/install.sh --harness claude --harness codex
./scripts/verify.sh --harness claude --harness codex
```

Native Windows:

```powershell
& .\scripts\windows\install.ps1 -Harness @('claude','codex')
& .\scripts\windows\verify.ps1 -Harness @('claude','codex') -SkipCliCheck
```

Existing whole-directory links are migrated to per-skill entries. Tracked backups of earlier user-owned roots are restored first. An unrecognized foreign symlink, a conflicting skill name, or unexpected modifications cause a safe refusal rather than a replacement. Use `--dry-run` / `-DryRun` to preview.

## Optional skills.sh integration

Code Agent Harness offers a **thin, opt-in bridge** to the independent `skills` CLI. It does not run during `cah install`, `cah verify`, `cah update`, or `cah uninstall`, and never downloads or bundles community skills on its own.

The catalog, plans and add/update dry-runs do not require the upstream CLI. To execute an actual installation, review the upstream CLI's source, license and current requirements in the [official CLI documentation](https://skills.sh/docs/cli). Install it separately using a supported Node.js runtime (Node.js 22.20+ was the documented requirement at the earlier integration review):

```bash
npm install --global skills
```

With a release-installed `cah` command, first preview the intended operation. These examples identify external skills for illustration, not endorsement or verified license clearance.

```bash
# Example: preview a reusable skill for selected assistants.
cah skills add pbakaus/impeccable --skill impeccable --global --agent claude --agent codex --dry-run
```

Review the current upstream source, license, scripts, requested permissions and scope before proceeding. A dry-run previews the command; it does not download or audit the skill. Only after that review, run the same command without `--dry-run` if you choose to install. Inspect the upstream audit results and do not proceed if the findings are unacceptable.

```bash
cah skills add pbakaus/impeccable --skill impeccable --global --agent claude --agent codex
cah skills list --global
cah skills check
```

For a project-local example, change into the target application repository first:

```bash
cah skills add addyosmani/web-quality-skills --skill seo --project --agent claude --dry-run
# After reviewing this skill and its scope, optionally install it:
cah skills add addyosmani/web-quality-skills --skill seo --project --agent claude
cah skills list --project
```

Review upstream changes and applicable licenses before updating an installed skill:

```bash
cah skills update impeccable --global --dry-run
# After review, optionally update:
cah skills update impeccable --global
```

Community skills retain their respective upstream licenses and notices. Installing them separately does not grant permission to copy their contents into CAH or redistribute them under CAH's MIT license.

From a **developer checkout** (without a released `cah` CLI), invoke `bash ./scripts/community-skills.sh` followed by the same `list`, `check`, `add`, or `update` arguments. On native Windows, use `& .\scripts\windows\community-skills.ps1` from PowerShell, or `cah skills ...` when the Windows launcher is installed. Install the skill inside the actual application directory for project-scoped use, *not* inside the Code Agent Harness checkout.

All mutation operations require one **literal** skill name and an **explicit** `--global` or `--project` scope. `add` also requires an explicit `--agent` selection; accepted names are `claude`, `codex`, `opencode`, `copilot`, and `antigravity`. The bridge maps them to the upstream agent identifiers. `--dry-run` previews the delegated command without invoking the upstream CLI.

The bridge rejects names that collide with first-party `skills/` or `adapters/codex/skills/` entries. It always passes `--audit` to upstream `skills add` and does not expose `--bypass-audit`, `-y`, bulk installs, removals, or automatic updates. `cah skills check` is a **read-only update-availability check**, **not** a security scan. Upstream `skills update` performs its own audit checks; in some noninteractive environments its own warning behavior may differ. Review findings and installed source before choosing to run an update.

The upstream CLI owns its lock files, skill source, installation and update logic. Code Agent Harness does not reimplement a registry or promise byte-for-byte model behavior across vendors. Third-party code and license permissions require separate review; passing an audit does not guarantee safety.

For details and additional sources, see the [official skills.sh CLI documentation](https://skills.sh/docs/cli) and the [supported agent paths](https://github.com/vercel-labs/skills/blob/main/docs/agents.md).

## Curated catalog and technology profiles

`catalog/community-skills.json` is a small, versioned, **reference-only** catalog. Its entries point to upstream skills.sh listings and suggest whether to install globally or per project; they are not downloaded, pinned, automatically updated, endorsed, or independently security-audited.

```bash
cah skills catalog
cah skills profiles
cah skills profile frontend
cah skills plan frontend --agent claude --agent codex

# Explicitly override all recommendations for a particular project:
cah skills plan frontend --agent claude --scope project
```

The included profiles are `frontend`, `backend`, `mobile`, `devops`, `ai-agents`, and `planning`. Each `plan` prints complete, reviewable `cah skills add` commands in a deterministic order **without running the skills CLI**, accessing the network, or changing any local files. `plan` requires explicit target agents. Defaults favor a single global install for skills reused across projects, and a project-local install for special-purpose skills. `--scope global|project` overrides all per-skill recommendations when necessary.

Run each selected `--project` command inside the actual project checkout. Do **not** run project installations from within Code Agent Harness just because the catalog lives here. A catalog recommendation is not a grant of privileges or approval to execute a skill.

From a developer checkout, use `bash scripts/community-skills.sh catalog` or `bash scripts/community-skills.sh plan frontend --agent claude`. On macOS, Linux and WSL2 the read-only catalog requires Python 3 (standard library only); `cah skills add` and other skills.sh delegation commands do **not** require Python. Native Windows uses `scripts/windows/community-catalog.ps1` and the existing `cah skills` dispatcher, with no Python dependency.

The curated catalog records listing URLs and a check date only, **not** audited licensing, approved binaries, or reproducible version pins. Confirm the upstream repository, current skill contents, license, executable scripts, prompts and needed permissions before installation or update. See [Catalog contribution policy](../catalog/README.md) for adding and maintaining references.

For backend projects, the [recommended community skills and installation previews](backend-workflows.md#recommended-community-skills) cover PostgreSQL, root-cause debugging and project-scoped security review. Use `cah skills plan backend --agent claude --agent codex` to review the complete profile, including optional architecture and testing guidance.

## Using installed skills in development workflows

The [web workflows](web-workflows.md) and [backend workflows](backend-workflows.md) select relevant, approved skills from the current assistant by capability, not a fixed third-party name. The catalog is a discovery aid only, not a runtime dependency. Use `--first-party-only` to skip community guidance. When discovery or loading is unavailable, the first-party checks still apply. Installation is not permission to execute scripts, access secrets or contact external services.

## Uninstall behavior

`uninstall.sh --all` (or `uninstall.ps1 -All`) removes only first-party entries owned by Code Agent Harness. It leaves community skills, provider-managed roots, and other unowned content intact. Native Windows never replaces the entire root directory with a bundled copy. No skill registry, marketplace installation, or external command execution is part of this change.

See [Symlink map](./symlink-map.md) and [Windows](./windows.md) for platform-specific details.

For mobile-specific selection and current Expo skill references, see [Mobile workflows](mobile-workflows.md#recommended-community-skills). Preview the mobile profile and install only applicable skills after review.

For optional planning skills, see [Planning workflows](planning-workflows.md#recommended-community-skills). Install only guidance that adds value; the first-party workflows are sufficient by default.
