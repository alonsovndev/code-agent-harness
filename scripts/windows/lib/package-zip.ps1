# ZIP file format helpers. Explicit entry names avoid framework-dependent separators.
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Assert-CahZipEntryName {
    param([string] $Name)
    if ([string]::IsNullOrWhiteSpace($Name) -or $Name -match '[\\:\x00-\x1f]' -or
        $Name.StartsWith('/') -or $Name.EndsWith('/') -or
        @($Name.Split('/') | Where-Object { $_ -in @('', '.', '..') -or $_ -match '[. ]$' }).Count) {
        throw "Unsafe or noncanonical ZIP entry: $Name"
    }
}

function Assert-CahPackageZip {
    param([string] $Path)
    $archive = [IO.Compression.ZipFile]::OpenRead($Path)
    try {
        if ($archive.Entries.Count -eq 0) { throw 'Empty package archive.' }
        # Windows paths are case-insensitive. Reject collisions, including file/parent conflicts.
        $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
        foreach ($entry in $archive.Entries) {
            Assert-CahZipEntryName $entry.FullName
            if (-not $seen.Add($entry.FullName)) { throw "Duplicate ZIP path: $($entry.FullName)" }
        }
        foreach ($name in $seen) {
            $parent = $name
            while ($parent.Contains('/')) {
                $parent = $parent.Substring(0, $parent.LastIndexOf('/'))
                if ($seen.Contains($parent)) { throw "ZIP file conflicts with directory: $parent" }
            }
        }
    } finally { $archive.Dispose() }
}

function New-CahPackageZip {
    param([string] $SourceDir, [string] $Destination)
    $root = [IO.Path]::GetFullPath($SourceDir).TrimEnd('\','/')
    $items = @(Get-ChildItem -LiteralPath $root -Recurse -Force)
    foreach ($item in $items) {
        if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
            throw "Refusing reparse point in package: $($item.FullName)"
        }
    }
    $files = @($items | Where-Object { -not $_.PSIsContainer } | Sort-Object FullName)
    $archive = [IO.Compression.ZipFile]::Open($Destination, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in $files) {
            $name = $file.FullName.Substring($root.Length + 1).Replace('\','/')
            Assert-CahZipEntryName $name
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $archive, $file.FullName, $name, [IO.Compression.CompressionLevel]::Optimal
            )
        }
    } finally { $archive.Dispose() }
    Assert-CahPackageZip -Path $Destination
}
