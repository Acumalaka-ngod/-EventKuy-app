# Ambil screenshot Play Store dari perangkat Android yang terhubung.
#
# Pemakaian:
#   pwsh -File store\capture-screenshots.ps1 -Name beranda
#
# Skrip menolak mengambil gambar bila layar masih terkunci, supaya tidak
# menghasilkan screenshot layar kunci yang tidak berguna.
#
# Prasyarat:
#   - HP terhubung lewat USB, USB debugging aktif, dan sudah di-unlock.
#   - Aplikasi EventKuy sedang tampil di layar.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[a-z0-9][a-z0-9-]*$')]
    [string]$Name
)

$ErrorActionPreference = 'Stop'

$adb = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
if (-not (Test-Path $adb)) {
    throw "adb tidak ditemukan di $adb"
}

$state = & $adb shell dumpsys window 2>&1
if ($state -match 'isKeyguardShowing=true') {
    throw 'Layar masih terkunci. Buka kunci HP lalu jalankan ulang skrip ini.'
}

$out = Join-Path $PSScriptRoot "screenshot-$Name.png"
& $adb exec-out screencap -p > $out

$file = Get-Item $out
if ($file.Length -lt 20KB) {
    Remove-Item $out -Force
    throw "Screenshot gagal: hanya $([math]::Round($file.Length / 1KB, 1)) KB. Pastikan aplikasi tampil di layar."
}

# Validasi dimensi: Play Store butuh sisi terpendek >= 320 px.
Add-Type -AssemblyName System.Drawing
$img = [System.Drawing.Image]::FromFile($out)
$w = $img.Width
$h = $img.Height
$img.Dispose()

$short = [Math]::Min($w, $h)
if ($short -lt 320) {
    throw "Resolusi $w x $h terlalu kecil (sisi terpendek $short px, minimal 320 px)."
}

Write-Host "OK  $($file.Name)  $w x $h  $([math]::Round($file.Length / 1KB, 1)) KB"
