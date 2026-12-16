# Build only tracked source from the checked-out commit, never local skills.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string] $Version,
    [Parameter(Mandatory = $true)][string] $OutputDir
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if ($Version -cnotmatch '^v[0-9]+\.[0-9]+\.[0-9]+$') { throw 'Version must be a stable vX.Y.Z tag.' }
$repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
. (Join-Path $PSScriptRoot 'lib\package-zip.ps1')
$OutputDir = [IO.Path]::GetFullPath($OutputDir)
[void](New-Item -ItemType Directory -Force -Path $OutputDir)
$work = Join-Path ([IO.Path]::GetTempPath()) ("cah-build-" + [guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $work)
try {
    $source = Join-Path $work 'source.zip'
    # Only runtime assets and legal notices are shipped; build/test sources stay in Git.
    $runtimePaths = @(
        'LICENSE', 'README.md', 'THIRD_PARTY_NOTICES.md', 'CONTENT_PROVENANCE.md', 'PRIVACY.md', 'SECURITY.md',
        'adapters', 'agents', 'catalog', 'commands', 'instructions', 'skills',
        'scripts/windows/cah.ps1', 'scripts/windows/community-catalog.ps1',
        'scripts/windows/community-skills.ps1', 'scripts/windows/doctor.ps1',
        'scripts/windows/install.ps1', 'scripts/windows/uninstall.ps1',
        'scripts/windows/verify.ps1', 'scripts/windows/lib/checklist.ps1',
        'scripts/windows/lib/common.ps1', 'packaging/winget/Launcher.cs'
    )
    & git -C $repo archive --format=zip "--output=$source" HEAD -- @runtimePaths
    if ($LASTEXITCODE -ne 0) { throw 'git archive failed.' }
    $stage = Join-Path $work 'package'
    Expand-Archive -LiteralPath $source -DestinationPath $stage
    Set-Content -LiteralPath (Join-Path $stage '.cah-winget-version') -Value $Version -Encoding ASCII
    $compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
    if (-not (Test-Path -LiteralPath $compiler)) { throw '.NET Framework x64 C# compiler unavailable.' }
    $assemblyInfo = Join-Path $work 'AssemblyInfo.cs'
    $numericVersion = $Version.Substring(1)
    @"
using System.Reflection;
[assembly: AssemblyTitle("Code Agent Harness")]
[assembly: AssemblyProduct("Code Agent Harness")]
[assembly: AssemblyCompany("AlonsoVNDev")]
[assembly: AssemblyVersion("$numericVersion.0")]
[assembly: AssemblyFileVersion("$numericVersion.0")]
"@ | Set-Content -LiteralPath $assemblyInfo -Encoding ASCII
    & $compiler /nologo /target:exe /platform:x64 /optimize+ "/out:$stage\cah.exe" (Join-Path $stage 'packaging\winget\Launcher.cs') $assemblyInfo
    if ($LASTEXITCODE -ne 0) { throw 'Launcher compilation failed.' }
    Remove-Item -LiteralPath (Join-Path $stage 'packaging') -Recurse -Force
    $filename = "code-agent-harness-$Version-windows-x64.zip"
    $zip = Join-Path $OutputDir $filename
    $manifestZip = Join-Path $OutputDir "code-agent-harness-$Version-winget-manifests.zip"
    if ((Test-Path -LiteralPath $zip) -or (Test-Path -LiteralPath $manifestZip)) { throw 'Refusing to overwrite existing package assets.' }
    New-CahPackageZip -SourceDir $stage -Destination $zip
    $digest = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash
    Set-Content -LiteralPath "$zip.sha256" -Value $digest.ToLowerInvariant() -Encoding ASCII

    $manifest = Join-Path $work 'manifests'
    [void](New-Item -ItemType Directory -Path $manifest)
    # Windows PowerShell 5.1 UTF8 adds a BOM that older WinGet clients cannot
    # recognize before a first-line schema header. Emit UTF-8 without BOM.
    # The WinGet 1.11 client embeds schema 1.10.0. Keep local-install
    # manifests compatible; prepare newer catalog manifests separately.
    $id = 'AlonsoVNDev.CodeAgentHarness'
    $number = $Version.Substring(1)
    $url = "https://github.com/alonsovndev/code-agent-harness/releases/download/$Version/$filename"
    $manifestBody = @"
# yaml-language-server: `$schema=https://aka.ms/winget-manifest.version.1.10.0.schema.json
PackageIdentifier: $id
PackageVersion: $number
DefaultLocale: en-US
ManifestType: version
ManifestVersion: 1.10.0
"@
    [IO.File]::WriteAllText((Join-Path $manifest "$id.yaml"), ($manifestBody + [Environment]::NewLine), (New-Object Text.UTF8Encoding($false)))
    $manifestBody = @"
# yaml-language-server: `$schema=https://aka.ms/winget-manifest.defaultLocale.1.10.0.schema.json
PackageIdentifier: $id
PackageVersion: $number
PackageLocale: en-US
Publisher: AlonsoVNDev
PublisherUrl: https://github.com/alonsovndev
PublisherSupportUrl: https://github.com/alonsovndev/code-agent-harness/issues
PrivacyUrl: https://github.com/alonsovndev/code-agent-harness/blob/$Version/PRIVACY.md
PackageName: Code Agent Harness
PackageUrl: https://github.com/alonsovndev/code-agent-harness
License: MIT
LicenseUrl: https://github.com/alonsovndev/code-agent-harness/blob/$Version/LICENSE
ShortDescription: Standardized engineering workflows for AI coding tools.
Moniker: cah
Tags:
- ai
- cli
- developer-tools
- coding-agents
ManifestType: defaultLocale
ManifestVersion: 1.10.0
"@
    [IO.File]::WriteAllText((Join-Path $manifest "$id.locale.en-US.yaml"), ($manifestBody + [Environment]::NewLine), (New-Object Text.UTF8Encoding($false)))
    # Portable installers do not support a manifest Scope field; select user scope at install time.
    $manifestBody = @"
# yaml-language-server: `$schema=https://aka.ms/winget-manifest.installer.1.10.0.schema.json
PackageIdentifier: $id
PackageVersion: $number
InstallerType: zip
NestedInstallerType: portable
NestedInstallerFiles:
- RelativeFilePath: cah.exe
  PortableCommandAlias: cah
Commands:
- cah
Installers:
- Architecture: x64
  InstallerUrl: $url
  InstallerSha256: $digest
ManifestType: installer
ManifestVersion: 1.10.0
"@
    [IO.File]::WriteAllText((Join-Path $manifest "$id.installer.yaml"), ($manifestBody + [Environment]::NewLine), (New-Object Text.UTF8Encoding($false)))
    # The portable package is unsigned; integrity is bound by the manifest SHA-256.
    New-CahPackageZip -SourceDir $manifest -Destination $manifestZip
    Write-Host "Built $zip, checksum and WinGet manifests."
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force
}
