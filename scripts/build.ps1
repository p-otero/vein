param(
    [string]$Blood = $(if ($env:BLOOD_BIN) { $env:BLOOD_BIN } else { "blood" }),
    [string]$Version = "0.2.1"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
    New-Item -ItemType Directory -Force dist | Out-Null
    & $Blood build --release --opt s --lto full -o dist\vein-raw.exe
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    python scripts\package.py dist\vein-raw.exe dist\vein.exe assets\vein.ico $Version
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    Remove-Item dist\vein-raw.exe -ErrorAction SilentlyContinue
    Write-Host "Built dist\vein.exe"
} finally {
    Pop-Location
}
