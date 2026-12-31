param(
    [string]$Blood = $env:BLOOD_BIN,
    [string]$Version = "0.2.2"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$path = $env:Path
Push-Location $root
try {
    if (-not $Blood) {
        # Each Blood rejects the lock of another, so the lock says which one builds.
        $Blood = "blood"
        if ((Get-Content package.lock -Raw) -match 'ref: "refs/tags/v([0-9][^"]*)"') {
            $pinned = "$env:LOCALAPPDATA\Programs\Blood\versions\$($Matches[1])\bin\blood.exe"
            if (Test-Path -LiteralPath $pinned -PathType Leaf) {
                $Blood = $pinned
                # The `blood` command of the PATH may add Clang by itself; this one does not.
                $llvm = "$env:ProgramFiles\LLVM\bin"
                if (-not (Get-Command clang -ErrorAction SilentlyContinue) -and (Test-Path $llvm)) { $env:Path = "$llvm;$env:Path" }
            }
        }
    }
    Write-Host "Building with $Blood"
    New-Item -ItemType Directory -Force dist | Out-Null
    & $Blood build --release --opt s --lto full -o dist\vein-raw.exe
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    python scripts\package.py dist\vein-raw.exe dist\vein.exe assets\vein.ico $Version
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    Remove-Item dist\vein-raw.exe -ErrorAction SilentlyContinue
    Write-Host "Built dist\vein.exe"
} finally {
    $env:Path = $path
    Pop-Location
}
