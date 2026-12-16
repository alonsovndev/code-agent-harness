# Code Agent Harness native Windows release bootstrap. Run locally after reviewing.
[CmdletBinding()]
param(
    [string] $Version,
    [string[]] $Harness = @(),
    [switch] $All,
    [switch] $AddToPath,
    [switch] $NoPath
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# Standalone bootstrap: can be downloaded as a single file before the release exists.
function Get-CahBootstrapDataRoot {
    if ($env:CAH_WINDOWS_DATA_DIR) { return [IO.Path]::GetFullPath($env:CAH_WINDOWS_DATA_DIR) }
    if ($env:LOCALAPPDATA) { return (Join-Path $env:LOCALAPPDATA 'CodeAgentHarness') }
    return (Join-Path ([Environment]::GetFolderPath('UserProfile')) 'AppData\Local\CodeAgentHarness')
}
# Console-only checklist; injectable key reader and renderer allow offline tests.
function Select-CahChecklist {
    param([scriptblock] $ReadKey, [scriptblock] $Render)
    $names = @('claude', 'codex', 'opencode', 'copilot', 'antigravity')
    $labels = @('Claude Code', 'Codex', 'OpenCode', 'GitHub Copilot', 'Antigravity')
    $checked = @($false, $false, $false, $false, $false)
    $cursor = 0
    $redraw = $false
    $message = ''
    if ($null -eq $ReadKey) {
        if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected -or
            [Console]::BufferWidth -lt 65 -or [Console]::BufferHeight -lt 9) {
            throw 'Interactive checklist requires a console (at least 65 columns); use -Harness NAME or -All.'
        }
        $ReadKey = { [Console]::ReadKey($true).Key.ToString() }
    }
    if ($null -eq $Render) {
        $Render = {
            param($lines, $again)
            if ($again) { [Console]::SetCursorPosition(0, [Math]::Max(0, [Console]::CursorTop - 8)) }
            foreach ($line in $lines) {
                [Console]::WriteLine($line.PadRight([Console]::BufferWidth - 1))
            }
        }
    }
    while ($true) {
        $lines = @('Select tools:')
        for ($i = 0; $i -lt $names.Count; $i++) {
            $pointer = if ($cursor -eq $i) { '>' } else { ' ' }
            $mark = if ($checked[$i]) { 'x' } else { ' ' }
            $lines += " $pointer [$mark] $($labels[$i])"
        }
        $lines += 'Up/Down: move | Space: toggle | Enter: confirm'
        $lines += "A: all/none | Esc or Q: cancel$message"
        & $Render $lines $redraw
        $redraw = $true
        $message = ''
        $key = & $ReadKey
        switch ($key) {
            'UpArrow' { $cursor = ($cursor + 4) % 5 }
            'DownArrow' { $cursor = ($cursor + 1) % 5 }
            'Spacebar' { $checked[$cursor] = -not $checked[$cursor] }
            'A' {
                $allChecked = $checked -notcontains $false
                for ($i = 0; $i -lt $names.Count; $i++) { $checked[$i] = -not $allChecked }
            }
            'Enter' {
                $selected = @(for ($i = 0; $i -lt $names.Count; $i++) {
                    if ($checked[$i]) { $names[$i] }
                })
                if ($selected.Count -gt 0) { return $selected }
                $message = ' | Select at least one tool.'
            }
            'Escape' { return }
            'Q' { return }
        }
    }
}

function Get-CahBootstrapSelected {
    param([string[]] $Names, [bool] $IncludeAll)
    $supported = @('claude', 'codex', 'opencode', 'copilot', 'antigravity')
    if ($IncludeAll) { return $supported }
    if ($Names.Count -eq 0) { return @(Select-CahChecklist) }
    foreach ($name in $Names) { if ($name -notin $supported) { throw "Unsupported harness: $name" } }
    return @($supported | Where-Object { $_ -in $Names })
}

