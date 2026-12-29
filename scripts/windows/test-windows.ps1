# Code Agent Harness Windows isolated end-to-end tests.
# Run on windows-latest in PowerShell 7 and Windows PowerShell 5.1.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
$work = Join-Path ([IO.Path]::GetTempPath()) ('cah-win-selftest-' + [guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $work)

function Assert-Cah {
    param([bool] $Condition, [string] $Message)
    if (-not $Condition) { throw "FAIL: $Message" }
    Write-Host "PASS: $Message"
}
function Run-Cah {
    param([string] $File, [hashtable] $Parameters)
    & $File @Parameters
    if (-not $?) { throw "Command failed: $File" }
}
function Expect-CahFailure {
    param([string] $File, [hashtable] $Parameters, [string] $Message)
    $failed = $false
    $global:LASTEXITCODE = 0
    try {
        & $File @Parameters 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0 -or -not $?) { $failed = $true }
    }
    catch { $failed = $true }
    if (-not $failed) { throw "Expected failure did not occur: $Message" }
    Write-Host "PASS: rejected $Message"
}

$old = @{}
foreach ($key in @(
    'CAH_WINDOWS_USER_HOME', 'CAH_WINDOWS_DATA_DIR', 'CAH_WINDOWS_BIN_DIR',
    'CAH_WINDOWS_STATE_DIR', 'CAH_WINDOWS_INSTALL_ROOT',
    'CAH_WINDOWS_RELEASE_BASE_URL', 'CAH_WINDOWS_RELEASE_VERSION'
)) {
    $old[$key] = [Environment]::GetEnvironmentVariable($key, 'Process')
}
try {
    $env:CAH_WINDOWS_USER_HOME = Join-Path $work 'profile with spaces'
    $env:CAH_WINDOWS_DATA_DIR = Join-Path $work 'application data'
    $env:CAH_WINDOWS_STATE_DIR = Join-Path $work 'state'
    $env:CAH_WINDOWS_BIN_DIR = Join-Path $work 'bin'
    $env:CAH_WINDOWS_INSTALL_ROOT = Join-Path $work 'installed'
    [void](New-Item -ItemType Directory -Force -Path $env:CAH_WINDOWS_USER_HOME)
    $install = Join-Path $PSScriptRoot 'install.ps1'
    $uninstall = Join-Path $PSScriptRoot 'uninstall.ps1'
    $verify = Join-Path $PSScriptRoot 'verify.ps1'
    $bootstrap = Join-Path $PSScriptRoot 'bootstrap.ps1'
    $fixtureHome = $env:CAH_WINDOWS_USER_HOME
    $originalClaude = Join-Path $fixtureHome '.claude\AGENTS.md'
    $originalShared = Join-Path $fixtureHome '.agents\skills'
    [void](New-Item -ItemType Directory -Force -Path (Split-Path -Parent $originalClaude))
    [void](New-Item -ItemType Directory -Force -Path $originalShared)
    [IO.File]::WriteAllText($originalClaude, 'original user instruction')
    [IO.File]::WriteAllText((Join-Path $originalShared 'private.txt'), 'original user skill')
    $communitySkill = Join-Path $originalShared 'impeccable\SKILL.md'
    [void](New-Item -ItemType Directory -Force -Path (Split-Path -Parent $communitySkill))
    [IO.File]::WriteAllText($communitySkill, 'external Impeccable skill')
    $curated = Join-Path $fixtureHome '.codex\skills\.system\keep.txt'
    [void](New-Item -ItemType Directory -Force -Path (Split-Path -Parent $curated))
    [IO.File]::WriteAllText($curated, 'original Codex vendor-managed skill')

    # Test with no vendor binary, admin rights, network or home-directory writes.
    Run-Cah $install @{ Harness = @('claude','codex'); DryRun = $true }
    Assert-Cah (-not (Test-Path -LiteralPath $env:CAH_WINDOWS_STATE_DIR)) 'dry-run does not create backup ledger'
    Assert-Cah ((Get-Content -LiteralPath $originalClaude -Raw) -eq 'original user instruction') 'dry-run preserves existing user files'
    Run-Cah $install @{ Harness = @('claude','codex') }
    $binCli = Join-Path $env:CAH_WINDOWS_BIN_DIR 'cah.ps1'
    Assert-Cah (Test-Path -LiteralPath $binCli) 'native cah entrypoint installed'
    Assert-Cah (Test-Path -LiteralPath (Join-Path $env:CAH_WINDOWS_BIN_DIR 'cah.cmd')) 'cmd shim installed'
    Assert-Cah ((& $binCli 'version') -eq 'development') 'native CLI reports development version'
    Run-Cah $verify @{ Harness = @('claude','codex'); SkipCliCheck = $true }
    Assert-Cah ((Get-Content -LiteralPath $curated -Raw) -eq 'original Codex vendor-managed skill') 'Codex vendor-managed skills untouched'
    $sharedContent = Join-Path $fixtureHome '.agents\skills\workflow-contracts\SKILL.md'
    Assert-Cah (Test-Path -LiteralPath $sharedContent) 'shared first-party skills copied'
    Assert-Cah ((Get-Content -LiteralPath $communitySkill -Raw) -eq 'external Impeccable skill') 'global third-party skill preserved alongside first-party skills'

    $state = Get-Content (Join-Path $env:CAH_WINDOWS_STATE_DIR 'targets.json') -Raw | ConvertFrom-Json
    Assert-Cah (@($state.entries | Where-Object { $_.target -ieq $originalClaude }).Count -eq 1) 'backup ledger tracks one original target'
    $backup = @($state.entries | Where-Object { $_.target -ieq $originalClaude })[0].backup
    Assert-Cah ((Test-Path -LiteralPath $backup) -and ((Get-Content -LiteralPath $backup -Raw) -eq 'original user instruction')) 'original user instruction safely backed up'

    Run-Cah $install @{ Harness = @('claude','codex') }
    Run-Cah $verify @{ Harness = @('claude','codex'); SkipCliCheck = $true }
    Assert-Cah (@(Get-ChildItem -LiteralPath (Split-Path -Parent $originalClaude) -Filter 'AGENTS.md.backup-*').Count -eq 1) 'idempotent reinstall does not create duplicate backups'

    # Simulate an older fingerprinted Codex workflow and confirm selective refresh
    # removes only the retired managed copy and restores any previous user skill.
    . (Join-Path $PSScriptRoot 'lib\common.ps1')
    $retiredSource = Join-Path $work 'retired-review-design-source'
    [void](New-Item -ItemType Directory -Path $retiredSource)
    [IO.File]::WriteAllText((Join-Path $retiredSource 'SKILL.md'), 'old CAH design workflow')
    $retiredTarget = Join-Path $fixtureHome '.codex\skills\review-design'
    [void](New-Item -ItemType Directory -Path $retiredTarget)
    [IO.File]::WriteAllText((Join-Path $retiredTarget 'SKILL.md'), 'original user skill')
    $oldState = Read-CahState
    $oldSpec = [pscustomobject]@{ source = $retiredSource; target = $retiredTarget; kind = 'directory' }
    Install-CahSpec -Spec $oldSpec -State $oldState -DryRun $false
    Run-Cah $install @{ Harness = @('claude') }
    Assert-Cah ((Get-Content -LiteralPath (Join-Path $retiredTarget 'SKILL.md') -Raw) -eq 'old CAH design workflow') 'unselected Codex workflow is untouched'
    Run-Cah $install @{ Harness = @('codex'); DryRun = $true }
    Assert-Cah ((Get-Content -LiteralPath (Join-Path $retiredTarget 'SKILL.md') -Raw) -eq 'old CAH design workflow') 'retired workflow dry-run makes no changes'
    Run-Cah $install @{ Harness = @('codex') }
    Assert-Cah ((Get-Content -LiteralPath (Join-Path $retiredTarget 'SKILL.md') -Raw) -eq 'original user skill') 'retired managed workflow removed and original skill restored'
    Assert-Cah (-not (Find-CahEntry (Read-CahState) $retiredTarget)) 'retired workflow ownership cleared'
    Run-Cah $install @{ Harness = @('codex') }
    Assert-Cah ((Get-Content -LiteralPath (Join-Path $retiredTarget 'SKILL.md') -Raw) -eq 'original user skill') 'unowned skill with retired name preserved'

    $managed = Join-Path $fixtureHome '.claude\CLAUDE.md'
    Add-Content -LiteralPath $managed -Value 'manual user change'
    Expect-CahFailure $install @{ Harness = @('claude','codex') } 'managed user edits during reinstall'
    Expect-CahFailure $uninstall @{ Harness = @('claude') } 'managed user edits during uninstall'
    Assert-Cah ((Get-Content -LiteralPath $managed -Raw).Contains('manual user change')) 'modified managed file remains intact'
    Copy-Item -LiteralPath (Join-Path $repo 'instructions\CLAUDE.md') -Destination $managed -Force
    Run-Cah $verify @{ Harness = @('claude','codex'); SkipCliCheck = $true }

    Run-Cah $install @{ All = $true }
    Run-Cah $verify @{ All = $true; SkipCliCheck = $true }
    $openConfig = Join-Path $fixtureHome '.config\opencode\opencode.jsonc'
    $openCodeText = Get-Content -LiteralPath $openConfig -Raw
    $openCodeJson = $openCodeText.Substring($openCodeText.IndexOf([Environment]::NewLine) + [Environment]::NewLine.Length) | ConvertFrom-Json
    Assert-Cah ($openCodeJson.instructions[0] -ieq (Join-Path $repo 'instructions\AGENTS.md')) 'OpenCode uses native Windows absolute paths'
    Run-Cah $uninstall @{ Harness = @('opencode'); DryRun = $true }
    Assert-Cah (Test-Path -LiteralPath $openConfig) 'uninstall dry-run leaves config intact'
    Run-Cah $uninstall @{ Harness = @('opencode') }
    Assert-Cah (-not (Test-Path -LiteralPath $openConfig)) 'selective uninstall removes only selected tool'
    Assert-Cah (Test-Path -LiteralPath $sharedContent) 'selective uninstall retains common skills'
    Run-Cah $uninstall @{ All = $true }
    Assert-Cah ((Get-Content -LiteralPath $originalClaude -Raw) -eq 'original user instruction') 'uninstall restores original instructions'
    Assert-Cah ((Get-Content -LiteralPath (Join-Path $originalShared 'private.txt') -Raw) -eq 'original user skill') 'uninstall restores original private skills'
    Assert-Cah ((Get-Content -LiteralPath $communitySkill -Raw) -eq 'external Impeccable skill') 'uninstall preserves global third-party skills'
    Assert-Cah ((Get-Content -LiteralPath $curated -Raw) -eq 'original Codex vendor-managed skill') 'uninstall leaves unowned Codex skills'
    $remaining = Get-Content (Join-Path $env:CAH_WINDOWS_STATE_DIR 'targets.json') -Raw | ConvertFrom-Json
    Assert-Cah (@($remaining.entries).Count -eq 0) 'uninstall clears managed path ledger'

    # Collision detection must never overwrite an unowned skill directory.
    $savedHome = $env:CAH_WINDOWS_USER_HOME
    $savedState = $env:CAH_WINDOWS_STATE_DIR
    $env:CAH_WINDOWS_USER_HOME = Join-Path $work 'skill collision profile'
    $env:CAH_WINDOWS_STATE_DIR = Join-Path $work 'skill collision state'
    $collision = Join-Path $env:CAH_WINDOWS_USER_HOME '.agents\skills\workflow-contracts\SKILL.md'
    [void](New-Item -ItemType Directory -Force -Path (Split-Path -Parent $collision))
    [IO.File]::WriteAllText($collision, 'user-owned conflicting skill')
    Expect-CahFailure $install @{ Harness = @('codex') } 'unowned first-party skill name collision'
    Assert-Cah ((Get-Content -LiteralPath $collision -Raw) -eq 'user-owned conflicting skill') 'collision leaves user skill unchanged'
    $env:CAH_WINDOWS_USER_HOME = $savedHome
    $env:CAH_WINDOWS_STATE_DIR = $savedState

    # Migrate a fingerprinted legacy whole-root copy with a saved user directory.
    $env:CAH_WINDOWS_USER_HOME = Join-Path $work 'legacy migration profile'
    $env:CAH_WINDOWS_STATE_DIR = Join-Path $work 'legacy migration state'
    . (Join-Path $PSScriptRoot 'lib\common.ps1')
    $legacyRoot = Join-Path $env:CAH_WINDOWS_USER_HOME '.agents\skills'
    [void](New-Item -ItemType Directory -Force -Path (Split-Path -Parent $legacyRoot))
    Copy-Item -LiteralPath (Join-Path $repo 'skills') -Destination $legacyRoot -Recurse
    $legacyBackup = "$legacyRoot.backup-user"
    $legacyCommunity = Join-Path $legacyBackup 'impeccable\SKILL.md'
    [void](New-Item -ItemType Directory -Force -Path (Split-Path -Parent $legacyCommunity))
    [IO.File]::WriteAllText($legacyCommunity, 'legacy community skill')
    $legacyState = Read-CahState
    Set-CahEntry $legacyState ([pscustomobject]@{
        target = $legacyRoot
        kind = 'directory'
        fingerprint = (Get-CahFingerprint $legacyRoot)
        backup = $legacyBackup
    })
    Run-Cah $install @{ Harness = @('codex') }
    Assert-Cah ((Get-Content -LiteralPath (Join-Path $legacyRoot 'impeccable\SKILL.md') -Raw) -eq 'legacy community skill') 'legacy backup restored during migration'
    Assert-Cah (Test-Path -LiteralPath (Join-Path $legacyRoot 'workflow-contracts\SKILL.md')) 'first-party skills reinstalled after legacy migration'
    Run-Cah $uninstall @{ All = $true }
    Assert-Cah ((Get-Content -LiteralPath (Join-Path $legacyRoot 'impeccable\SKILL.md') -Raw) -eq 'legacy community skill') 'migrated Windows third-party skills survive uninstall'
    $env:CAH_WINDOWS_USER_HOME = $savedHome
    $env:CAH_WINDOWS_STATE_DIR = $savedState

    # skills.sh bridge: mock the third-party executable, never call npm/network.
    $skillsBin = Join-Path $work 'mock skills bin'
    [void](New-Item -ItemType Directory -Force -Path $skillsBin)
    $skillsLog = Join-Path $work 'third-party-skills.log'
    $skillsShim = Join-Path $skillsBin 'skills.cmd'
    [IO.File]::WriteAllText($skillsShim, "@echo off`r`necho %*>>`"%CAH_SKILLS_TEST_LOG%`"`r`n", (New-Object Text.UTF8Encoding($false)))
    $previousPath = $env:PATH
    $env:PATH = $skillsBin + ';' + $previousPath
    $env:CAH_SKILLS_TEST_LOG = $skillsLog
    $bridge = Join-Path $PSScriptRoot 'community-skills.ps1'
    $catalog = Join-Path $PSScriptRoot 'community-catalog.ps1'
    try {
        $catalogText = ((& $catalog -CatalogArgs @('catalog')) -join "`n")
        Assert-Cah ($catalogText.Contains('pbakaus/impeccable')) 'offline community catalog lists verified upstream source'
        $profilesText = ((& $catalog -CatalogArgs @('profiles')) -join "`n")
        Assert-Cah ($profilesText.Contains('frontend') -and $profilesText.Contains('ai-agents')) 'all technology profiles listed'
        $frontendText = ((& $catalog -CatalogArgs @('profile','frontend')) -join "`n")
        Assert-Cah ($frontendText.Contains('seo (project)')) 'frontend profile preserves suggested scope'
        $planText = ((& $catalog -CatalogArgs @('plan','frontend','--agent','claude','--agent','codex')) -join "`n")
        Assert-Cah ($planText.Contains('cah skills add pbakaus/impeccable --skill impeccable --global --agent claude --agent codex')) 'native Windows plan prints global Impeccable command'
        Assert-Cah ($planText.Contains('cah skills add addyosmani/web-quality-skills --skill seo --project --agent claude --agent codex')) 'native Windows plan scopes SEO to project'
        $backendPlan = ((& $catalog -CatalogArgs @('plan','backend','--agent','claude','--agent','codex','--agent','opencode')) -join "`n")
        Assert-Cah ($backendPlan.Contains('cah skills add supabase/agent-skills --skill supabase-postgres-best-practices --global --agent claude --agent codex --agent opencode')) 'native Windows backend plan scopes PostgreSQL guidance globally'
        Assert-Cah ($backendPlan.Contains('cah skills add obra/superpowers --skill systematic-debugging --global --agent claude --agent codex --agent opencode')) 'native Windows backend plan scopes debugging globally'
        Assert-Cah ($backendPlan.Contains('cah skills add github/awesome-copilot --skill security-review --project --agent claude --agent codex --agent opencode')) 'native Windows backend plan scopes security review to project'
        $planningPlan = ((& $catalog -CatalogArgs @('plan','planning','--agent','claude','--agent','codex')) -join "`n")
        Assert-Cah ($planningPlan.Contains('cah skills add obra/superpowers --skill brainstorming --global --agent claude --agent codex')) 'native Windows planning plan scopes brainstorming globally'
        Assert-Cah ($planningPlan.Contains('cah skills add wshobson/agents --skill prompt-engineering-patterns --global --agent claude --agent codex')) 'native Windows planning plan scopes prompt engineering globally'
        Assert-Cah ($planningPlan.Contains('cah skills add wshobson/agents --skill architecture-decision-records --project --agent claude --agent codex')) 'native Windows planning plan scopes ADR guidance to project'
        $override = ((& $catalog -CatalogArgs @('plan','frontend','--agent','claude','--scope','project')) -join "`n")
        Assert-Cah ($override.Contains('cah skills add pbakaus/impeccable --skill impeccable --project --agent claude')) 'plan allows explicit scope override'
        Expect-CahFailure $catalog @{ CatalogArgs = @('profile','unknown') } 'unknown catalog profile'
        Expect-CahFailure $catalog @{ CatalogArgs = @('plan','frontend') } 'plan without target agents'
        Expect-CahFailure $catalog @{ CatalogArgs = @('plan','frontend','--agent','fake') } 'unknown catalog agent'
        Assert-Cah (-not (Test-Path -LiteralPath $skillsLog)) 'catalog and plans never execute skills.sh'

        Run-Cah $bridge @{ SkillArgs = @('list','--global','--agent','copilot') }
        Assert-Cah ((Get-Content -LiteralPath $skillsLog -Tail 1) -eq 'list -g -a github-copilot') 'community list forwards global scope and agent mapping'
        & $binCli 'skills' 'add' 'pbakaus/impeccable' '--skill' 'impeccable' '--global' '--agent' 'claude' '--agent' 'codex'
        Assert-Cah ($LASTEXITCODE -eq 0) 'native cah skills add dispatch succeeds'
        Assert-Cah ((Get-Content -LiteralPath $skillsLog -Tail 1) -eq 'add pbakaus/impeccable --skill impeccable -g -a claude-code -a codex --audit') 'community global add enforces explicit scope and audit'
        Run-Cah $bridge @{ SkillArgs = @('add','owner/repo','--skill','seo','--project','--agent','opencode') }
        Assert-Cah ((Get-Content -LiteralPath $skillsLog -Tail 1) -eq 'add owner/repo --skill seo -p -a opencode --audit') 'community project add is isolated'
        Run-Cah $bridge @{ SkillArgs = @('update','impeccable','--global') }
        Assert-Cah ((Get-Content -LiteralPath $skillsLog -Tail 1) -eq 'update impeccable -g') 'community update requires named skill and scope'
        Run-Cah $bridge @{ SkillArgs = @('check') }
        Assert-Cah ((Get-Content -LiteralPath $skillsLog -Tail 1) -eq 'check') 'read-only update check forwarded'
        $callCount = @(Get-Content -LiteralPath $skillsLog).Count
        Run-Cah $bridge @{ SkillArgs = @('add','owner/repo','--skill','impeccable','--global','--agent','claude','--dry-run') }
        Assert-Cah (@(Get-Content -LiteralPath $skillsLog).Count -eq $callCount) 'dry-run does not invoke upstream CLI'
        Expect-CahFailure $bridge @{ SkillArgs = @('add','owner/repo','--skill','workflow-contracts','--global','--agent','claude') } 'first-party name collision'
        Expect-CahFailure $bridge @{ SkillArgs = @('update','workflow-contracts','--global') } 'first-party update'
        Expect-CahFailure $bridge @{ SkillArgs = @('add','owner/repo','--skill','*','--global','--agent','claude') } 'wildcard skill add'
        Expect-CahFailure $bridge @{ SkillArgs = @('add','owner/repo','--skill','seo','--agent','claude') } 'implicit scope'
        Expect-CahFailure $bridge @{ SkillArgs = @('add','owner/repo','--skill','seo','--global') } 'implicit agent'
        Expect-CahFailure $bridge @{ SkillArgs = @('add','owner/repo','--skill','seo','--global','--agent','claude','--bypass-audit') } 'audit bypass'
        Assert-Cah (@(Get-Content -LiteralPath $skillsLog).Count -eq $callCount) 'invalid commands do not reach external CLI'
    }
    finally {
        $env:PATH = $previousPath
        Remove-Item Env:CAH_SKILLS_TEST_LOG -ErrorAction SilentlyContinue
    }

    # Exercise the no-clone install/update with local tar archives, no outbound network.
    $downloads = Join-Path $work 'downloads'
    [void](New-Item -ItemType Directory -Path $downloads)
    foreach ($version in @('v0.1.0', 'v0.1.1')) {
        $folder = Join-Path $work "code-agent-harness-$version"
        [void](New-Item -Path $folder -ItemType Directory)
        foreach ($sub in @('scripts', 'instructions', 'agents', 'skills', 'adapters', 'commands', 'catalog')) {
            Copy-Item -LiteralPath (Join-Path $repo $sub) -Destination (Join-Path $folder $sub) -Recurse
        }
        $release = Join-Path $downloads $version
        [void](New-Item -Path $release -ItemType Directory)
        $name = "code-agent-harness-$version.tar.gz"
        & tar.exe -czf (Join-Path $release $name) -C $work "code-agent-harness-$version"
        Assert-Cah ($LASTEXITCODE -eq 0) "local archive created: $version"
        $hash = (Get-FileHash -LiteralPath (Join-Path $release $name) -Algorithm SHA256).Hash.ToLowerInvariant()
        [IO.File]::WriteAllText((Join-Path $release "$name.sha256"), $hash)
    }
    $uri = ([uri]((Get-Item -LiteralPath $downloads).FullName + [IO.Path]::DirectorySeparatorChar)).AbsoluteUri
    $env:CAH_WINDOWS_RELEASE_BASE_URL = $uri.TrimEnd('/')
    # Extract only the standalone checklist function; do not execute the bootstrap.
    $tokens = $null
    $parseErrors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($bootstrap, [ref]$tokens, [ref]$parseErrors)
    Assert-Cah (@($parseErrors).Count -eq 0) 'bootstrap parses without errors'
    $checklistAst = $ast.Find({
        param($node)
        $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Select-CahChecklist'
    }, $false)
    Assert-Cah ($null -ne $checklistAst) 'standalone checklist function exists'
    . ([scriptblock]::Create($checklistAst.Extent.Text))
    function Test-CahChecklist {
        param([string[]] $Keys)
        $queue = New-Object 'System.Collections.Generic.Queue[string]'
        foreach ($key in $Keys) { $queue.Enqueue($key) }
        $reader = { if ($queue.Count -eq 0) { throw 'Unexpected additional key read' }; $queue.Dequeue() }.GetNewClosure()
        $result = @(Select-CahChecklist -ReadKey $reader -Render { param($lines, $again) })
        Assert-Cah ($queue.Count -eq 0) 'checklist consumes expected keys'
        return $result
    }
    $chosen = @(Test-CahChecklist @('Spacebar','DownArrow','Spacebar','Enter'))
    Assert-Cah (($chosen -join ',') -eq 'claude,codex') 'checklist selects multiple tools'
    $chosen = @(Test-CahChecklist @('Enter','UpArrow','Spacebar','Spacebar','DownArrow','Spacebar','Enter'))
    Assert-Cah (($chosen -join ',') -eq 'claude') 'checklist rejects empty selection and supports wrap/toggle'
    $chosen = @(Test-CahChecklist @('A','Enter'))
    Assert-Cah ($chosen.Count -eq 5) 'checklist selects all tools'
    $chosen = @(Test-CahChecklist @('A','A','Spacebar','Escape'))
    Assert-Cah ($chosen.Count -eq 0) 'checklist cancellation returns no selection'
    $standaloneBootstrap = Join-Path $work 'standalone-bootstrap.ps1'
    Copy-Item -LiteralPath $bootstrap -Destination $standaloneBootstrap
    $originalUserPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    [IO.File]::WriteAllText((Join-Path $downloads 'latest.txt'), 'v0.1.0')
    Expect-CahFailure $standaloneBootstrap @{ Harness = @('codex'); AddToPath = $true; NoPath = $true } 'conflicting PATH options'
    Run-Cah $standaloneBootstrap @{ Harness = @('codex'); NoPath = $true }
    Assert-Cah ((& $binCli 'version') -eq 'v0.1.0') 'no-clone bootstrap resolves latest stable version'
    Assert-Cah ([Environment]::GetEnvironmentVariable('Path', 'User') -ceq $originalUserPath) 'NoPath preserves existing user PATH'
    Run-Cah $standaloneBootstrap @{ Version = 'v0.1.0'; Harness = @('codex'); NoPath = $true }
    Assert-Cah ((& $binCli 'version') -eq 'v0.1.0') 'explicit pinned version still works'
    $releaseCatalogText = ((& $binCli 'skills' 'catalog') -join "`n")
    Assert-Cah ($releaseCatalogText.Contains('pbakaus/impeccable')) 'released Windows CLI can access bundled catalog metadata'
    [IO.File]::WriteAllText((Join-Path $downloads 'latest.txt'), 'v0.1.1')
    & $binCli 'install' '--harness' 'claude'
    Assert-Cah ($?) 'add Claude through release CLI'
    Assert-Cah ((& $binCli 'version') -eq 'v0.1.0') 'adding tool preserves installed version'
    $status = ((& $binCli 'status' 6>&1) -join "`n")
    Assert-Cah ($status.Contains('Managed tools: claude codex')) 'status identifies managed tools'
    & $binCli 'verify' '--skip-cli-check'
    Assert-Cah ($?) 'verify defaults to managed tools'
    # Use inert vendor shims to ensure doctor never launches a provider.
    $doctorBin = Join-Path $work 'doctor-bin'
    [void](New-Item -ItemType Directory -Path $doctorBin)
    $vendorLog = Join-Path $doctorBin 'unexpected-provider-call.txt'
    foreach ($name in @('claude','codex')) {
        [IO.File]::WriteAllText((Join-Path $doctorBin "$name.cmd"), "@echo off`r`necho called>>`"$vendorLog`"`r`nexit /b 9`r`n")
    }
    $pathBeforeDoctor = $env:PATH
    $env:PATH = "$doctorBin;$env:PATH"
    try {
        $ledgerPath = Join-Path $env:CAH_WINDOWS_STATE_DIR 'targets.json'
        $ledgerHash = (Get-FileHash -LiteralPath $ledgerPath).Hash
        $doctorOutput = ((& $binCli 'doctor' 6>&1) -join "`n")
        Assert-Cah ($LASTEXITCODE -eq 0) 'healthy doctor exits zero'
        Assert-Cah ($doctorOutput.Contains('PASS claude configuration') -and $doctorOutput.Contains('PASS codex configuration')) 'doctor reports both managed configurations'
        Assert-Cah ($doctorOutput.Contains('INFO opencode: not managed')) 'doctor distinguishes unmanaged tools'
        Assert-Cah (-not (Test-Path -LiteralPath $vendorLog)) 'doctor never executes vendor shims'
        $driftTarget = Join-Path $fixtureHome '.codex\AGENTS.md'
        $originalBytes = [IO.File]::ReadAllBytes($driftTarget)
        try {
            Add-Content -LiteralPath $driftTarget -Value 'local diagnostic drift'
            $driftHash = (Get-FileHash -LiteralPath $driftTarget).Hash
            $doctorOutput = ((& $binCli 'doctor' 6>&1) -join "`n")
            Assert-Cah ($LASTEXITCODE -eq 1) 'doctor detects managed drift'
            Assert-Cah ($doctorOutput.Contains('FAIL codex configuration') -and $doctorOutput.Contains('PASS claude configuration')) 'doctor reports failure and continues other checks'
            Assert-Cah ((Get-FileHash -LiteralPath $driftTarget).Hash -eq $driftHash) 'doctor never repairs user modifications'
            Assert-Cah ((Get-FileHash -LiteralPath $ledgerPath).Hash -eq $ledgerHash) 'doctor leaves ownership ledger unchanged'
        } finally { [IO.File]::WriteAllBytes($driftTarget, $originalBytes) }
        $doctorOutput = ((& $binCli 'doctor' '--harness' 'codex' '--verbose' 6>&1) -join "`n")
        Assert-Cah ($LASTEXITCODE -eq 0 -and $doctorOutput.Contains('managed paths verified')) 'explicit verbose doctor succeeds after restoration'
        $doctorOutput = ((& $binCli 'doctor' '--fix' 6>&1) -join "`n")
        Assert-Cah ($LASTEXITCODE -eq 2) 'doctor rejects repair flags'
    } finally { $env:PATH = $pathBeforeDoctor }
    & $binCli 'update'
    Assert-Cah ($?) 'cah update defaults to latest and managed tools'
    Assert-Cah ((& $binCli 'version') -eq 'v0.1.1') 'native cah update changes active version'
    & $binCli 'verify' '--skip-cli-check'
    Assert-Cah ($?) 'updated managed tools verify together'
    $status = ((& $binCli 'status' 6>&1) -join "`n")
    Assert-Cah ($status.Contains('Managed tools: claude codex')) 'update does not add other providers'
    & $binCli 'uninstall' '--harness' 'claude' '--dry-run'
    Assert-Cah ($?) 'selective dry run succeeds'
    $status = ((& $binCli 'status' 6>&1) -join "`n")
    Assert-Cah ($status.Contains('Managed tools: claude codex')) 'dry-run retains both tools'
    & $binCli 'uninstall' '--harness' 'claude'
    Assert-Cah ($?) 'selective uninstall succeeds'
    $status = ((& $binCli 'status' 6>&1) -join "`n")
    Assert-Cah ($status.Contains('Managed tools: codex')) 'selective uninstall removes tool from discovery'
    & $binCli 'verify' '--skip-cli-check'
    Assert-Cah ($?) 'default verify checks remaining tool'
    $activeBefore = (Get-Content -LiteralPath (Join-Path $env:CAH_WINDOWS_STATE_DIR 'active.json') -Raw | ConvertFrom-Json).activeRoot
    [IO.File]::WriteAllText((Join-Path $downloads 'latest.txt'), 'v0.2.0-beta.1')
    Expect-CahFailure $standaloneBootstrap @{ Harness = @('codex'); NoPath = $true } 'invalid latest release tag'
    [IO.File]::WriteAllText((Join-Path $downloads 'latest.txt'), 'v0.1.1')
    $invalid = $false
    try { & $bootstrap -Version '../bad' -Harness @('codex') -NoPath 2>&1 | Out-Null; if (-not $?) { $invalid = $true } }
    catch { $invalid = $true }
    Assert-Cah $invalid 'rejects malformed release tags'
    Assert-Cah ((Get-Content -LiteralPath (Join-Path $env:CAH_WINDOWS_STATE_DIR 'active.json') -Raw | ConvertFrom-Json).activeRoot -eq $activeBefore) 'rejected update leaves active version unchanged'
    & $binCli 'uninstall' '--all'
    Assert-Cah ($?) 'final release uninstall succeeds'
    $doctorOutput = ((& $binCli 'doctor' 6>&1) -join "`n")
    Assert-Cah ($LASTEXITCODE -eq 1 -and $doctorOutput.Contains('No managed tools')) 'doctor explains empty managed selection'
    Write-Host 'All native Windows tests passed.'
}
finally {
    foreach ($key in $old.Keys) { [Environment]::SetEnvironmentVariable($key, $old[$key], 'Process') }
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
}

# GitHub Actions propagates $LASTEXITCODE from the final expected-failure test.
# Reach this point only after all assertions and cleanup succeeded.
exit 0
