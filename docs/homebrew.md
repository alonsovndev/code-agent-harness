# Homebrew installation (macOS / Linux / WSL2)

Homebrew support was introduced in historical v0.2.0. The [official tap](https://github.com/alonsovndev/homebrew-tap) is preserved across the repository recreation. Its old v0.3.1 archive URL is unavailable from the recreated repository; use the formula only after it points to a publicly available new release (v0.3.2 or later). Homebrew owns the `cah` executable and packaged resources; the harness manages selected user-level coding-tool configuration.

## Prerequisites

- [Homebrew](https://brew.sh/) on PATH: check with `brew --version`.
- Install and authenticate your chosen coding assistant separately (Claude Code, Codex CLI, OpenCode, GitHub Copilot CLI, or Antigravity).
- On macOS, keep Apple Command Line Tools compatible with your installed Homebrew and macOS versions. See [troubleshooting](troubleshooting.md#homebrew-reports-outdated-command-line-tools).
- WSL2 runs Homebrew inside the Linux distribution with its own HOME and tools. Native Windows uses the [PowerShell installer](windows.md), not Homebrew.

## New installation

If you previously installed with a standalone release or a development checkout, read the [migration instructions](#migrate-from-a-standalone-installation) before configuring the package.

### 1. Install the CLI

~~~bash
brew install alonsovndev/tap/code-agent-harness
brew list --versions code-agent-harness
command -v cah
cah version
~~~

For v0.3.2, once published and installed, the package should report `code-agent-harness 0.3.2` and the CLI should report `v0.3.2`. Later releases report their respective versions. The Homebrew launcher is normally `$(brew --prefix)/bin/cah`. Homebrew verifies the pinned SHA-256 before installing.

If your Homebrew version requires tap trust, review the formula and trust only this package if you choose to proceed: `brew trust --formula alonsovndev/tap/code-agent-harness`. Do not grant whole-tap trust just to clear unrelated warnings.

### 2. Configure your AI tools

~~~bash
cah setup
~~~

This step is required: `brew install` alone does not configure Claude or any other provider. Before setup, `cah status` reports `Configuration: not set up (run cah setup)`.

The keyboard checklist starts with no tools selected:

~~~text
Select tools:
> [ ] Claude Code
  [ ] Codex
  [ ] OpenCode
  [ ] GitHub Copilot
  [ ] Antigravity

Up/Down: move | Space: toggle | Enter: confirm
a: all/none | Esc or q: cancel
~~~

Select the tools you actually use. In noninteractive environments, pass explicit flags:

~~~bash
cah setup --harness claude --harness codex
~~~

Setup does not install vendor applications, change credentials, edit shell profiles or add PATH entries. Existing user configuration is backed up where necessary; third-party skills are not installed.

### 3. Verify and try a workflow

~~~bash
cah status
cah doctor
cah verify
~~~

`cah status` should show `Distribution: Homebrew` and your managed tools. Doctor is read-only and reports local executable and configuration checks; warnings may be nonblocking. Verify defaults to the detected managed tools. Neither command proves provider runtime discovery.

Open a new session of your selected assistant from a software project. Try `/resume-work` in Claude Code or OpenCode, or `$resume-work` in Codex for a read-only workflow. Use `/start-work` or `$start-work` when ready to plan or implement a real task. See the [workflow matrix](harness-matrix.md) for other providers.

## Upgrade

~~~bash
brew update
brew upgrade code-agent-harness
cah setup --managed
cah doctor
cah verify
~~~

Existing links use the stable Homebrew opt path via the user configuration alias, not a versioned Cellar directory. Existing files update automatically when the package changes. The explicit refresh reconciles new or removed per-skill links and generated configuration without selecting additional providers. Use `cah setup --harness NAME` to add a provider.

`cah update` is reserved for standalone installations and refuses package-manager-owned installations.

## Migrate from a standalone installation

The standalone CLI and the Homebrew CLI can both exist on PATH, but cannot own the same user configuration simultaneously. This is a one-time migration; a new user skips it. The following example uses the default Unix paths. Adjust them if you set CAH_INSTALL_ROOT, CAH_BIN_DIR or XDG_DATA_HOME.

1. Inspect both installations before changing anything:

   ~~~bash
   command -v cah
   ls -ld ~/.local/bin/cah ~/.local/share/code-agent-harness/current
   readlink ~/.local/bin/cah
   readlink ~/.local/share/code-agent-harness/current
   ~/.local/bin/cah version
   ~~~

   The expected standalone targets are `~/.local/share/code-agent-harness/current/scripts/cah.sh` and a versioned directory beneath `~/.local/share/code-agent-harness/releases/`. If either path is not an owned symlink, stop and inspect it. The commands below assume those targets were confirmed.

2. Close running coding-assistant sessions. Use the **old CLI explicitly** while its source is still available:

   ~~~bash
   ~/.local/bin/cah uninstall --all --dry-run
   ~/.local/bin/cah uninstall --all
   ~~~

   Review any unresolved warnings or retained managed paths. Do not continue if backup restoration or removal is incomplete. Do not uninstall your AI assistants or remove their credentials.

3. Move only the confirmed standalone symlinks to unused backup names:

   ~~~bash
   suffix=$(date +%Y%m%d-%H%M%S)
   mv -i ~/.local/bin/cah ~/.local/bin/cah.backup-$suffix
   mv -i ~/.local/share/code-agent-harness/current ~/.local/share/code-agent-harness/current.backup-$suffix
   ~~~

   Preserve the release directories and backup ledger (normally `~/.local/state/code-agent-harness/`). Do not delete the whole data directory. If migrating from a development clone instead, uninstall from the original checkout before configuring Homebrew; do not move unrelated paths.

4. Install if needed, then invoke the Homebrew CLI explicitly:

   ~~~bash
   brew install alonsovndev/tap/code-agent-harness
   "$(brew --prefix)/bin/cah" version
   "$(brew --prefix)/bin/cah" setup
   "$(brew --prefix)/bin/cah" status
   "$(brew --prefix)/bin/cah" doctor
   "$(brew --prefix)/bin/cah" verify
   ~~~

   Open a new terminal and confirm `command -v cah` now resolves to Homebrew. Restart your coding assistants.

If setup reports `another installation owns the current source` or a local launcher may shadow Homebrew, it has refused to replace the competing source. Inspect the original installation rather than forcing or deleting the alias. Older standalone bootstraps predate this guard; do not run them over Homebrew configuration.

## Uninstall

~~~bash
cah uninstall --all --dry-run
cah uninstall --all
cah status
brew uninstall code-agent-harness
~~~

Review the uninstall output before removing the package. Confirm managed tools are gone and resolve any backup warnings first. The user alias and ledger may remain for recovery. Reinstalling the formula makes the alias usable again. To return to standalone, archive the confirmed Homebrew alias after uninstalling its configuration, before running the standalone bootstrap.

## Maintaining the tap

The owner has created `alonsovndev/homebrew-tap` and configured `HOMEBREW_TAP_TOKEN` in the main repository. The v0.2.0 release generated [tap PR #1](https://github.com/alonsovndev/homebrew-tap/pull/1), which was merged. The main repository release job generates a formula from the actual archive SHA-256, publishes it as an asset, and opens a tap review PR. There is no automatic merge or default-branch push.

If rotating the token, use a fine-grained GitHub token restricted to the tap with Contents and Pull requests read/write permission. Store it as the Actions secret; never commit or paste it. If the secret is absent, the release still publishes and the tap job skips. To publish manually, download the formula asset, copy it into `Formula/code-agent-harness.rb` in the tap, and open a PR. See the [release procedure](releasing.md).

CI builds a candidate archive and tests Homebrew install, upgrade, old-keg removal and uninstall in an isolated home before release. A maintainer also confirmed installation and migration from standalone on a real Mac for v0.2.0. This is not a claim that every macOS/Linux version or vendor workflow has been tested.

See [Homebrew tap documentation](https://docs.brew.sh/How-to-Create-and-Maintain-a-Tap).
