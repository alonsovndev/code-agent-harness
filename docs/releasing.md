# Publishing Code Agent Harness

Use the next unused stable version (v0.3.2 for the upcoming release). Before tagging, verify release requirements, all required platforms and maintainer approval. Never reuse an existing or previously published tag or asset.

Use the read-only [deployment readiness and recovery checklist](./deployment-readiness.md) before approving any release. The `/release-readiness` command does not tag or deploy.

## Release criteria

Complete the [content and contribution policy](../CONTENT_PROVENANCE.md) before approving a public catalog release. The [MIT license](../LICENSE), [notices](../THIRD_PARTY_NOTICES.md), [privacy notice](../PRIVACY.md), [security policy](../SECURITY.md) and provenance record must ship with runtime assets. Existing tags and assets remain immutable; bundled policy changes require a new release.

- Changes merged to `main` after review.
- `scripts/test-all.sh` passes on both Ubuntu and macOS; native scripts/windows/test-windows.ps1 passes in Windows PowerShell 7 and 5.1.
- The Homebrew package smoke test passes on macOS (install, upgrade, old-keg removal and uninstall).
- Release archive is generated only from a version tag that points to a commit reachable from `main`.
- No third-party skill or marketplace installation content is included.
- Pre-existing user configuration (files, directories, and symbolic links) is backed up and restored safely on uninstall.

## Publish

Once the release candidate is approved, use the next unused stable version (v0.3.2 for the upcoming release). The release workflow rejects versions below v0.3.2. Do not recreate or move a published tag:

```bash
git switch main
git pull --ff-only
VERSION=v0.3.2  # example: use the approved, unused stable tag
git tag -a "$VERSION" -m "Code Agent Harness $VERSION"
git push origin "$VERSION"
```

The Release workflow runs release tests, creates the versioned archive (for example `code-agent-harness-v0.3.2.tar.gz`), generates its digest `code-agent-harness-v0.3.2.tar.gz.sha256`, and publishes both as GitHub Release assets. The bootstrap script downloads the pair and verifies the archive.

For testing prior to release, `scripts/test-bootstrap.sh` generates local archives and installs them into an isolated home directory without reaching the network.

## Publish the Homebrew formula

The release workflow generates a separate `code-agent-harness.rb` asset pinned to the exact published archive SHA-256. After publication, a separate job opens a review PR in `alonsovndev/homebrew-tap` when `HOMEBREW_TAP_TOKEN` is configured and the repository was public at the time of the tag event. Do not update the public tap to reference a private or unavailable archive. The release remains usable through standalone setup even if tap publication is skipped or fails; inspect the release job and retry or use the manual fallback rather than retagging. Review and merge the tap PR before announcing the Homebrew version. Verify that the formula version and SHA-256 match the published archive. After merge, test the public `brew install alonsovndev/tap/code-agent-harness` or `brew upgrade code-agent-harness`, then `cah setup` for new installs (or `cah setup --managed` for existing Homebrew installs) and `cah doctor` / `cah verify`.

Manual fallback: download the formula asset for the latest stable version and commit it to `Formula/code-agent-harness.rb` in the tap through a normal PR.

~~~bash
gh release download v0.3.2 --repo alonsovndev/code-agent-harness --pattern code-agent-harness.rb --dir /tmp/cah-formula
~~~

See [Homebrew maintenance](homebrew.md) for the one-time tap repository and token setup.

## Publish the WinGet package

The Windows build job tests the portable x64 package and builds the tagged ZIP, SHA-256 and three community manifests. The release job publishes these assets alongside the existing archive and Homebrew formula. Do not advertise a public WinGet install command until a real Windows local-manifest installation passes with the archive scan enabled and the manifest PR is accepted into the Microsoft community catalog and indexed. Run the published-package smoke test and real Windows validation for each new candidate; do not replace published assets. See [WinGet packaging and publication](winget.md).

## Native Windows release installation

After a tag is published, Windows users can retrieve the matching PowerShell bootstrap and run scripts/windows/bootstrap.ps1 with -Version v0.3.2 and a selected -Harness list. It verifies the release archive/checksum and installs managed Windows copies; see the [Windows guide](./windows.md). Do not tag until Windows CI is green.

## Install without cloning

After the tag is published, users can retrieve the bootstrap script from the pinned tag and run:

```bash
bash cah-bootstrap.sh --version v0.3.2 --harness codex --harness claude
```

The release is stored in `~/.local/share/code-agent-harness/releases/v0.3.2` and activated through `~/.local/share/code-agent-harness/current`. The CLI lives at `~/.local/bin/cah`.

## Standalone update to a future version

Starting with v0.2.0, `cah update` resolves the latest stable release and reuses managed tools. Explicit selection remains supported; PATH is unchanged by default. For the first upgrade from v0.1.0/v0.1.1, explicitly select the existing tools and target version.

```bash
cah update --version v0.3.2 --harness codex --harness claude
```

Homebrew installations must instead use `brew upgrade code-agent-harness` followed by `cah setup --managed`; do not use the standalone rollback commands on a Homebrew installation.

The previous standalone version directory normally remains installed; the managed `current` pointer changes. Use an explicitly selected, known-good version that remains available locally or as an authorized release, with the applicable tool selection. Only published, available release tags can be downloaded. Do not delete existing release copies or backups during an upgrade.

The bootstrap checks the SHA-256 digest supplied alongside the downloaded archive. This confirms integrity relative to the matching release digest but does not provide an independent cryptographic signature or guarantee that a compromised release publisher cannot change both files. Do not pipe unreviewed scripts directly into a shell.

## Notes

- Complete the [content and contribution policy](../CONTENT_PROVENANCE.md) requirements before public distribution.
- `cah uninstall` disconnects selected managed tool configuration and restores tracked user backups when the target is free. Older untracked backups require manual recovery. The installed archive and `cah` CLI remain available.
- The bootstrap installs configuration only, not the Claude, Codex, OpenCode, Copilot, or Antigravity applications.
