# ============================================================
#  ΑΧΙΛΛΕΑΣ · ΔΗΜΟΣ ΦΑΡΣΑΛΩΝ 2026 — ΠΑΡΑΓΩΓΗ ΒΟΗΘΗΤΙΚΩΝ ΕΙΚΟΝΩΝ
#  Διαβάζει τους 20 πίνακες από Exhibition\ και φτιάχνει:
#    Exhibition\thumbs\01..20.jpg      (640 px)  — κάρτες / πλέγμα
#    presentation-assets\p01..p18.jpg  (1600 px) — διαφάνειες
#    hunt-assets\h00.jpg               (1600 px) — ηρωική εικόνα
#    hunt-assets\h01..h08.jpg          (1200 px) — σταθμοί κυνηγιού
#
#  Χρήση:
#    powershell -ExecutionPolicy Bypass -File .\tools\make-assets.ps1
#    powershell -ExecutionPolicy Bypass -File .\tools\make-assets.ps1 -Force
# ============================================================

[CmdletBinding()]
param(
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $root

Write-Host ''
Write-Host '  ΑΧΙΛΛΕΑΣ · παραγωγή εικόνων' -ForegroundColor Yellow
Write-Host ('  Φάκελος: ' + $root) -ForegroundColor DarkGray
Write-Host ''

$ffmpeg = Get-Command ffmpeg -ErrorAction SilentlyContinue
if (-not $ffmpeg) {
    Write-Host '  Χ Λείπει το ffmpeg από το PATH.' -ForegroundColor Red
    Write-Host '    Κατέβασέ το από https://ffmpeg.org/download.html και πρόσθεσε τον φάκελο bin στο PATH.' -ForegroundColor DarkGray
    exit 1
}

$script:made = 0
$script:skipped = 0
$script:missing = 0
$script:failed = 0

function New-Derivative {
    param(
        [Parameter(Mandatory = $true)][string]$SourcePath,
        [Parameter(Mandatory = $true)][string]$TargetPath,
        [Parameter(Mandatory = $true)][int]$Width
    )

    if (-not (Test-Path -LiteralPath $SourcePath)) {
        $script:missing += 1
        return
    }

    $targetDir = Split-Path -Parent $TargetPath
    if (-not (Test-Path -LiteralPath $targetDir)) {
        New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
    }

    if ((Test-Path -LiteralPath $TargetPath) -and -not $Force) {
        $sourceTime = (Get-Item -LiteralPath $SourcePath).LastWriteTime
        $targetTime = (Get-Item -LiteralPath $TargetPath).LastWriteTime
        if ($targetTime -ge $sourceTime) {
            $script:skipped += 1
            return
        }
    }

    & ffmpeg -y -nostdin -loglevel error -i $SourcePath -vf "scale=${Width}:-2:flags=lanczos" -q:v 4 $TargetPath

    if ($LASTEXITCODE -ne 0) {
        Write-Host ('  ! αποτυχία: ' + $TargetPath) -ForegroundColor Yellow
        $script:failed += 1
        return
    }

    Write-Host ('  + ' + $TargetPath) -ForegroundColor Green
    $script:made += 1
}

# --- 1. Thumbs έκθεσης (640 px) -----------------------------
Write-Host '  Thumbs έκθεσης' -ForegroundColor Cyan
for ($i = 1; $i -le 20; $i++) {
    $thumbName = '{0:D2}.jpg' -f $i
    New-Derivative `
        -SourcePath (Join-Path 'Exhibition' ($i.ToString() + '.jpg')) `
        -TargetPath (Join-Path 'Exhibition\thumbs' $thumbName) `
        -Width 640
}

# --- 2. Διαφάνειες (1600 px) -------------------------------
# Αντιστοίχιση διαφάνειας -> πίνακας (βλ. ASSETS.md § 2).
$slideMap = @(1, 1, 2, 3, 5, 4, 6, 7, 9, 10, 13, 16, 17, 19, 20, 2, 16, 20)

Write-Host ''
Write-Host '  Εικόνες παρουσίασης' -ForegroundColor Cyan
for ($i = 0; $i -lt $slideMap.Count; $i++) {
    $slideName = 'p{0:D2}.jpg' -f ($i + 1)
    New-Derivative `
        -SourcePath (Join-Path 'Exhibition' ($slideMap[$i].ToString() + '.jpg')) `
        -TargetPath (Join-Path 'presentation-assets' $slideName) `
        -Width 1600
}

# --- 3. Κυνήγι (h00 1600 px, h01-h08 1200 px) --------------
$huntMap = @(9, 4, 7, 8, 10, 17, 18, 16)

Write-Host ''
Write-Host '  Εικόνες κυνηγιού' -ForegroundColor Cyan
New-Derivative `
    -SourcePath (Join-Path 'Exhibition' '1.jpg') `
    -TargetPath (Join-Path 'hunt-assets' 'h00.jpg') `
    -Width 1600

for ($i = 0; $i -lt $huntMap.Count; $i++) {
    $stationName = 'h{0:D2}.jpg' -f ($i + 1)
    New-Derivative `
        -SourcePath (Join-Path 'Exhibition' ($huntMap[$i].ToString() + '.jpg')) `
        -TargetPath (Join-Path 'hunt-assets' $stationName) `
        -Width 1200
}

# --- Σύνοψη -------------------------------------------------
Write-Host ''
Write-Host '  Σύνοψη' -ForegroundColor Yellow
Write-Host ('    Δημιουργήθηκαν : ' + $script:made)
Write-Host ('    Ενημερωμένα    : ' + $script:skipped)
Write-Host ('    Λείπουν πηγές  : ' + $script:missing) -ForegroundColor DarkGray
Write-Host ('    Αποτυχίες      : ' + $script:failed) -ForegroundColor DarkGray
Write-Host ''

if ($script:missing -gt 0) {
    Write-Host '  Συμβουλή: όσα πρωτότυπα λείπουν τα δείχνει η σελίδα ως placeholder.' -ForegroundColor DarkGray
    Write-Host '  Ονόματα: Exhibition\1.jpg … Exhibition\20.jpg (βλ. ASSETS.md).' -ForegroundColor DarkGray
    Write-Host ''
}

if ($script:failed -gt 0) {
    exit 1
}
