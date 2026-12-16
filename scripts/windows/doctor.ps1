# Code Agent Harness native Windows read-only diagnostics.
[CmdletBinding()]
param([Parameter(ValueFromRemainingArguments = $true)][string[]] $DoctorArgs = @())
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Show-DoctorUsage {
    Write-Host 'Usage: cah doctor [--harness NAME]... [--all] [--verbose]'
}
$supported = @('claude','codex','opencode','copilot','antigravity')
$selected = @()
$all = $false
$detailsEnabled = $false
for ($i = 0; $i -lt $DoctorArgs.Count; $i++) {
    switch ($DoctorArgs[$i]) {
        '--harness' {
            $i++
            if ($i -ge $DoctorArgs.Count -or $DoctorArgs[$i] -notin $supported) { Show-DoctorUsage; exit 2 }
            $selected += $DoctorArgs[$i].ToLowerInvariant()
        }
        '--all' { $all = $true }
        '--verbose' { $detailsEnabled = $true }
        { $_ -in @('--help','-h') } { Show-DoctorUsage; exit 0 }
        default { Show-DoctorUsage; exit 2 }
    }
}

$failures = 0
$warnings = 0
Write-Host 'Code Agent Harness doctor (read-only)'
Write-Host 'Platform: Windows'
try {
    . (Join-Path $PSScriptRoot 'lib\common.ps1')
    $repo = Get-CahRepoRoot $PSScriptRoot
    $active = Get-CahActive
    if ([IO.Path]::GetFullPath($active.activeRoot) -ine $repo) { throw 'Active source does not match this installation.' }
    Write-Host "Installed: $($active.version)"
    if (Get-CahWinGetVersion $repo) { Write-Host 'Distribution: WinGet' }
    Write-Host "Configuration: $repo"
    $managed = @(Get-CahManagedTools)
} catch {
    Write-Host 'FAIL active source or ownership ledger missing, invalid or unreadable. Review the installation and preserve the ledger.'
    exit 1
}
$display = if ($managed.Count -gt 0) { $managed -join ' ' } else { 'none' }
Write-Host "Managed tools: $display"
if ($all) { $selected = $supported }
if ($selected.Count -eq 0) { $selected = $managed }

$bin = Get-CahBinDir
$launcher = Get-Command cah -ErrorAction SilentlyContinue | Select-Object -First 1
$expected = @((Join-Path $bin 'cah.cmd'), (Join-Path $bin 'cah.ps1'))
$packageVersion = Get-CahWinGetVersion $repo
$resolvedLauncher = if ($launcher) { $launcher.Source } else { '' }
if ($packageVersion) {
    $expected = @((Join-Path $repo 'cah.exe'))
    if ($resolvedLauncher -and (Test-Path -LiteralPath $resolvedLauncher -PathType Leaf)) {
        $item = Get-Item -LiteralPath $resolvedLauncher -Force
        if ($item.PSObject.Properties['Target'] -and $item.Target) { $resolvedLauncher = @($item.Target)[0] }
    }
}
if ($launcher -and $resolvedLauncher -in $expected) {
    Write-Host 'PASS cah launcher on PATH'
} else {
    Write-Host "WARN cah launcher not resolved to the expected distribution; inspect PATH or invoke the managed launcher directly."
    $warnings++
}
foreach ($optional in @('git','python','skills')) {
    if (Get-Command $optional -ErrorAction SilentlyContinue) { Write-Host "INFO optional ${optional}: available" }
    else { Write-Host "INFO optional ${optional}: not found (some workflows may require it)" }
}
if ($selected.Count -eq 0) {
    Write-Host 'FAIL No managed tools detected. Use cah install --harness NAME, or select a tool explicitly for diagnosis.'
    $failures++
}
$commands = @{ claude = 'claude'; codex = 'codex'; opencode = 'opencode'; copilot = 'copilot'; antigravity = 'agy' }
foreach ($tool in $supported) {
    if ($tool -notin $selected) {
        if ($tool -in $managed) { Write-Host "INFO ${tool}: not selected" }
        else { Write-Host "INFO ${tool}: not managed" }
        continue
    }
    $cli = $commands[$tool]
    if (Get-Command $cli -ErrorAction SilentlyContinue) {
        Write-Host "PASS $tool executable ($cli)"
    } else {
        Write-Host "FAIL $tool executable ($cli) not found on PATH; install the vendor CLI separately."
        $failures++
    }
    try {
        $count = Test-CahManagedConfiguration -RepoRoot $repo -Selected @($tool)
        Write-Host "PASS $tool configuration"
        if ($detailsEnabled) { Write-Host "  $count managed paths verified" }
    } catch {
        Write-Host "FAIL $tool configuration"
        Write-Host "  $($_.Exception.Message)"
        Write-Host "Review the affected paths and preserve local edits before reinstalling $tool."
        $failures++
    }
}
if ($failures -gt 0) {
    Write-Host "Doctor: $failures blocking issue(s), $warnings warning group(s)."
    exit 1
}
Write-Host "Doctor: no blocking issues ($warnings warning group(s))."
exit 0
