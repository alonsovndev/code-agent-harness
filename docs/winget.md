# Native Windows — WinGet distribution

The project provides a user-scoped x64 portable ZIP and WinGet manifests. Validate each release with WinGet's security checks enabled before submitting to the community catalog. Public installation requires catalog approval and indexing. The [initial catalog submission](https://github.com/microsoft/winget-pkgs/pull/508730) tracks approval; use the [PowerShell bootstrap](windows.md) if the exact package is not yet listed. Native ARM64 and x86 packages are not provided; WSL2 can use Homebrew instead.

## Public installation (when available)

~~~powershell
winget search --id AlonsoVNDev.CodeAgentHarness -e --source winget
~~~

Continue only if the exact package is listed:

~~~powershell
winget install --id AlonsoVNDev.CodeAgentHarness -e --scope user --source winget
cah version
cah setup
cah status
cah doctor
cah verify
~~~

Open a new terminal if the WinGet command alias is not yet visible. The package contains the actual CLI and source resources, not an installer that downloads another copy. WinGet owns the package and alias. Setup selects tools interactively, or use `cah setup --harness claude --harness codex` or `cah setup --all`. Install/authenticate vendor tools separately. Restart them after setup.

Native Windows uses managed copies rather than Unix symlinks. Configuration is independent of the package directory except generated OpenCode paths. Setup creates the ownership ledger and saves displaced files, not credentials. The package is unsigned; review the publisher and checksum. The launcher runs the bundled script with a process-scoped PowerShell execution-policy override, as documented in [Security policy](../SECURITY.md). Review enterprise policy and signing requirements; never disable security controls or override malware scanning.

## Update and uninstall

~~~powershell
winget upgrade --id AlonsoVNDev.CodeAgentHarness -e
cah setup --managed
cah doctor
cah verify
~~~

If `cah status` reports `Managed tools: none` after an upgrade, run `cah setup` (or `cah setup --harness opencode`) instead of `cah setup --managed`. Selective setup reconciles remaining shared first-party copies and refreshes the configured version; when tools are already managed, refresh them before adding a new tool.

The refresh reconciles managed copies, removed first-party skills and generated configuration. Run it immediately after upgrade; package installation by itself does not refresh copies. `cah update` refuses WinGet-owned packages. Keep the default package location; a moved package is treated as a different source.

~~~powershell
cah uninstall --all --dry-run
cah uninstall --all
cah status
winget uninstall --id AlonsoVNDev.CodeAgentHarness -e --source winget
~~~

