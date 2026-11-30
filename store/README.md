# Aset Play Store

File di folder ini siap diunggah ke **Play Console → Main store listing**.

| File | Ukuran | Kegunaan | Status |
|---|---|---|---|
| `icon-512.png` | 512×512 px, PNG | App icon di listing Play Store | siap |
| `feature-graphic-1024x500.png` | 1024×500 px, PNG 24-bit tanpa alpha | Feature graphic di listing | siap |
| `listing-short.txt` | 73 karakter | Short description | siap |
| `listing-full.txt` | 1349 karakter | Full description | siap |
| `screenshot-beranda.jpg` | 1080×2293 | Beranda / daftar event | siap |
| `screenshot-detail-event.jpg` | 1080×2293 | Detail event + tombol Daftar & Beli Tiket | siap |
| `screenshot-login.jpg` | 1080×2293 | Login (tombol Google saja) | siap |
| `screenshot-jelajahi.jpg` | 1080×2296 | Jelajahi event + filter | siap |
| `screenshot-tiket-qr.jpg` | 1080×2288 | Tiket aktif + QR check-in | siap |
| `screenshot-favorit.jpg` | 1080×2299 | Event tersimpan | siap |
| `screenshot-profil.jpg` | 1080×2293 | Halaman profil | siap |

Ketujuh file sudah lolos `check-screenshots.ps1` dan diambil dari perangkat
1080×2400 yang sudah di-crop status bar-nya. Urutan unggah di Play Console:
beranda → detail event → login → jelajahi → tiket → favorit → profil.

## Skrip bantu

| Skrip | Kegunaan |
|---|---|
| `capture-screenshots.ps1 -Name beranda` | Ambil screenshot langsung dari HP yang terhubung lewat `adb` |
| `check-screenshots.ps1` | Periksa semua `screenshot-*.jpg` terhadap aturan Play Console |

```powershell
# ambil satu per satu saat aplikasi terbuka di layar yang diinginkan
pwsh -File store\capture-screenshots.ps1 -Name beranda

# periksa seluruh screenshot sebelum diunggah
pwsh -File store\check-screenshots.ps1
```

`check-screenshots.ps1` menolak file dengan sisi terpendek < 320 px, sisi
terpanjang > 3840 px, transparansi (alpha), atau rasio > 2,3:1 — syarat keras
Play Console. Rasio di luar 9:16/16:9 hanya diberi catatan, bukan ditolak.

## Urutan screenshot

Play Store menerima **2–8 screenshot**. Ketujuh file di atas sudah lengkap:

1. Beranda / daftar event
2. Detail event + tombol **Daftar & Beli Tiket**
3. Login (Google saja, tanpa tombol Apple)
4. Jelajahi event + filter kategori
5. Tiket Saya dengan QR code
6. Event tersimpan / favorit
7. Profil

Spesifikasi:

- Format PNG atau JPEG, tanpa alpha.
- Sisi terpendek minimal 320 px, sisi terpanjang maksimal 3840 px.
- Rasio maksimal 2,3:1. 9:16/16:9 hanya rekomendasi untuk promosi
  large-format, bukan syarat upload.
- Jangan ada teks yang menyebut "simulasi" di screenshot; cukup di release
  notes dan di dalam aplikasi.

Cara cepat ambil dari perangkat yang terhubung:

```powershell
adb exec-out screencap -p > store\screenshot-beranda.png
```

## Catatan

- `icon-512.png` dibuat dari logo mark + wordmark di atas latar cream
  `#F4F1E8`, tanpa transparansi.
- Feature graphic memakai palet yang sama: cream, ink `#161310`, vermilion
  `#C63C14`.
- Ikon adaptive Android (di `android/app/src/main/res/`) memakai **mark saja**
  karena wordmark tidak terbaca pada ukuran 48 dp.
