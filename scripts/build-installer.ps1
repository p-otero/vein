[CmdletBinding()]
param(
    [string]$Version = "0.2.1",
    [string]$Exe = "dist\vein.exe"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Find-Iscc {
    $command = Get-Command ISCC.exe -ErrorAction SilentlyContinue
    if ($null -ne $command) { return $command.Source }

    foreach ($candidate in @(
        (Join-Path ${env:ProgramFiles(x86)} "Inno Setup 6\ISCC.exe"),
        (Join-Path $env:LOCALAPPDATA "Programs\Inno Setup 6\ISCC.exe")
    )) {
        if (Test-Path -LiteralPath $candidate) { return $candidate }
    }
    return $null
}

$iscc = Find-Iscc
if ([string]::IsNullOrEmpty($iscc)) {
    Write-Host "Inno Setup not found; installing JRSoftware.InnoSetup."
    winget install --id JRSoftware.InnoSetup -e --silent --accept-package-agreements --accept-source-agreements | Out-Host
    $iscc = Find-Iscc
}
if ([string]::IsNullOrEmpty($iscc)) {
    throw "Inno Setup compiler (ISCC.exe) is unavailable."
}

$root = Split-Path -Parent $PSScriptRoot
$script = Join-Path $root "installer\vein.iss"
$source = (Resolve-Path -LiteralPath $Exe).Path

for ($attempt = 1; $attempt -le 3; $attempt++) {
    & $iscc "/DAppVersion=$Version" "/DSourceExe=$source" $script | Out-Host
    if ($LASTEXITCODE -eq 0) { break }
    if ($attempt -eq 3) {
        throw "Inno Setup failed with exit code $LASTEXITCODE."
    }
    Write-Host "Inno Setup failed (attempt $attempt) with exit code $LASTEXITCODE; retrying."
    Start-Sleep -Seconds (5 * $attempt)
}

$installer = Join-Path $root "dist\Vein-$Version-setup.exe"
if (-not (Test-Path -LiteralPath $installer)) {
    throw "Expected installer was not produced: $installer"
}
Write-Output $installer