function Get-CahReleaseAsset {
    param([string] $Base, [string] $Tag, [string] $Name, [string] $Destination)
    if ($Base -match '^file:///') {
        $localPath = ([uri]("$($Base.TrimEnd('/'))/$Tag/$Name")).LocalPath
        Copy-Item -LiteralPath $localPath -Destination $Destination
    } else {
        if (-not $Base.StartsWith('https://', [StringComparison]::OrdinalIgnoreCase)) {
            throw 'Release base URL must be HTTPS, or file:/// for offline tests.'
        }
        Invoke-WebRequest -Uri "$($Base.TrimEnd('/'))/$Tag/$Name" -OutFile $Destination -UseBasicParsing
    }
}

function Get-CahLatestRelease {
    if ($env:CAH_WINDOWS_RELEASE_BASE_URL) {
        if ($env:CAH_WINDOWS_RELEASE_BASE_URL -notmatch '^file:///') { throw 'Custom release sources require -Version.' }
        $fixture = ([uri]("$($env:CAH_WINDOWS_RELEASE_BASE_URL.TrimEnd('/'))/latest.txt")).LocalPath
        $tag = (Get-Content -LiteralPath $fixture -Raw).Trim()
    } else {
        $release = Invoke-RestMethod -Uri 'https://api.github.com/repos/alonsovndev/code-agent-harness/releases/latest' -TimeoutSec 30
        if ($release.draft -or $release.prerelease) { throw 'No stable public release found.' }
        $tag = [string]$release.tag_name
    }
    if ($tag -cnotmatch '^v[0-9]+\.[0-9]+\.[0-9]+$') { throw 'Latest release must have a stable vX.Y.Z tag; specify -Version.' }
    return $tag
}

