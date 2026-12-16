# Read-only technology profiles and third-party skill catalog (no Python required).
[CmdletBinding()]
param([Parameter(ValueFromRemainingArguments = $true)][string[]] $CatalogArgs)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))

function Resolve-CatalogAgent {
    param([string] $Name)
    switch -CaseSensitive ($Name) {
        'claude' { return 'claude' }
        'claude-code' { return 'claude' }
        'codex' { return 'codex' }
        'opencode' { return 'opencode' }
        'copilot' { return 'copilot' }
        'github-copilot' { return 'copilot' }
        'antigravity' { return 'antigravity' }
        default { throw "Unsupported agent: $Name" }
    }
}

try {
    if ($null -eq $CatalogArgs -or $CatalogArgs.Count -eq 0) {
        throw 'Specify catalog, profiles, profile NAME, or plan NAME --agent NAME.'
    }
    $action = $CatalogArgs[0]
    if ($action -cnotin @('catalog', 'profiles', 'profile', 'plan')) {
        throw "Unknown catalog action: $action"
    }
    $profileName = ''
    $scopeOverride = ''
    $agents = @()
    for ($i = 1; $i -lt $CatalogArgs.Count; $i++) {
        $token = $CatalogArgs[$i]
        switch -CaseSensitive ($token) {
            '--agent' {
                if ($action -cne 'plan') { throw '--agent applies only to plan' }
                $i++
                if ($i -ge $CatalogArgs.Count) { throw '--agent requires NAME' }
                $mapped = Resolve-CatalogAgent $CatalogArgs[$i]
                if ($mapped -cnotin $agents) { $agents += $mapped }
            }
            '--scope' {
                if ($action -cne 'plan' -or $scopeOverride) { throw '--scope applies once to plan' }
                $i++
                if ($i -ge $CatalogArgs.Count -or $CatalogArgs[$i] -cnotin @('global','project')) {
                    throw '--scope requires global or project'
                }
                $scopeOverride = $CatalogArgs[$i]
            }
            default {
                if ($token.StartsWith('-') -or $action -cnotin @('profile','plan') -or $profileName) {
                    throw "Unexpected catalog argument: $token"
                }
                $profileName = $token
            }
        }
    }
    if ($action -in @('profile','plan') -and -not $profileName) { throw "$action requires profile NAME" }
    if ($action -ceq 'plan' -and $agents.Count -eq 0) { throw 'plan requires --agent NAME' }

    $data = Get-Content -LiteralPath (Join-Path $repo 'catalog\community-skills.json') -Raw | ConvertFrom-Json
    if ($data.schema_version -ne 1) { throw 'Unsupported catalog schema' }
    $skills = @{}
    foreach ($skill in @($data.skills)) {
        if ($skill.id -cnotmatch '^[a-z0-9][a-z0-9._-]*$' -or
            $skill.skill -cnotmatch '^[a-z0-9][a-z0-9._-]*$' -or
            $skill.source -cnotmatch '^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$') {
            throw "Invalid skill reference: $($skill.id)"
        }
        if ($skills.ContainsKey([string]$skill.id)) { throw "Duplicate skill: $($skill.id)" }
        if ($skill.url -cne "https://skills.sh/$($skill.source)/$($skill.skill)") {
            throw "Unexpected upstream URL: $($skill.id)"
        }
        if ($skill.recommended_scope -cnotin @('global','project')) {
            throw "Invalid recommended scope: $($skill.id)"
        }
        foreach ($relative in @("skills\$($skill.skill)", "adapters\codex\skills\$($skill.skill)")) {
            if (Test-Path -LiteralPath (Join-Path $repo $relative) -PathType Container) {
                throw "First-party name collision: $($skill.skill)"
            }
        }
        $skills[[string]$skill.id] = $skill
    }
    $profiles = @{}
    foreach ($profile in @($data.profiles)) {
        if ($profile.id -cnotmatch '^[a-z0-9][a-z0-9._-]*$' -or
            $profiles.ContainsKey([string]$profile.id)) {
            throw "Invalid or duplicate profile: $($profile.id)"
        }
        $seen = @{}
        if (@($profile.skill_ids).Count -eq 0) { throw "Empty profile: $($profile.id)" }
        foreach ($id in @($profile.skill_ids)) {
            if (-not $skills.ContainsKey([string]$id) -or $seen.ContainsKey([string]$id)) {
                throw "Invalid or duplicate profile skill: $($profile.id)/$id"
            }
            $seen[[string]$id] = $true
        }
        $profiles[[string]$profile.id] = $profile
    }

    Write-Output "Third-party skill references (listing verified $($data.verified_listing_date); not security audited)"
    if ($action -ceq 'catalog') {
        foreach ($skill in @($data.skills)) {
            Write-Output ("  {0} [{1}] - {2}" -f $skill.id, $skill.recommended_scope, $skill.source)
            Write-Output "    $($skill.url)"
        }
    } elseif ($action -ceq 'profiles') {
        foreach ($profile in @($data.profiles)) {
            Write-Output "  $($profile.id): $($profile.description)"
        }
    } else {
        if (-not $profiles.ContainsKey($profileName)) {
            throw "Unknown profile '$profileName'; use 'cah skills profiles'"
        }
        $profile = $profiles[$profileName]
        Write-Output "Profile: $($profile.id) - $($profile.description)"
        foreach ($id in @($profile.skill_ids)) {
            $skill = $skills[[string]$id]
            Write-Output "  $id ($($skill.recommended_scope)): $($skill.description)"
            Write-Output "    $($skill.url)"
        }
        if ($action -ceq 'plan') {
            Write-Output ''
            Write-Output 'Suggested commands (review before executing; no installation performed):'
            foreach ($id in @($profile.skill_ids)) {
                $skill = $skills[[string]$id]
                $scope = if ($scopeOverride) { $scopeOverride } else { $skill.recommended_scope }
                $cmd = "cah skills add $($skill.source) --skill $($skill.skill) --$scope"
                foreach ($agent in $agents) { $cmd += " --agent $agent" }
                Write-Output "  $cmd"
            }
            Write-Output "For --project commands, run from the target application's directory, not the harness checkout."
        }
    }
    Write-Output 'Inspect upstream code, scripts, licenses, permissions and audit findings before installing.'
}
catch {
    Write-Error ("Community catalog: " + $_.Exception.Message)
    exit 2
}
