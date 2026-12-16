# Publishing Code Agent Harness

[v0.2.0](https://github.com/alonsovndev/code-agent-harness/releases/tag/v0.2.0) is the first release with Homebrew support; the initial v0.1.0 release remains available. Before tagging a new release, review the readiness checklist, verify all required platforms and obtain explicit release-owner approval. Publishing a tag is a separate action.

Use the read-only [deployment readiness and recovery checklist](./deployment-readiness.md) before approving any release. The `/release-readiness` command does not tag or deploy.

## Release criteria

Complete the [release-owner legal and compliance gate](../CONTENT_PROVENANCE.md) before approving a public catalog release. The [MIT license](../LICENSE), [notices](../THIRD_PARTY_NOTICES.md), [privacy notice](../PRIVACY.md), [security policy](../SECURITY.md) and provenance record must ship with runtime assets. Existing tags and assets remain immutable; bundled policy changes require a new release.

- Changes merged to `main` after review.
- `scripts/test-all.sh` passes on both Ubuntu and macOS; native scripts/windows/test-windows.ps1 passes in Windows PowerShell 7 and 5.1.
- The Homebrew package smoke test passes on macOS (install, upgrade, old-keg removal and uninstall).
- Release archive is generated only from a version tag that points to a commit reachable from `main`.
- No third-party skill or marketplace installation content is included.
- Pre-existing user configuration (files, directories, and symbolic links) is backed up and restored safely on uninstall.

## Publish

Once the release candidate is approved, substitute the next unused stable version below. Do not recreate or move a published tag:

```bash
git switch main
git pull --ff-only
VERSION=vX.Y.Z  # replace with the approved, new release tag
git tag -a "$VERSION" -m "Code Agent Harness $VERSION"
git push origin "$VERSION"
```

The Release workflow runs release tests, creates the versioned archive (for example `code-agent-harness-v0.1.1.tar.gz`), generates its digest `code-agent-harness-v0.1.1.tar.gz.sha256`, and publishes both as GitHub Release assets. The bootstrap script downloads the pair and verifies the archive.

For testing prior to release, `scripts/test-bootstrap.sh` generates local archives and installs them into an isolated home directory without reaching the network.

## Publish the Homebrew formula

The release workflow generates a separate `code-agent-harness.rb` asset pinned to the exact published archive SHA-256. After publication, a separate job opens a review PR in `alonsovndev/homebrew-tap` when `HOMEBREW_TAP_TOKEN` is configured. The release remains usable through standalone setup even if tap publication is skipped or fails; inspect the release job and retry or use the manual fallback rather than retagging. Review and merge the tap PR before announcing the Homebrew version. Verify that the formula version and SHA-256 match the published archive. v0.2.0 successfully generated [tap PR #1](https://github.com/alonsovndev/homebrew-tap/pull/1). After merge, test the public `brew install alonsovndev/tap/code-agent-harness` or `brew upgrade code-agent-harness`, then `cah setup` for new installs (or `cah setup --managed` for existing Homebrew installs) and `cah doctor` / `cah verify`.

Manual fallback: download the formula asset for the latest stable version and commit it to `Formula/code-agent-harness.rb` in the tap through a normal PR.

~~~bash
gh release download v0.2.0 --repo alonsovndev/code-agent-harness --pattern code-agent-harness.rb --dir /tmp/cah-formula
~~~

See [Homebrew maintenance](homebrew.md) for the one-time tap repository and token setup.

## Publish the WinGet package

The Windows build job tests the portable x64 package and builds the tagged ZIP, SHA-256 and three community manifests. The release job publishes these assets alongside the existing archive and Homebrew formula. Do not advertise a public WinGet install command until a real Windows local-manifest installation passes with the archive scan enabled and the manifest PR is accepted into the Microsoft community catalog and indexed. The v0.3.0 archive scan failure was corrected in v0.3.1; manual Windows testing and the [published smoke test](https://github.com/alonsovndev/code-agent-harness/actions/runs/49698073356) passed. Run the tests again for the next immutable candidate; do not replace published assets. See [WinGet packaging and publication](winget.md).

## Native Windows release installation

After a tag is published, Windows users can retrieve the matching PowerShell bootstrap and run scripts/windows/bootstrap.ps1 with -Version v0.2.0 and a selected -Harness list. It verifies the release archive/checksum and installs managed Windows copies; see the [Windows guide](./windows.md). Do not tag until Windows CI is green.

## Install without cloning

After the tag is published, users can retrieve the bootstrap script from the pinned tag and run:

```bash
bash cah-bootstrap.sh --version v0.2.0 --harness codex --harness claude
```

The release is stored in `~/.local/share/code-agent-harness/releases/v0.2.0` and activated through `~/.local/share/code-agent-harness/current`. The CLI lives at `~/.local/bin/cah`.

## Standalone update to a future version

Starting with v0.2.0, `cah update` resolves the latest stable release and reuses managed tools. Explicit selection remains supported; PATH is unchanged by default. For the first upgrade from v0.1.0/v0.1.1, explicitly select the existing tools and target version.

```bash
cah update --version v0.2.0 --harness codex --harness claude
```

Homebrew installations must instead use `brew upgrade code-agent-harness` followed by `cah setup --managed`; do not use the standalone rollback commands on a Homebrew installation.

The previous standalone version directory remains installed; only the managed `current` pointer changes. To roll back, use `cah update --version v0.1.0 --harness ...` while that version remains available locally.

The bootstrap checks the SHA-256 digest supplied alongside the downloaded archive. This confirms integrity relative to the matching release digest but does not provide an independent cryptographic signature or guarantee that a compromised release publisher cannot change both files. Do not pipe unreviewed scripts directly into a shell.

## Notes

- Earlier cleanup replaced identified externally derived skill content in the current tree. It does not establish independent authorship, clear ownership or erase historical Git revisions. Complete the [owner review and fresh-repository gate](../CONTENT_PROVENANCE.md) before any repository recreation or further distribution of an uncleared snapshot.
- `cah uninstall` disconnects selected managed tool configuration and restores tracked user backups when the target is free. Older untracked backups require manual recovery. The installed archive and `cah` CLI remain available.
- The bootstrap installs configuration only, not the Claude, Codex, OpenCode, Copilot, or Antigravity applications.
