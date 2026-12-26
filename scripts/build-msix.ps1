[CmdletBinding()]
param(
    [string]$Version = "0.2.2",
    [string]$Exe = "dist\vein.exe"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Find-MakeAppx {
    $cmd = Get-Command makeappx.exe -ErrorAction SilentlyContinue
    if ($null -ne $cmd) { return $cmd.Source }

    $kits = Get-ChildItem "C:\Program Files (x86)\Windows Kits\10\bin\*\x64\makeappx.exe" -ErrorAction SilentlyContinue |
        Sort-Object FullName
    if ($kits) { return ($kits | Select-Object -Last 1).FullName }
    return $null
}

$makeappx = Find-MakeAppx
if ([string]::IsNullOrEmpty($makeappx)) {
    throw "Windows SDK makeappx.exe not found."
}

$root = Split-Path -Parent $PSScriptRoot
$source = (Resolve-Path -LiteralPath $Exe).Path
$iconPng = Join-Path $root "assets\vein.png"
$manifestTemplate = Join-Path $root "packaging\msix\AppxManifest.xml"

# MSIX requires strictly numeric Major.Minor.Build.Revision.
$baseVersion = ($Version -split '-')[0]
$parts = @($baseVersion -split '\.')
while ($parts.Count -lt 3) { $parts += "0" }
$msixThree = ($parts[0..2] -join '.')

$stage = Join-Path $root "dist\msix-stage"
if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
$assetsDir = Join-Path $stage "Assets"
$licDir = Join-Path $stage "licenses"
New-Item -ItemType Directory -Force -Path $assetsDir, $licDir | Out-Null

Copy-Item -LiteralPath $source -Destination (Join-Path $stage "vein.exe")
Copy-Item -LiteralPath (Join-Path $root "LICENSE") -Destination (Join-Path $licDir "LICENSE.txt")
Copy-Item -LiteralPath (Join-Path $root "OFL.txt") -Destination (Join-Path $licDir "Geist-OFL.txt")
Copy-Item -LiteralPath (Join-Path $root "LUCIDE-LICENSE.txt") -Destination (Join-Path $licDir "LUCIDE-LICENSE.txt")

$manifestXml = (Get-Content -LiteralPath $manifestTemplate -Raw).Replace("__VERSION__", $msixThree)
[System.IO.File]::WriteAllText((Join-Path $stage "AppxManifest.xml"), $manifestXml, [System.Text.UTF8Encoding]::new($false))

Add-Type -AssemblyName System.Drawing
$srcImg = [System.Drawing.Image]::FromFile($iconPng)
try {
    $specs = @(
        @{ Name = "StoreLogo.png";       W = 50;  H = 50;  Pad = 0.06 }
        @{ Name = "Square44x44Logo.png"; W = 44;  H = 44;  Pad = 0.04 }
        @{ Name = "SmallTile.png";       W = 71;  H = 71;  Pad = 0.14 }
        @{ Name = "Square150x150Logo.png"; W = 150; H = 150; Pad = 0.18 }
        @{ Name = "Wide310x150Logo.png"; W = 310; H = 150; Pad = 0.20 }
        @{ Name = "LargeTile.png";       W = 310; H = 310; Pad = 0.22 }
        @{ Name = "SplashScreen.png";    W = 620; H = 300; Pad = 0.26 }
    )
    foreach ($s in $specs) {
        $bmp = New-Object System.Drawing.Bitmap($s.W, $s.H, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        try {
            $g = [System.Drawing.Graphics]::FromImage($bmp)
            try {
                $g.Clear([System.Drawing.Color]::Transparent)
                $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
                $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
                $side = [int][Math]::Round([Math]::Min($s.W, $s.H) * (1.0 - 2.0 * $s.Pad))
                $x = [int][Math]::Floor(($s.W - $side) / 2.0)
                $y = [int][Math]::Floor(($s.H - $side) / 2.0)
                $g.DrawImage($srcImg, $x, $y, $side, $side)
            } finally {
                $g.Dispose()
            }
            $bmp.Save((Join-Path $assetsDir $s.Name), [System.Drawing.Imaging.ImageFormat]::Png)
        } finally {
            $bmp.Dispose()
        }
    }
} finally {
    $srcImg.Dispose()
}

$outMsix = Join-Path $root "dist\EskaisVein-$Version-x64.msix"
if (Test-Path -LiteralPath $outMsix) { Remove-Item -LiteralPath $outMsix -Force }

& $makeappx pack /d $stage /p $outMsix /o | Out-Host
if ($LASTEXITCODE -ne 0) {
    throw "makeappx pack failed with exit code $LASTEXITCODE."
}

Remove-Item -LiteralPath $stage -Recurse -Force
if (-not (Test-Path -LiteralPath $outMsix)) {
    throw "Expected MSIX package was not produced: $outMsix"
}
Write-Output $outMsix
