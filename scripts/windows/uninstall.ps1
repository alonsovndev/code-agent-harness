# Code Agent Harness native Windows safe uninstall.
[CmdletBinding()]
param(
    [string[]] $Harness = @(),
    [switch] $All,
    [switch] $DryRun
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
    # Only -All removes the shared ~/.agents/skills copy; selective uninstall keeps it.
    Convert-CahLegacySkillRoots -RepoRoot $repo -Selected $selected -State $state -DryRun ([bool]$DryRun) -IncludeShared ([bool]$All)
    $specs = @(Get-CahSpecs -RepoRoot $repo -Selected $selected -IncludeShared ([bool]$All))
    if ($packageVersion -and $All) {
        # Include owned copies of skills removed from a newer package version.
        $specs = @($state.entries)
    }
    Assert-CahPlanSafe -Specs $specs -State $state -Removing $true
    [array]::Reverse($specs)
    foreach ($spec in $specs) {
        Uninstall-CahSpec -Spec $spec -State $state -DryRun ([bool]$DryRun)
    }
    Write-Host ("Uninstall complete ({0}). Tracked user backups were restored where present." -f $(if ($DryRun) { 'dry run' } else { 'native Windows' }))
}
catch {
    Write-Error ("Windows uninstall failed: " + $_.Exception.Message)
    exit 1
}
