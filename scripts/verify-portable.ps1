[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Package,

    [int]$LaunchSeconds = 5
)

$ErrorActionPreference = "Stop"

$zipPath = (Resolve-Path -LiteralPath $Package).Path
$checksumPath = "$zipPath.sha256"
if (-not (Test-Path -LiteralPath $checksumPath)) {
    throw "Checksum file is missing: $checksumPath"
}

$expectedHash = ((Get-Content -LiteralPath $checksumPath -Raw).Trim() -split "\s+")[0]
$actualHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($expectedHash -ne $actualHash) {
    throw "SHA-256 mismatch. Expected $expectedHash, got $actualHash"
}

$testRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("dx2d-portable-" + [Guid]::NewGuid())
try {
    Expand-Archive -LiteralPath $zipPath -DestinationPath $testRoot
    $packageRoot = Join-Path $testRoot "DX2D-METALSLUG"
    $executable = Join-Path $packageRoot "DX2D-METALSLUG.exe"

    foreach ($item in @(
        "DX2D-METALSLUG.exe", "fmodex.dll", "_Shaders", "_Textures",
        "_Sounds", "GroundData", "README.txt", "THIRD_PARTY_NOTICES.txt",
        "LICENSES\Dear-ImGui-LICENSE.txt", "LICENSES\DirectXTK-LICENSE.txt"
    )) {
        if (-not (Test-Path -LiteralPath (Join-Path $packageRoot $item))) {
            throw "Package item is missing: $item"
        }
    }

    $dumpbin = Get-Command dumpbin.exe -ErrorAction SilentlyContinue
    if (-not $dumpbin) {
        $vswhere = Join-Path ${env:ProgramFiles(x86)} "Microsoft Visual Studio\Installer\vswhere.exe"
        if (Test-Path -LiteralPath $vswhere) {
            $vsRoot = & $vswhere -latest -products * `
                -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 `
                -property installationPath
            $dumpbinPath = Get-ChildItem -Path (Join-Path $vsRoot "VC\Tools\MSVC\*\bin\Hostx64\x86\dumpbin.exe") `
                -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1
            if ($dumpbinPath) {
                $dumpbin = $dumpbinPath
            }
        }
    }
    if (-not $dumpbin) {
        throw "dumpbin.exe is required for the Portable dependency check."
    }

    $headers = & $dumpbin.FullName /headers $executable | Out-String
    if ($headers -notmatch "machine \(x86\)") {
        throw "Portable executable is not Win32 (x86)."
    }

    $dependencies = & $dumpbin.FullName /dependents $executable | Out-String
    foreach ($name in @("VCRUNTIME", "MSVCP", "UCRTBASE", "api-ms-win-crt")) {
        if ($dependencies -match [regex]::Escape($name)) {
            throw "Portable executable has a forbidden runtime dependency: $name"
        }
    }

    if ($LaunchSeconds -gt 0) {
        $process = Start-Process -FilePath $executable -WorkingDirectory $testRoot -PassThru
        Start-Sleep -Seconds $LaunchSeconds
        if ($process.HasExited) {
            throw "Executable exited during the $LaunchSeconds-second launch check (exit code $($process.ExitCode))."
        }
        Stop-Process -Id $process.Id -Force
        Wait-Process -Id $process.Id -ErrorAction SilentlyContinue
    }

    Write-Output "PASS: checksum, package structure, dependency scan, and launch check"
}
finally {
    if (Test-Path -LiteralPath $testRoot) {
        Remove-Item -LiteralPath $testRoot -Recurse -Force
    }
}