Close coding assistants and resolve backup warnings before package removal. The explicit WinGet source is appropriate for packages installed from the public catalog, and avoids unrelated Microsoft Store agreement prompts. For a local-manifest test, use the local product code instead (see maintainer testing below); the public source filter excludes packages registered under DefaultSource. See the [Microsoft uninstall command documentation](https://learn.microsoft.com/en-us/windows/package-manager/winget/uninstall). WinGet uninstall does not run the configuration cleanup automatically. If you remove the package first, reinstall it at its original location and use its CLI to recover; never delete the ledger or vendor configuration wholesale.

## Migrate from standalone or clone

The original installation must remain available until cleanup. These examples assume default native Windows paths.

~~~powershell
Get-Command cah -All
$root = Join-Path $env:LOCALAPPDATA 'CodeAgentHarness'
Get-Content (Join-Path $root 'state\active.json')
Get-Content (Join-Path $root 'state\targets.json')
& (Join-Path $root 'bin\cah.cmd') uninstall --all --dry-run
& (Join-Path $root 'bin\cah.cmd') uninstall --all
~~~

Verify that the ledger has no remaining entries and all tracked backups were restored. Do not continue after an error. Verify that the two launchers are Code Agent Harness files and active.json names the old source. Then archive only those files to unused names:

~~~powershell
$suffix = Get-Date -Format 'yyyyMMdd-HHmmss'
foreach ($name in 'cah.cmd','cah.ps1') {
    $path = Join-Path $root "bin\$name"
    if (Test-Path -LiteralPath $path) {
        Rename-Item -LiteralPath $path -NewName "$name.backup-$suffix"
    }
}
Rename-Item -LiteralPath (Join-Path $root 'state\active.json') -NewName "active.json.backup-$suffix"
~~~

Keep the ledger, old release directories and all backups. If using a clone, use the original checkout to uninstall. Adjust the commands for custom CAH_WINDOWS paths. Review the old standalone PATH entry; remove it only if it is no longer needed, and never remove unrelated PATH entries.

Install WinGet, open a new terminal and run `Get-Command cah -All` and `cah status`. Run `cah setup` only when the WinGet executable is active. For the reverse migration, use WinGet's `cah uninstall --all`, verify an empty ledger, archive the confirmed WinGet active.json, then uninstall the package before running the standalone bootstrap. Older bootstrap versions predate the ownership guard and must not be run over WinGet state.

## Maintainer build and publication

Run on x64 Windows from a clean committed checkout:

~~~powershell
.\scripts\windows\test-winget.ps1
.\scripts\windows\build-winget.ps1 -Version v0.3.2 -OutputDir .\dist
~~~

The build uses git archive with an explicit runtime allowlist, the Windows .NET Framework C# compiler, PowerShell and the ZIP APIs. Archive names use explicit forward slashes and the completed ZIP is checked for unsafe, duplicate and noncanonical paths before its digest is calculated. This avoids the legacy .NET CreateFromDirectory path-separator behavior. See [Microsoft's ZIP path separator documentation](https://learn.microsoft.com/en-us/dotnet/framework/migration-guide/mitigation-ziparchiveentry-fullname-path-separator). It creates the portable executable and resources, the SHA-256 file and three WinGet manifest files in a separate ZIP. The release workflow builds the assets from the approved tag, gates publication on native tests and uploads them to GitHub Releases. The package identifier is proposed, not reserved.

After publication, download and extract the matching manifest ZIP. Verify the SHA-256 and use `winget validate --manifest <manifest-directory>` on a Windows 11 test machine. Test a local-manifest install (requires explicit administrator approval to enable local manifests with `winget settings --enable LocalManifestFiles`), then setup, verify and uninstall:

~~~powershell
winget validate --manifest .\manifest
winget install --manifest .\manifest --scope user
cah setup --harness claude
cah verify
cah uninstall --all
winget uninstall --product-code AlonsoVNDev.CodeAgentHarness__DefaultSource --scope user
~~~
For local installs, confirm the product code in the user's installed-app registration before uninstalling. If prompted about source agreements, review the prompt; alternatively use Windows Settings > Apps > Installed apps to remove the package after CAH configuration cleanup. The disposable hosted CI runner removes its Microsoft Store source to avoid that unrelated prompt; do not remove sources on a user's machine. Restore the previous local-manifest setting after testing. If WinGet reports an archive scan failure, stop and preserve the installer log; do not override the scan or change the package digest. No existing release assets are replaced. Test an actual upgrade once a second version is available. PR CI exercises the executable and simulated package replacement in isolated directories, not a full public-catalog install. After publishing a candidate, run the manually triggered [WinGet published release smoke test](https://github.com/alonsovndev/code-agent-harness/actions/workflows/winget-release-smoke.yml) with its release tag. This separately tests the actual WinGet local-manifest download, archive scan, command alias, setup, verification and uninstall on a Windows runner. Do not substitute that runner for testing the current Windows 11 client on a real machine.

Submit the three manifests via a reviewed PR to [microsoft/winget-pkgs](https://github.com/microsoft/winget-pkgs), under `manifests/a/AlonsoVNDev/CodeAgentHarness/<version>/`. Complete the [content and contribution policy](../CONTENT_PROVENANCE.md). Check identifier availability, current Microsoft validation requirements and required submission schema before submission. The builder emits schema 1.10.0 with matching schema headers for local installation and strict validation on WinGet 1.11 (the hosted Windows runner). The public catalog has a separate schema policy: Microsoft currently accepts 1.12.0 and recommends 1.28.0. Before submitting, prepare separate copies of all three manifests using an accepted schema and matching headers, keep the published installer URL and SHA-256 unchanged, and validate with a client that embeds the chosen schema. Do not replace published release assets or suppress validation warnings. See the [catalog validation guide](https://github.com/microsoft/winget-pkgs/blob/master/doc/ValidationFailureGuide.md). Include versioned license and privacy URLs and publisher support URL generated by the builder. Follow Microsoft's [first-time contributor checklist](https://github.com/microsoft/winget-pkgs/blob/master/doc/FirstContribution.md) and personally complete any required CLA. Do not grant cross-repository automation credentials or automatically submit without owner review. Public install becomes available only after approval and indexing.

See [Microsoft manifest documentation](https://learn.microsoft.com/windows/package-manager/package/manifest) and [submission guide](https://learn.microsoft.com/windows/package-manager/package/repository).
