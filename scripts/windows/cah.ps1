# Code Agent Harness native Windows CLI dispatcher.
[CmdletBinding()]
param([Parameter(ValueFromRemainingArguments = $true)][string[]] $CliArgs = @())
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Show-Usage {
    Write-Host 'Code Agent Harness for Windows'
    Write-Host '  cah version | status'
    Write-Host '  cah setup [--harness NAME | --all | --managed] (WinGet)'
    Write-Host '  cah doctor [--harness NAME | --all] [--verbose]'
    Write-Host '  cah install --harness codex --harness claude [--dry-run]'
    Write-Host '  cah verify [--harness codex | --all] [--skip-cli-check]'
    Write-Host '  cah update [--version vX.Y.Z] [--harness codex | --all] [--add-to-path | --no-path]'
    Write-Host '  cah uninstall --all [--dry-run]'
    Write-Host '  cah skills catalog|profiles|profile|plan ... (read-only references)'
    Write-Host '  cah skills list|check|add|update ...  (optional external skills.sh CLI)'
}
try {
    if ($CliArgs.Count -eq 0 -or $CliArgs[0] -in @('--help', '-h', 'help')) { Show-Usage; exit 0 }
    $command = $CliArgs[0].ToLowerInvariant()
    $stateDir = if ($env:CAH_WINDOWS_STATE_DIR) { $env:CAH_WINDOWS_STATE_DIR } elseif ($env:CAH_WINDOWS_DATA_DIR) {
        Join-Path $env:CAH_WINDOWS_DATA_DIR 'state'
    } elseif ($env:LOCALAPPDATA) { Join-Path $env:LOCALAPPDATA 'CodeAgentHarness\state' } else {
        Join-Path $env:USERPROFILE 'AppData\Local\CodeAgentHarness\state'
    }
    $activeFile = Join-Path $stateDir 'active.json'
    $packageRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
    $marker = Join-Path $packageRoot '.cah-winget-version'
    $packaged = Test-Path -LiteralPath $marker -PathType Leaf
    $active = $null
    if (Test-Path -LiteralPath $activeFile) {
        $active = Get-Content -LiteralPath $activeFile -Raw | ConvertFrom-Json
        if ($active.schemaVersion -ne 1 -or -not $active.activeRoot) { throw 'Invalid active harness state.' }
    }
    $activeIsWinGet = $active -and $active.PSObject.Properties['distribution'] -and $active.distribution -eq 'WinGet'
    if ($packaged) {
        $repo = $packageRoot
        $packageVersion = (Get-Content -LiteralPath $marker -Raw).Trim()
        if ($packageVersion -cnotmatch '^v[0-9]+\.[0-9]+\.[0-9]+$') { throw 'Invalid WinGet package version.' }
        if ($command -eq 'version') { Write-Output $packageVersion; exit 0 }
        . (Join-Path $repo 'scripts\windows\lib\common.ps1')
        $ownsActive = $activeIsWinGet -and [IO.Path]::GetFullPath($active.activeRoot) -ieq $repo
        if ($command -eq 'status') {
            Write-Host "Installed: $packageVersion"
            Write-Host 'Distribution: WinGet'
            if (-not $ownsActive) {
                if ($active) { Write-Host 'Configuration: another installation owns the active source; migrate first' }
                else { Write-Host 'Configuration: not set up (run cah setup)' }
            } else {
                Write-Host "Configured version: $($active.version)"
                $managed = @(Get-CahManagedTools)
                Write-Host "Managed tools: $(if ($managed.Count) { $managed -join ' ' } else { 'none' })"
                if ($active.version -ne $packageVersion) {
                    if ($managed.Count) { Write-Host 'Run cah setup --managed to refresh after upgrade.' }
                    else { Write-Host 'Run cah setup to select tools after upgrade.' }
                }
            }
            exit 0
        }
        if ($command -eq 'update') { throw 'WinGet owns this package; use winget upgrade --id AlonsoVNDev.CodeAgentHarness -e, then cah setup --managed.' }
        if ($command -in @('setup','install')) {
            Assert-CahDistribution -RepoRoot $repo
            $selected = @()
            $all = $false
            $managedOnly = $false
            for ($i = 1; $i -lt $CliArgs.Count; $i++) {
                switch ($CliArgs[$i]) {
                    '--harness' {
                        $i++
                        if ($i -ge $CliArgs.Count) { throw '--harness requires a name' }
                        $selected += $CliArgs[$i]
                    }
                    '--all' { $all = $true }
                    '--managed' { $managedOnly = $true }
                    default { throw "Unknown setup option: $($CliArgs[$i])" }
                }
            }
            if ($managedOnly -and ($all -or $selected.Count)) { throw '--managed cannot be combined with another selection.' }
            if ($managedOnly) {
                if (-not $ownsActive) { throw 'No WinGet configuration; run cah setup first.' }
                $selected = @(Get-CahManagedTools)
                if (-not $selected.Count) { throw 'No managed tools; run cah setup to select tools.' }
            } elseif (-not $all -and -not $selected.Count) {
                . (Join-Path $repo 'scripts\windows\lib\checklist.ps1')
                $selected = @(Select-CahChecklist)
                if (-not $selected.Count) { Write-Host 'Cancelled; no changes made.'; exit 0 }
            }
            $reconcile = $managedOnly -or $all
            if ($ownsActive -and $active.version -ne $packageVersion -and -not $reconcile) {
                if (@(Get-CahManagedTools).Count) {
                    throw 'Package upgraded; run cah setup --managed before adding tools.'
                }
                # No provider anchors remain (e.g. after uninstall). Reconcile shared
                # skills and any stale owned copies through the normal installer.
                $reconcile = $true
            }
            $global:LASTEXITCODE = 0
            & (Join-Path $repo 'scripts\windows\install.ps1') -Harness $selected -All:$all -ReconcileManaged:$reconcile
            if (-not $? -or $LASTEXITCODE -ne 0) { exit 1 }
            exit 0
        }
        if (-not $ownsActive) { throw 'WinGet configuration not set up or owned by another source; run cah setup or migrate first.' }
        if ($command -in @('doctor','verify') -and $active.version -ne $packageVersion) {
            if (@(Get-CahManagedTools).Count) { throw 'Package upgraded; run cah setup --managed before validation.' }
            throw 'Package upgraded; run cah setup to select tools before validation.'
        }
    } else {
        if (-not $active) { throw 'Harness not installed; execute scripts/windows/install.ps1 or bootstrap.ps1.' }
        if ($activeIsWinGet) { throw 'WinGet owns the configuration; invoke its cah.exe launcher.' }
        if ($command -eq 'setup') { throw 'setup is for WinGet; use cah install --harness NAME or --all.' }
        $repo = $active.activeRoot
        if ($command -eq 'version') { Write-Output $active.version; exit 0 }
        . (Join-Path $repo 'scripts\windows\lib\common.ps1')
    }
    if ($command -eq 'status') {
        Write-Host "Active source: $repo"
        Write-Host "Version: $($active.version)"
        Write-Host "State: $stateDir"
        $managed = @(Get-CahManagedTools)
        $display = if ($managed.Count -gt 0) { $managed -join ' ' } else { 'none' }
        Write-Host "Managed tools: $display"
        exit 0
    }
    if ($command -eq 'doctor') {
        $doctor = Join-Path $repo 'scripts\windows\doctor.ps1'
        $arguments = @($CliArgs | Select-Object -Skip 1)
        & $doctor -DoctorArgs $arguments
        exit $LASTEXITCODE
    }
    if ($command -eq 'skills') {
        $community = Join-Path $repo 'scripts\windows\community-skills.ps1'
        if (-not (Test-Path -LiteralPath $community)) { throw "Missing community skills bridge: $community" }
        $arguments = @($CliArgs | Select-Object -Skip 1)
        & $community @arguments
        if (-not $?) { exit 1 }
        exit 0
    }
    if ($command -notin @('install', 'uninstall', 'verify', 'update')) { Show-Usage; exit 2 }
    $harnesses = @()
    $all = $false
    $dry = $false
    $skip = $false
    $version = $null
    $pathChoice = ''
    for ($i = 1; $i -lt $CliArgs.Count; $i++) {
        switch ($CliArgs[$i]) {
            '--harness' {
                $i++
                if ($i -ge $CliArgs.Count) { throw '--harness requires a name' }
                $harnesses += $CliArgs[$i]
            }
            '--all' { $all = $true }
            '--dry-run' { $dry = $true }
            '--skip-cli-check' { $skip = $true }
            { $_ -in @('--add-to-path', '--no-path') } {
                if ($command -ne 'update' -or $pathChoice) { throw 'PATH options apply once to update.' }
                $pathChoice = $_
            }
            '--version' {
                if ($command -ne 'update' -or $null -ne $version) { throw 'Version applies once to update.' }
                $i++
                if ($i -ge $CliArgs.Count) { throw '--version requires vX.Y.Z' }
                $version = $CliArgs[$i]
            }
            default { throw "Unknown option: $($CliArgs[$i])" }
        }
    }
    if ($command -eq 'update' -and ($dry -or $skip)) { throw 'Update does not accept --dry-run or --skip-cli-check.' }
    if (-not $all -and $harnesses.Count -eq 0) {
        if ($command -notin @('update','verify')) { throw 'Specify --harness NAME or --all.' }
        $harnesses = @(Get-CahManagedTools)
        if ($harnesses.Count -eq 0) { throw 'No managed tools detected. Use cah install or specify --harness NAME or --all.' }
        Write-Host "Using managed tools: $($harnesses -join ' ')"
    }
    $script = if ($command -eq 'update') { Join-Path $repo 'scripts\windows\bootstrap.ps1' } else {
        Join-Path $repo "scripts\windows\$command.ps1"
    }
    if (-not (Test-Path -LiteralPath $script)) { throw "Missing native Windows command: $script" }
    $parameters = @{ Harness = $harnesses }
    if ($all) { $parameters['All'] = $true }
    if ($command -eq 'update') {
        if ($null -ne $version) { $parameters['Version'] = $version }
        if ($pathChoice -eq '--add-to-path') { $parameters['AddToPath'] = $true }
        if ($pathChoice -ne '--add-to-path') { $parameters['NoPath'] = $true }
    }
    if ($command -eq 'verify' -and $skip) { $parameters['SkipCliCheck'] = $true }
    if ($command -in @('install', 'uninstall') -and $dry) { $parameters['DryRun'] = $true }
    # Installing another provider from an active release must retain its version.
    $previousRelease = $env:CAH_WINDOWS_RELEASE_VERSION
    try {
        if ($command -eq 'install') { $env:CAH_WINDOWS_RELEASE_VERSION = $active.version }
        & $script @parameters
        if (-not $?) { exit 1 }
    }
    finally { $env:CAH_WINDOWS_RELEASE_VERSION = $previousRelease }
}
catch {
    Write-Error ("cah: " + $_.Exception.Message)
    exit 1
}
