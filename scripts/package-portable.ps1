[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Executable,

    [string]$Version = "1.0.0",

    [string]$OutputDirectory = "dist"
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$gameRoot = Join-Path $repoRoot "Game\MetalSlug"
$resolvedExecutable = (Resolve-Path -LiteralPath $Executable).Path
$repoRootPrefix = [System.IO.Path]::GetFullPath($repoRoot).TrimEnd(
    [System.IO.Path]::DirectorySeparatorChar,
    [System.IO.Path]::AltDirectorySeparatorChar
) + [System.IO.Path]::DirectorySeparatorChar
$outputRoot = [System.IO.Path]::GetFullPath((Join-Path $repoRoot $OutputDirectory))
$stageRoot = Join-Path $outputRoot "DX2D-METALSLUG"
$zipName = "DX2D-METALSLUG-Portable-Win32-v$Version.zip"
$zipPath = Join-Path $outputRoot $zipName
$checksumPath = "$zipPath.sha256"

if (-not $outputRoot.StartsWith($repoRootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Output directory must remain inside the repository."
}

New-Item -ItemType Directory -Force -Path $outputRoot | Out-Null
if (Test-Path -LiteralPath $stageRoot) {
    Remove-Item -LiteralPath $stageRoot -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $stageRoot | Out-Null

Copy-Item -LiteralPath $resolvedExecutable -Destination (Join-Path $stageRoot "DX2D-METALSLUG.exe")
Copy-Item -LiteralPath (Join-Path $gameRoot "fmodex.dll") -Destination $stageRoot

foreach ($directory in @("_Shaders", "_Textures", "_Sounds", "GroundData")) {
    $source = Join-Path $gameRoot $directory
    if (-not (Test-Path -LiteralPath $source)) {
        throw "Required runtime directory is missing: $source"
    }
    Copy-Item -LiteralPath $source -Destination $stageRoot -Recurse
}

Copy-Item -LiteralPath (Join-Path $repoRoot "packaging\README.txt") -Destination $stageRoot
Copy-Item -LiteralPath (Join-Path $repoRoot "packaging\THIRD_PARTY_NOTICES.txt") -Destination $stageRoot

$licensesRoot = Join-Path $stageRoot "LICENSES"
New-Item -ItemType Directory -Force -Path $licensesRoot | Out-Null
Copy-Item -LiteralPath (Join-Path $gameRoot "_Libraries\ImGui\LICENSE.txt") `
    -Destination (Join-Path $licensesRoot "Dear-ImGui-LICENSE.txt")
Copy-Item -LiteralPath (Join-Path $repoRoot "vcpkg_installed\x86-windows-static\share\directxtk\copyright") `
    -Destination (Join-Path $licensesRoot "DirectXTK-LICENSE.txt")

$required = @(
    "DX2D-METALSLUG.exe",
    "fmodex.dll",
    "_Shaders",
    "_Textures",
    "_Sounds",
    "GroundData",
    "README.txt",
    "THIRD_PARTY_NOTICES.txt",
    "LICENSES\Dear-ImGui-LICENSE.txt",
    "LICENSES\DirectXTK-LICENSE.txt"
)
foreach ($item in $required) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $item))) {
        throw "Portable package validation failed: $item"
    }
}

if (Test-Path -LiteralPath $zipPath) {
    Remove-Item -LiteralPath $zipPath -Force
}
Compress-Archive -LiteralPath $stageRoot -DestinationPath $zipPath -CompressionLevel Optimal

$hash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
Set-Content -LiteralPath $checksumPath -Value "$hash  $zipName" -Encoding ascii

Write-Output "Package: $zipPath"
Write-Output "SHA256:  $checksumPath"