function Set-CahBootstrapPath {
    $bin = if ($env:CAH_WINDOWS_BIN_DIR) { [IO.Path]::GetFullPath($env:CAH_WINDOWS_BIN_DIR) } else { Join-Path (Get-CahBootstrapDataRoot) 'bin' }
    $inProcess = @($env:Path -split ';') -contains $bin
    $consent = [bool]$AddToPath
    if (-not $consent -and -not $NoPath -and -not $inProcess -and -not [Console]::IsInputRedirected -and -not [Console]::IsOutputRedirected) {
        $answer = Read-Host "Add $bin to your user PATH for future terminals? [y/N]"
        $consent = $answer -in @('y','yes')
    }
    if (-not $consent) {
        if (-not $inProcess) { Write-Host "Add $bin to your PATH manually, or use the full path to cah.cmd." }
        return
    }
    try {
        # Preserve existing user PATH entries; never replace the machine PATH.
        if ($bin.Contains(';') -or $bin.Contains([char]10) -or $bin.Contains([char]13)) { throw 'Unsafe PATH entry.' }
        $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
        if (@($userPath -split ';') -notcontains $bin) {
            $newPath = if ([string]::IsNullOrEmpty($userPath)) { $bin } else { "$userPath;$bin" }
            [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
        }
        if (-not $inProcess) { $env:Path = "$bin;$env:Path" }
        Write-Host 'User PATH configured. Reopen your terminal if necessary.'
    } catch { Write-Warning "PATH was not updated: $($_.Exception.Message). Use the full path to cah.cmd." }
}

try {
    if ($AddToPath -and $NoPath) { throw 'Specify only one of -AddToPath and -NoPath.' }
    if ($PSBoundParameters.ContainsKey('Version') -and $Version -cnotmatch '^v[0-9]+\.[0-9]+\.[0-9]+$') { throw 'Version must match vX.Y.Z.' }
    $stateDir = if ($env:CAH_WINDOWS_STATE_DIR) { $env:CAH_WINDOWS_STATE_DIR } else { Join-Path (Get-CahBootstrapDataRoot) 'state' }
    $activeFile = Join-Path $stateDir 'active.json'
    if (Test-Path -LiteralPath $activeFile) {
        $active = Get-Content -LiteralPath $activeFile -Raw | ConvertFrom-Json
        if ($active.PSObject.Properties['distribution'] -and $active.distribution -eq 'WinGet') {
            throw 'WinGet owns the active source; uninstall and migrate explicitly first.'
        }
    }
    $selected = @(Get-CahBootstrapSelected -Names $Harness -IncludeAll ([bool]$All))
    if ($selected.Count -eq 0) { Write-Host 'Cancelled; no changes made.'; exit 0 }
    if (-not $Version) { $Version = Get-CahLatestRelease; Write-Host "Latest stable release: $Version" }
    $root = if ($env:CAH_WINDOWS_INSTALL_ROOT) {
        [IO.Path]::GetFullPath($env:CAH_WINDOWS_INSTALL_ROOT)
    } else { Join-Path (Get-CahBootstrapDataRoot) 'install' }
    $releases = Join-Path $root 'releases'
    $dest = Join-Path $releases $Version
    [void](New-Item -ItemType Directory -Force -Path $releases)
    if (-not (Test-Path -LiteralPath $dest)) {
        $temp = Join-Path $root ('.download-' + [guid]::NewGuid().ToString('N'))
        $stage = Join-Path $root ('.stage-' + [guid]::NewGuid().ToString('N'))
        [void](New-Item -ItemType Directory -Force -Path $temp)
        [void](New-Item -ItemType Directory -Force -Path $stage)
        try {
            $base = if ($env:CAH_WINDOWS_RELEASE_BASE_URL) { $env:CAH_WINDOWS_RELEASE_BASE_URL } else {
                'https://github.com/alonsovndev/code-agent-harness/releases/download'
            }
            $fileName = "code-agent-harness-$Version.tar.gz"
            $archive = Join-Path $temp $fileName
            $checksum = "$archive.sha256"
            Get-CahReleaseAsset -Base $base -Tag $Version -Name $fileName -Destination $archive
            Get-CahReleaseAsset -Base $base -Tag $Version -Name "$fileName.sha256" -Destination $checksum
            $expected = (Get-Content -LiteralPath $checksum -Raw).Trim()
            if ($expected -cnotmatch '^[0-9a-fA-F]{64}$') { throw 'Invalid release SHA-256 file.' }
            $actual = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash
            if ($expected -ine $actual) { throw 'Release SHA-256 mismatch: rejected.' }
            # GitHub release archives are produced by git archive, with one known root.
            $prefix = "code-agent-harness-$Version/"
            $names = @(& tar.exe -tzf $archive)
            if ($LASTEXITCODE -ne 0 -or $names.Count -eq 0) { throw 'Unable to list release archive.' }
            foreach ($name in $names) {
                $entry = [string]$name
                if (-not $entry.StartsWith($prefix, [StringComparison]::Ordinal) -or
                    $entry.Contains('\') -or $entry.Contains(':') -or
                    @($entry.Split('/') | Where-Object { $_ -eq '..' }).Count -gt 0) {
                    throw "Unsafe release archive entry: $entry"
                }
            }
            # Refuse tar links rather than let a malicious archive point outside stage.
            $details = @(& tar.exe -tvzf $archive)
            if ($LASTEXITCODE -ne 0 -or $details.Count -eq 0) { throw 'Unable to inspect release archive.' }
            if (@($details | Where-Object { $_ -match '^[lh]' }).Count -gt 0) {
                throw 'Release archive contains links; refusing extraction.'
            }
            & tar.exe -xzf $archive -C $stage --strip-components=1
            if ($LASTEXITCODE -ne 0) { throw 'Release extraction failed.' }
            if (-not (Test-Path -LiteralPath (Join-Path $stage 'scripts\windows\install.ps1'))) {
                throw 'Release archive has no native Windows installer.'
            }
            Move-Item -LiteralPath $stage -Destination $dest
            Write-Host "Verified and stored release: $Version"
        }
        finally {
            if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force }
            if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
        }
    }
    if (-not (Test-Path -LiteralPath (Join-Path $dest 'scripts\windows\install.ps1'))) {
        throw "Existing release directory incomplete: $dest"
    }
    $previous = $env:CAH_WINDOWS_RELEASE_VERSION
    $env:CAH_WINDOWS_RELEASE_VERSION = $Version
    try {
        & (Join-Path $dest 'scripts\windows\install.ps1') -Harness $selected -All:$All
        if (-not $?) { throw 'Release configuration failed; inspect native Windows state before retry.' }
    }
    finally { $env:CAH_WINDOWS_RELEASE_VERSION = $previous }
    Write-Host "Code Agent Harness $Version activated; no Git clone needed."
    Set-CahBootstrapPath
}
catch {
    Write-Error ("Windows bootstrap failed: " + $_.Exception.Message)
    exit 1
}
