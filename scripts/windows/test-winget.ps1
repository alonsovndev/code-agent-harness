# Exercise real x64 executable and packaged configuration against isolated state.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$work = Join-Path ([IO.Path]::GetTempPath()) ("cah-winget-test-" + [guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $work)
$envNames = @('CAH_WINDOWS_USER_HOME','CAH_WINDOWS_DATA_DIR','CAH_WINDOWS_STATE_DIR','CAH_WINDOWS_BIN_DIR')
$saved = @{}
foreach ($name in $envNames) { $saved[$name] = [Environment]::GetEnvironmentVariable($name, 'Process') }
function Assert-Cah($condition, $message) { if (-not $condition) { throw "FAIL: $message" }; Write-Host "PASS: $message" }
function Run-Cah([string[]] $Arguments) {
    & $exe @Arguments
    if ($LASTEXITCODE -ne 0) { throw "CLI failed: $Arguments ($LASTEXITCODE)" }
}
function Expect-Failure([string[]] $Arguments) {
    $previousPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        & $exe @Arguments 2>&1 | Out-Host
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $previousPreference }
    Assert-Cah ($code -ne 0) "refuses $Arguments"
}
try {
    $env:CAH_WINDOWS_USER_HOME = Join-Path $work 'user home'
    $env:CAH_WINDOWS_DATA_DIR = Join-Path $work 'data'
    $env:CAH_WINDOWS_STATE_DIR = Join-Path $work 'state'
    $env:CAH_WINDOWS_BIN_DIR = Join-Path $work 'old launcher'
    $package = Join-Path $work 'package with spaces'
    $assets = Join-Path $work 'assets'
    # Protect the standalone bootstrap's independently downloadable checklist from drift.
    $bootstrapSource = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'bootstrap.ps1') -Raw
    $checklistSource = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'lib\checklist.ps1') -Raw
    $pattern = '(?ms)^function Select-CahChecklist \{.*?^\}'
    Assert-Cah ([regex]::Match($bootstrapSource, $pattern).Value -ceq [regex]::Match($checklistSource, $pattern).Value) 'package and bootstrap checklist parity'
    . (Join-Path $PSScriptRoot 'lib\package-zip.ps1')
    # Reproduce the reported v0.3.0 defect without using or installing that ZIP.
    $bad = Join-Path $work 'backslash-fixture.zip'
    $badZip = [IO.Compression.ZipFile]::Open($bad, [IO.Compression.ZipArchiveMode]::Create)
    try { [void]$badZip.CreateEntry('scripts\windows\cah.ps1') } finally { $badZip.Dispose() }
    $rejectedArchive = $false
    try { Assert-CahPackageZip -Path $bad } catch { $rejectedArchive = $true }
    Assert-Cah $rejectedArchive 'reject ZIP entry with Windows path separators'
    foreach ($name in @('../outside.txt','/absolute.txt','C:/drive.txt','a//b.txt','a/./b.txt','a/../b.txt')) {
        $invalid = $false
        try { Assert-CahZipEntryName $name } catch { $invalid = $true }
        Assert-Cah $invalid "reject unsafe ZIP path: $name"
    }
    foreach ($pair in @(@('Folder/file.txt','folder/FILE.txt'), @('a','a/b.txt'))) {
        $conflictPath = Join-Path $work ("conflict-" + [guid]::NewGuid().ToString('N') + '.zip')
        $conflict = [IO.Compression.ZipFile]::Open($conflictPath, [IO.Compression.ZipArchiveMode]::Create)
        try { foreach ($name in $pair) { [void]$conflict.CreateEntry($name) } } finally { $conflict.Dispose() }
        $invalid = $false
        try { Assert-CahPackageZip -Path $conflictPath } catch { $invalid = $true }
        Assert-Cah $invalid "reject colliding ZIP paths: $($pair -join ', ')"
    }
    $builder = Join-Path $PSScriptRoot 'build-winget.ps1'
    & $builder -Version v0.0.1 -OutputDir $assets
    & $builder -Version v0.0.2 -OutputDir $assets
    foreach ($asset in @(Get-ChildItem -LiteralPath $assets -Filter '*.zip')) {
        Assert-CahPackageZip -Path $asset.FullName
        Write-Host "PASS: canonical ZIP entry names: $($asset.Name)"
    }
    $runtimeZip = [IO.Compression.ZipFile]::OpenRead((Join-Path $assets 'code-agent-harness-v0.0.1-windows-x64.zip'))
    try {
        $names = @($runtimeZip.Entries | ForEach-Object FullName)
        foreach ($required in @('cah.exe','.cah-winget-version','LICENSE','THIRD_PARTY_NOTICES.md','CONTENT_PROVENANCE.md','PRIVACY.md','SECURITY.md','scripts/windows/cah.ps1','scripts/windows/lib/common.ps1','scripts/windows/lib/checklist.ps1','catalog/community-skills.json','instructions/AGENTS.md')) {
            Assert-Cah ($names -ccontains $required) "runtime ZIP contains $required"
        }
        Assert-Cah (@($names | Where-Object { $_ -match '^(\.github/|packaging/|scripts/windows/(test-|build-))' }).Count -eq 0) 'ZIP excludes development-only files'
    } finally { $runtimeZip.Dispose() }
    Expand-Archive -LiteralPath (Join-Path $assets 'code-agent-harness-v0.0.1-windows-x64.zip') -DestinationPath $package
    $exe = Join-Path $package 'cah.exe'
    Assert-Cah ((& $exe version) -eq 'v0.0.1') 'package version before setup'
    $status = Run-Cah @('status') | Out-String
    Assert-Cah ($status.Contains('Distribution: WinGet') -and $status.Contains('not set up')) 'status before setup'
    Assert-Cah (-not (Test-Path -LiteralPath $env:CAH_WINDOWS_STATE_DIR)) 'read-only package commands create no state'
    # Exercise the package executable through a link when supported on the runner.
    $links = Join-Path $work 'links'
    [void](New-Item -ItemType Directory -Path $links)
    $alias = Join-Path $links 'cah.exe'
    try { [void](New-Item -ItemType SymbolicLink -Path $alias -Target $exe -ErrorAction Stop) }
    catch { Write-Host 'Alias creation unavailable on runner; direct launcher tested.' }
    if (Test-Path -LiteralPath $alias) { Assert-Cah ((& $alias version) -eq 'v0.0.1') 'symlink launcher resolves package source' }
    $original = Join-Path $env:CAH_WINDOWS_USER_HOME '.claude\AGENTS.md'
    [void](New-Item -ItemType Directory -Force -Path (Split-Path -Parent $original))
    Set-Content -LiteralPath $original -Value 'user instructions'
    [void](New-Item -ItemType Directory -Path $env:CAH_WINDOWS_BIN_DIR)
    $shadow = Join-Path $env:CAH_WINDOWS_BIN_DIR 'cah.cmd'
    Set-Content -LiteralPath $shadow -Value 'foreign launcher'
    Expect-Failure @('setup','--harness','claude')
    Assert-Cah ((Get-Content -LiteralPath $shadow -Raw).Trim() -eq 'foreign launcher') 'shadow launcher preserved'
    Remove-Item -LiteralPath $shadow
    [void](New-Item -ItemType Directory -Path $env:CAH_WINDOWS_STATE_DIR)
    $active = Join-Path $env:CAH_WINDOWS_STATE_DIR 'active.json'
    @{schemaVersion=1; activeRoot=$work; version='v0.2.0'} | ConvertTo-Json | Set-Content -LiteralPath $active
    Expect-Failure @('setup','--harness','claude')
    Remove-Item -LiteralPath $active
    $retired = Join-Path $package 'skills\cah-retired-fixture'
    [void](New-Item -ItemType Directory -Path $retired)
    Set-Content -LiteralPath (Join-Path $retired 'SKILL.md') -Value 'retired test skill'
    $community = Join-Path $env:CAH_WINDOWS_USER_HOME '.claude\skills\unrelated-community\SKILL.md'
    [void](New-Item -ItemType Directory -Force -Path (Split-Path -Parent $community))
    Set-Content -LiteralPath $community -Value 'external skill'
    Run-Cah @('setup','--harness','claude','--harness','opencode')
    $retiredCopy = Join-Path $env:CAH_WINDOWS_USER_HOME '.claude\skills\cah-retired-fixture\SKILL.md'
    Assert-Cah (Test-Path -LiteralPath $retiredCopy) 'old package skill copied'
    Run-Cah @('verify','--skip-cli-check')
    $catalog = Run-Cah @('skills','catalog') | Out-String
    Assert-Cah ($catalog.Contains('pbakaus/impeccable')) 'runtime archive includes usable community catalog'
    Assert-Cah (-not (Test-Path -LiteralPath (Join-Path $env:CAH_WINDOWS_BIN_DIR 'cah.cmd'))) 'no standalone launcher written'
    Expect-Failure @('update')
    # Simulate replacement of the package root without changing user configuration.
    Remove-Item -LiteralPath $package -Recurse -Force
    Expand-Archive -LiteralPath (Join-Path $assets 'code-agent-harness-v0.0.2-windows-x64.zip') -DestinationPath $package
    Assert-Cah ((& $exe version) -eq 'v0.0.2') 'package upgrade changes version'
    Expect-Failure @('verify','--skip-cli-check')
    Expect-Failure @('setup','--harness','codex')
    $status = Run-Cah @('status') | Out-String
    Assert-Cah ($status.Contains('Configured version: v0.0.1') -and $status.Contains('Managed tools: claude opencode') -and $status.Contains('cah setup --managed')) 'selective setup cannot skip refresh of existing providers'
    $originalRetired = Get-Content -LiteralPath $retiredCopy -Raw
    Add-Content -LiteralPath $retiredCopy -Value 'user modification'
    Expect-Failure @('setup','--managed')
    Assert-Cah ((Get-Content -LiteralPath $retiredCopy -Raw).Contains('user modification')) 'refresh preserves edited retired skill'
    [IO.File]::WriteAllText($retiredCopy, $originalRetired, [Text.Encoding]::ASCII)
    Run-Cah @('setup','--managed')
    Run-Cah @('verify','--skip-cli-check')
    Assert-Cah (-not (Test-Path -LiteralPath $retiredCopy)) 'refresh removes retired owned skill'
    Assert-Cah (Test-Path -LiteralPath $community) 'refresh preserves community skill'
    $status = Run-Cah @('status') | Out-String
    Assert-Cah ($status.Contains('Configured version: v0.0.2') -and $status.Contains('Managed tools: claude opencode')) 'refresh preserves managed selection'
    $repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
    $rejected = $false
    $global:LASTEXITCODE = 0
    try {
        & (Join-Path $repo 'scripts\windows\install.ps1') -Harness codex -DryRun 2>&1 | Out-Null
        $rejected = $LASTEXITCODE -ne 0
    } catch { $rejected = $true }
    Assert-Cah $rejected 'standalone install refuses WinGet ownership'
    Run-Cah @('uninstall','--all','--dry-run')
    Run-Cah @('uninstall','--all')
    Assert-Cah ((Get-Content -LiteralPath $original -Raw).Trim() -eq 'user instructions') 'uninstall restores original config'
    $ledger = Get-Content -LiteralPath (Join-Path $env:CAH_WINDOWS_STATE_DIR 'targets.json') -Raw | ConvertFrom-Json
    Assert-Cah (@($ledger.entries).Count -eq 0) 'uninstall clears ownership ledger'
    Assert-Cah (Test-Path -LiteralPath $community) 'uninstall preserves community skill'
    # Regression: an upgrade after uninstalling every tool leaves an older
    # active source but no provider anchors. Selective setup must recover it.
    & $builder -Version v0.0.3 -OutputDir $assets
    Remove-Item -LiteralPath $package -Recurse -Force
    Expand-Archive -LiteralPath (Join-Path $assets 'code-agent-harness-v0.0.3-windows-x64.zip') -DestinationPath $package
    $status = Run-Cah @('status') | Out-String
    Assert-Cah ($status.Contains('Installed: v0.0.3') -and $status.Contains('Configured version: v0.0.2') -and $status.Contains('Managed tools: none') -and $status.Contains('Run cah setup to select tools after upgrade.')) 'empty upgrade state gives actionable setup guidance'
    Expect-Failure @('setup','--managed')
    Run-Cah @('setup','--harness','opencode')
    Run-Cah @('verify','--skip-cli-check')
    $status = Run-Cah @('status') | Out-String
    Assert-Cah ($status.Contains('Configured version: v0.0.3') -and $status.Contains('Managed tools: opencode')) 'selective setup recovers empty upgrade state'
    Assert-Cah (Test-Path -LiteralPath $community) 'empty upgrade preserves unrelated community skill'
    # Also cover selective uninstall, which retains shared first-party skills.
    Run-Cah @('uninstall','--harness','opencode')
    $ledger = Get-Content -LiteralPath (Join-Path $env:CAH_WINDOWS_STATE_DIR 'targets.json') -Raw | ConvertFrom-Json
    Assert-Cah (@($ledger.entries).Count -gt 0) 'selective uninstall retains shared ownership'
    $status = Run-Cah @('status') | Out-String
    Assert-Cah ($status.Contains('Managed tools: none')) 'no providers remain after selective uninstall'
    # Simulate the older active version in this isolated fixture.
    $activeState = Get-Content -LiteralPath $active -Raw | ConvertFrom-Json
    $activeState.version = 'v0.0.2'
    $activeState | ConvertTo-Json | Set-Content -LiteralPath $active
    Run-Cah @('setup','--harness','opencode')
    Run-Cah @('verify','--skip-cli-check')
    $status = Run-Cah @('status') | Out-String
    Assert-Cah ($status.Contains('Configured version: v0.0.3') -and $status.Contains('Managed tools: opencode')) 'selective setup reconciles shared-only upgrade state'
    Run-Cah @('uninstall','--all')
    Assert-Cah ((Get-Content -LiteralPath $original -Raw).Trim() -eq 'user instructions') 'recovery preserves original user configuration'
    Assert-Cah (Test-Path -LiteralPath $community) 'recovery cleanup preserves community skill'
    Remove-Item -LiteralPath $package -Recurse -Force
    $manifest = Join-Path $work 'manifest'
    Expand-Archive -LiteralPath (Join-Path $assets 'code-agent-harness-v0.0.2-winget-manifests.zip') -DestinationPath $manifest
    $installer = Get-Content -LiteralPath (Join-Path $manifest 'AlonsoVNDev.CodeAgentHarness.installer.yaml') -Raw
    $locale = Get-Content -LiteralPath (Join-Path $manifest 'AlonsoVNDev.CodeAgentHarness.locale.en-US.yaml') -Raw
    Assert-Cah ($locale.Contains('License: MIT')) 'manifest MIT license'
    Assert-Cah ($locale.Contains('https://github.com/alonsovndev/code-agent-harness/blob/v0.0.2/LICENSE')) 'versioned license URL'
    Assert-Cah ($locale.Contains('https://github.com/alonsovndev/code-agent-harness/blob/v0.0.2/PRIVACY.md')) 'versioned privacy URL'
    Assert-Cah ($locale.Contains('PublisherSupportUrl: https://github.com/alonsovndev/code-agent-harness/issues')) 'support URL'
    foreach ($kind in @('version','installer','defaultLocale')) {
        $file = switch ($kind) {
            'version' { 'AlonsoVNDev.CodeAgentHarness.yaml' }
            'installer' { 'AlonsoVNDev.CodeAgentHarness.installer.yaml' }
            'defaultLocale' { 'AlonsoVNDev.CodeAgentHarness.locale.en-US.yaml' }
        }
        $body = Get-Content -LiteralPath (Join-Path $manifest $file) -Raw
        $header = '# yaml-language-server: $schema=https://aka.ms/winget-manifest.' + $kind + '.1.12.0.schema.json'
        Assert-Cah ($body.StartsWith($header, [StringComparison]::Ordinal)) "schema header for $kind"
        Assert-Cah ($body -match '(?m)^ManifestVersion: 1\.12\.0\s*
    }
    $hash = (Get-FileHash -LiteralPath (Join-Path $assets 'code-agent-harness-v0.0.2-windows-x64.zip')).Hash
    Assert-Cah ($installer.Contains($hash)) 'manifest digest matches portable ZIP'
    Assert-Cah ($installer -notmatch '(?m)^\s*Scope\s*:') 'portable manifest omits unsupported Scope field'
    $clientAvailable = $false
    if (Get-Command winget.exe -ErrorAction SilentlyContinue) {
        try {
            & winget.exe --version | Out-Host
            $clientAvailable = $LASTEXITCODE -eq 0
        } catch { Write-Host 'WinGet executable is not runnable on this runner.' }
    }
    if ($clientAvailable) {
        & winget.exe validate --manifest $manifest
        Assert-Cah ($LASTEXITCODE -eq 0) 'WinGet manifest validation'
    } else { Write-Host 'WinGet client not available; catalog/client testing remains a release-owner gate.' }
} finally {
    foreach ($name in $envNames) { [Environment]::SetEnvironmentVariable($name, $saved[$name], 'Process') }
    Remove-Item -LiteralPath $work -Recurse -Force
}
exit 0
) "manifest schema version for $kind"
    }
    $hash = (Get-FileHash -LiteralPath (Join-Path $assets 'code-agent-harness-v0.0.2-windows-x64.zip')).Hash
    Assert-Cah ($installer.Contains($hash)) 'manifest digest matches portable ZIP'
    Assert-Cah ($installer -notmatch '(?m)^\s*Scope\s*:') 'portable manifest omits unsupported Scope field'
    $clientAvailable = $false
    if (Get-Command winget.exe -ErrorAction SilentlyContinue) {
        try {
            & winget.exe --version | Out-Host
            $clientAvailable = $LASTEXITCODE -eq 0
        } catch { Write-Host 'WinGet executable is not runnable on this runner.' }
    }
    if ($clientAvailable) {
        & winget.exe validate --manifest $manifest
        Assert-Cah ($LASTEXITCODE -eq 0) 'WinGet manifest validation'
    } else { Write-Host 'WinGet client not available; catalog/client testing remains a release-owner gate.' }
} finally {
    foreach ($name in $envNames) { [Environment]::SetEnvironmentVariable($name, $saved[$name], 'Process') }
    Remove-Item -LiteralPath $work -Recurse -Force
}
exit 0
