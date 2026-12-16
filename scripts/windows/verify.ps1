# Code Agent Harness native Windows verification. Does not call models or external APIs.
[CmdletBinding()]
param(
    [string[]] $Harness = @(),
    [switch] $All,
    [switch] $SkipCliCheck
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\common.ps1')

try {
    $selected = @(Get-CahSelected -Harness $Harness -All:$All)
    $repo = Get-CahRepoRoot $PSScriptRoot
    $count = Test-CahManagedConfiguration -RepoRoot $repo -Selected $selected
    if (-not $SkipCliCheck) {
        $commands = @{ claude = 'claude'; codex = 'codex'; opencode = 'opencode'; copilot = 'copilot'; antigravity = 'agy' }
        foreach ($name in $selected) {
            if (-not (Get-Command $commands[$name] -ErrorAction SilentlyContinue)) {
                throw "Provider executable not found on PATH: $($commands[$name]); install the tool separately or use -SkipCliCheck to verify portable content only."
            }
        }
    }
    Write-Host "PASS: native Windows installation verified ($count managed paths, $($selected -join ', '))."
}
catch {
    Write-Error ("Windows verification failed: " + $_.Exception.Message)
    exit 1
}
