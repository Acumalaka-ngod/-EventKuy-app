# Periksa screenshot Play Store sebelum diunggah.
#
# Pemakaian:
#   pwsh -File store\check-screenshots.ps1
#
# Menaruh file: salin screenshot dari HP ke folder store\ dengan nama
# screenshot-*.png atau screenshot-*.jpg, lalu jalankan skrip ini.
#
# Aturan Play Console yang diperiksa:
#   - format PNG atau JPEG
#   - sisi terpendek minimal 320 px
#   - sisi terpanjang maksimal 3840 px
#   - rasio maksimal 2,3:1 (syarat resmi; 9:16/16:9 hanya rekomendasi)
#   - tidak memakai transparansi (alpha)

[CmdletBinding()]
param(
    [string]$Folder = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$files = Get-ChildItem $Folder -File |
    Where-Object { $_.BaseName -like 'screenshot*' -and $_.Extension -match '^\.(png|jpg|jpeg)$' } |
    Sort-Object Name

if (-not $files) {
    Write-Host "Belum ada file screenshot-*.png / screenshot-*.jpg di $Folder" -ForegroundColor Yellow
    Write-Host 'Salin screenshot dari HP ke folder itu, lalu jalankan ulang skrip ini.'
    exit 1
}

$problems = 0

foreach ($f in $files) {
    $img = [System.Drawing.Image]::FromFile($f.FullName)
    try {
        $w = $img.Width
        $h = $img.Height
        $hasAlpha = $img.PixelFormat.ToString() -match 'Argb|PAlpha'
    }
    finally {
        $img.Dispose()
    }

    $short = [Math]::Min($w, $h)
    $long = [Math]::Max($w, $h)
    $ratio = [Math]::Round($long / $short, 3)

    $issues = @()
    if ($short -lt 320) { $issues += "sisi terpendek $short px (< 320)" }
    if ($long -gt 3840) { $issues += "sisi terpanjang $long px (> 3840)" }
    if ($hasAlpha) { $issues += 'masih memakai alpha/transparansi' }
    if ($ratio -gt 2.3) { $issues += "rasio $ratio (> 2.3:1, ditolak Play Console)" }

    $notes = @()
    if ($ratio -lt 1.5 -or $ratio -gt 2.0) {
        $notes += "rasio $ratio di luar 9:16/16:9 (tidak apa-apa, tapi tidak dapat promosi large-format)"
    }

    $size = [math]::Round($f.Length / 1KB, 1)
    if ($issues.Count -eq 0) {
        Write-Host ("OK    {0,-34} {1} x {2}  {3} KB" -f $f.Name, $w, $h, $size) -ForegroundColor Green
    }
    else {
        $problems++
        Write-Host ("GAGAL {0,-34} {1} x {2}  {3} KB" -f $f.Name, $w, $h, $size) -ForegroundColor Red
        foreach ($i in $issues) { Write-Host "        - $i" -ForegroundColor Red }
    }
    foreach ($note in $notes) {
        Write-Host "        catatan: $note" -ForegroundColor Yellow
    }
}

Write-Host ''
if ($files.Count -lt 2) {
    Write-Host "Jumlah screenshot: $($files.Count). Play Store butuh minimal 2." -ForegroundColor Yellow
}
else {
    Write-Host "Jumlah screenshot: $($files.Count) (Play Store menerima 2-8)."
}

if ($problems -gt 0) {
    Write-Host "$problems file bermasalah dan akan ditolak Play Console." -ForegroundColor Red
    exit 1
}

Write-Host 'Semua screenshot siap diunggah.' -ForegroundColor Green
