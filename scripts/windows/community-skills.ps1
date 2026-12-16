# Code Agent Harness bridge to the independently installed skills.sh CLI.
[CmdletBinding()]
param([Parameter(ValueFromRemainingArguments = $true)][string[]] $SkillArgs)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))

function Show-SkillUsage {
    Write-Host 'Usage:'
    Write-Host '  cah skills catalog | profiles | profile NAME'
    Write-Host '  cah skills plan NAME --agent NAME [--scope global|project]'
    Write-Host '  cah skills list --global|--project [--agent NAME]...'
    Write-Host '  cah skills check'
    Write-Host '  cah skills add SOURCE --skill NAME --global|--project --agent NAME [--agent NAME]... [--dry-run]'
    Write-Host '  cah skills update NAME --global|--project [--dry-run]'
    Write-Host 'Agents: claude, codex, opencode, copilot, antigravity'
}
function Map-SkillAgent {
    param([string] $Name)
    switch -CaseSensitive ($Name) {
        'claude' { return 'claude-code' }
        'claude-code' { return 'claude-code' }
        'codex' { return 'codex' }
        'opencode' { return 'opencode' }
        'copilot' { return 'github-copilot' }
        'github-copilot' { return 'github-copilot' }
        'antigravity' { return 'antigravity' }
        default { throw "Unsupported agent: $Name" }
    }
}
function Assert-CommunitySkill {
    param([string] $Name)
    if ($Name -cnotmatch '^[a-z0-9][a-z0-9._-]*$') {
        throw "Skill name must be a literal lowercase name (no wildcards): $Name"
    }
    foreach ($relative in @("skills\$Name", "adapters\codex\skills\$Name")) {
        if (Test-Path -LiteralPath (Join-Path $repo $relative) -PathType Container) {
            throw "Refusing to manage first-party skill '$Name' through skills.sh"
        }
    }
}

try {
    if ($null -eq $SkillArgs -or $SkillArgs.Count -eq 0) { Show-SkillUsage; exit 2 }
    if ($SkillArgs[0] -in @('-h', '--help', 'help')) { Show-SkillUsage; exit 0 }

    $action = $SkillArgs[0]
    if ($action -cin @('catalog', 'profiles', 'profile', 'plan')) {
        $catalog = Join-Path $PSScriptRoot 'community-catalog.ps1'
        & $catalog @SkillArgs
        if (-not $?) { exit 2 }
        exit 0
    }
    if ($action -cnotin @('list', 'check', 'add', 'update')) { throw "Unknown skills action: $action" }
    $scope = ''
    $sourceName = ''
    $skillName = ''
    $agents = @()
    $dry = $false
    for ($i = 1; $i -lt $SkillArgs.Count; $i++) {
        $token = $SkillArgs[$i]
        switch -CaseSensitive ($token) {
            '--global' {
                if ($scope) { throw 'Specify exactly one scope: --global or --project' }
                $scope = 'global'
            }
            '--project' {
                if ($scope) { throw 'Specify exactly one scope: --global or --project' }
                $scope = 'project'
            }
            '--agent' {
                if ($action -cnotin @('list', 'add')) { throw '--agent only applies to list or add' }
                $i++
                if ($i -ge $SkillArgs.Count) { throw '--agent requires a name' }
                $agents += (Map-SkillAgent $SkillArgs[$i])
            }
            '--skill' {
                if ($action -cne 'add') { throw '--skill only applies to add' }
                $i++
                if ($i -ge $SkillArgs.Count -or $skillName) { throw 'Add requires exactly one --skill NAME' }
                $skillName = $SkillArgs[$i]
            }
            '--dry-run' {
                if ($action -cnotin @('add', 'update')) { throw '--dry-run only applies to add or update' }
                $dry = $true
            }
            default {
                if ($token.StartsWith('-')) { throw "Unknown option: $token" }
                if ($action -cnotin @('add', 'update') -or $sourceName) { throw "Unexpected positional argument: $token" }
                $sourceName = $token
            }
        }
    }

    $upstream = @()
    switch -CaseSensitive ($action) {
        'list' {
            if (-not $scope) { throw 'List requires --global or --project' }
            $upstream = @('list')
            if ($scope -eq 'global') { $upstream += '-g' }
            foreach ($agent in $agents) { $upstream += @('-a', $agent) }
        }
        'check' {
            if ($scope -or $agents.Count) { throw 'Check uses upstream read-only default scope and accepts no options' }
            $upstream = @('check')
        }
        'add' {
            if (-not $scope -or -not $sourceName -or -not $skillName -or $agents.Count -eq 0) {
                throw 'Add requires SOURCE, --skill NAME, --global|--project, and --agent NAME'
            }
            Assert-CommunitySkill $skillName
            $upstream = @('add', $sourceName, '--skill', $skillName, $(if ($scope -eq 'global') { '-g' } else { '-p' }))
            foreach ($agent in $agents) { $upstream += @('-a', $agent) }
            $upstream += '--audit'
        }
        'update' {
            if (-not $scope -or -not $sourceName -or $agents.Count) {
                throw 'Update requires a single skill name and --global|--project'
            }
            Assert-CommunitySkill $sourceName
            $upstream = @('update', $sourceName, $(if ($scope -eq 'global') { '-g' } else { '-p' }))
        }
    }

    if ($dry) {
        Write-Host ('Would run third-party CLI: skills ' + ($upstream -join ' '))
        exit 0
    }

    # Prefer the native npm cmd shim to avoid PowerShell execution-policy issues.
    $external = Get-Command -Name 'skills.cmd' -CommandType Application -ErrorAction SilentlyContinue
    if (-not $external) {
        $external = Get-Command -Name 'skills' -CommandType Application -ErrorAction SilentlyContinue
    }
    if (-not $external) {
        throw 'skills.sh CLI not found. Install it separately (Node.js 22.20+): npm install -g skills'
    }
    if ($action -in @('add', 'update')) {
        Write-Host 'Third-party operation: review source, license, scripts, permissions and audit findings.'
    }
    & $external.Source @upstream
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
catch {
    Write-Error ("Community skills: " + $_.Exception.Message)
    exit 2
}
