# Code Agent Harness native Windows installer.
[CmdletBinding()]
param(
    [string[]] $Harness = @(),
    [switch] $All,
    [switch] $DryRun,
    [switch] $ReconcileManaged
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\common.ps1')

try {
    $selected = @(Get-CahSelected -Harness $Harness -All:$All)
    $repo = Get-CahRepoRoot $PSScriptRoot
    Assert-CahDistribution -RepoRoot $repo
    $packageVersion = Get-CahWinGetVersion $repo
    $state = Read-CahState
    if ($packageVersion -and (Test-Path -LiteralPath (Join-Path (Get-CahStateDir) 'active.json'))) {
        $current = Get-CahActive
        if ($current.version -ne $packageVersion -and -not $ReconcileManaged) {
            throw 'Package upgraded; refresh all managed tools before adding tools.'
        }
    }
    Convert-CahLegacySkillRoots -RepoRoot $repo -Selected $selected -State $state -DryRun ([bool]$DryRun)
    $specs = @(Get-CahSpecs -RepoRoot $repo -Selected $selected)
    Assert-CahPlanSafe -Specs $specs -State $state
    # A complete WinGet refresh may remove stale first-party skill copies.
    $stale = @()
    if ($ReconcileManaged) {
        if (-not $packageVersion) { throw 'ReconcileManaged is reserved for WinGet.' }
        $managed = @(Get-CahManagedTools)
        if (@($managed | Where-Object { $_ -notin $selected }).Count) { throw 'Refresh must include all managed tools.' }
        $desired = @($specs | ForEach-Object { $_.target })
        $homeRoot = Get-CahHome
        $skillRoots = @('.agents\skills','.claude\skills','.codex\skills','.copilot\skills','.gemini\config\skills') | ForEach-Object { Join-Path $homeRoot $_ }
        $stale = @($state.entries | Where-Object { $_.target -notin $desired -and (Split-Path -Parent $_.target) -in $skillRoots })
    } elseif ('codex' -in $selected) {
        # The retired review-design workflow used an individual managed Codex copy.
        # Other stale copies are not inferred from names or removed here.
        $retired = Join-Path (Get-CahHome) '.codex\skills\review-design'
        if ($retired -notin @($specs | ForEach-Object { $_.target })) {
            $stale = @($state.entries | Where-Object { $_.target -ieq $retired })
        }
    }
    Assert-CahPlanSafe -Specs $stale -State $state -Removing $true
    # Record initial package ownership before copying so interrupted setup is recoverable.
    if ($packageVersion -and -not $DryRun -and -not (Test-Path -LiteralPath (Join-Path (Get-CahStateDir) 'active.json'))) {
        Set-CahActive -RepoRoot $repo -Version $packageVersion -Distribution WinGet
    }
    foreach ($spec in $specs) {
        Install-CahSpec -Spec $spec -State $state -DryRun ([bool]$DryRun)
    }
    foreach ($spec in $stale) { Uninstall-CahSpec -Spec $spec -State $state -DryRun ([bool]$DryRun) }
    if (-not $DryRun -and $packageVersion) {
        Set-CahActive -RepoRoot $repo -Version $packageVersion -Distribution WinGet
    } elseif (-not $DryRun) {
        $version = $(if ($env:CAH_WINDOWS_RELEASE_VERSION) { $env:CAH_WINDOWS_RELEASE_VERSION } else { 'development' })
        Install-CahLauncher -RepoRoot $repo
        Set-CahActive -RepoRoot $repo -Version $version
    }
    Write-Host ("Install complete ({0}). Verify: cah verify --harness {1}" -f $(if ($DryRun) { 'dry run' } else { 'native Windows' }), ($selected -join ' --harness '))
    if ('opencode' -in $selected) { Write-Host 'Restart OpenCode to reload its configuration.' }
}
catch {
    Write-Error ("Windows installation failed: " + $_.Exception.Message)
    exit 1
}
