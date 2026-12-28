# EventKuy — Launch Checklist

Status per 22 Desember 2026. Centang item setelah benar-benar dijalankan.

## 1. Ikon & aset visual

- [x] Legacy icon `mipmap-mdpi` … `mipmap-xxxhdpi` (48/72/96/144/192 px)
- [x] Adaptive icon foreground 108/162/216/324/432 px (mark saja)
- [x] `mipmap-anydpi-v26/ic_launcher.xml`
- [x] `values/colors.xml` → `ic_launcher_background` = `#F4F1E8`
- [x] Ikon Play Store 512×512 → `store/icon-512.png`
- [x] Feature graphic 1024×500 → `store/feature-graphic-1024x500.png`
- [x] Screenshot aplikasi — 7 file di `store/` lolos `store/check-screenshots.ps1`
      (rasio 2,12–2,13, di luar 9:16/16:9; tidak dapat promo large-format)
- [x] Privacy policy & delete account di-host publik (GitHub Pages): diperbarui
      18 Des 2026 dengan bagian Crashlytics, diverifikasi live 22 Des 2026 —
      https://acumalaka-ngod.github.io/-EventKuy-app/privacy-policy.html dan
      https://acumalaka-ngod.github.io/-EventKuy-app/delete-account.html
      (keduanya HTTP 200; isi sama dengan `docs/privacy-policy.html` dan
      `docs/delete-account.html`).
- [ ] Privacy policy URL + account deletion URL dimasukkan ke Play Console.

## 2. Supabase

Status project live per 22 Desember 2026: seluruh migrasi wajib saat itu sudah
diterapkan, termasuk `organizer_reporting.sql` (RPC `organizer_transactions()`
mengembalikan HTTP 200) dan `organizer_single_event.sql` (batas satu event per
organizer aktif). Per 28 Desember 2026 ada migrasi baru
`organizer_password_guard.sql` yang wajib dijalankan manual. Daftar di bawah
adalah urutan yang dipakai ulang untuk database baru; detail ada di
`supabase/RUN_ORDER.md`.

- [x] `schema.sql`
- [x] `p2_event_content.sql`
- [x] `p2_notifications.sql`
- [x] `p2_checkout_buyer.sql`
- [x] `qty_voucher_stock.sql`
- [x] `notification_generation.sql`
- [ ] `push_webhook.sql` (opsional, hanya kalau Edge Function `send-push` dipakai
      untuk push otomatis via webhook)
- [x] `avatars.sql`
- [x] `realtime_tickets.sql`
- [x] `seed.sql` (voucher `EVENTKUY`, `DISKON10`, 7 event demo)
- [x] `security_hardening.sql` — versi final RPC/RLS/pembayaran
- [x] `organizer_reporting.sql` — RPC `organizer_transactions()` untuk layar
      Peserta dan Laporan organizer
- [x] `organizer_single_event.sql` — batas satu event per organizer
      (unique index + trigger + grant hapus event tanpa tiket)
- [ ] `organizer_password_guard.sql` — **terakhir**; trigger `auth.users`
      menolak perubahan password organizer/admin (jalankan manual di SQL
      Editor project live)
- [ ] Redirect URL reset password di Authentication → URL Configuration:
      `eventkuy://reset-password` + `https://acumalaka-ngod.github.io/-EventKuy-app/`
      + URL dev (lihat `RUN_ORDER.md`)
- [ ] Deploy web ke GitHub Pages via `.github/workflows/deploy-web.yml`
      (isi secrets `SUPABASE_URL`/`SUPABASE_ANON_KEY`, ubah Settings → Pages →
      Source ke **GitHub Actions**), lalu verifikasi
      `https://acumalaka-ngod.github.io/-EventKuy-app/` HTTP 200
- [ ] Custom SMTP Auth (Brevo) aktif agar reset password terkirim ke semua
      pengguna (lihat README bagian Lupa Password)
- [ ] Uji email reset password nyata: pengguna biasa berhasil reset, akun
      organizer/admin ditolak
- [ ] Verifikasi read-only pasca-migrasi `organizer_single_event.sql`:
      probe `DELETE` id yang tidak ada = 204 (bukan 403) dan index
      `events_one_per_organizer_idx` ada — catat hasilnya di sini.
- [ ] Reload schema cache (Project Settings → API → Reload) setelah migrasi
      terakhir — pastikan sudah dilakukan.
- [ ] Rate limit di Authentication → Rate Limits (lihat saran di `RUN_ORDER.md`)

Jangan jalankan: `storage.sql`, `account_deletion.sql`,
`voucher_single_use.sql`, `organizer_events.sql` (sudah digantikan
`security_hardening.sql`).

## 3. Verifikasi backend

- [ ] `pwsh -File tool/verify-supabase.ps1` lolos — belum dijalankan
      (membuat akun dan favorit uji di produksi)
- [x] `pwsh -File tool/verify-organizer.ps1` lolos (17 Des 2026)
- [ ] `pwsh -File tool/verify-e2e.ps1` lolos — belum dijalankan
      (membuat tiket, transaksi, dan check-in uji di produksi)
- [x] RPC `organizer_transactions()` mengembalikan data (HTTP 200, 3 baris)
- [x] RPC `checkout` menghitung ulang harga di server (tidak menerima `total`
      dari client) — diverifikasi di `security_hardening.sql`
- [x] Voucher single-use global — `voucher_redemptions.code` primary key +
      constraint `quota <= 1` — diverifikasi di `security_hardening.sql`

## 4. Keamanan aplikasi

- [x] Password minimal 8 karakter + huruf besar/kecil/angka/simbol
- [x] Reset password hanya untuk akun `pengguna`; organizer/admin tidak bisa
      ganti/reset password (UI + provider + trigger database)
- [x] `googleWebClientId` tidak lagi punya default di source
- [x] Mock API tidak diimpor di kode produksi
- [x] Rate limit lokal login/register/reset password
      (`lib/core/attempt_limiter.dart`)
- [x] Tidak ada service role key / password di skrip repo
- [x] `supabase.local.json`, `supabase.release.json`, `google-services.json`,
      `android/key.properties`, keystore, dan `release/` tidak masuk git
      (diverifikasi 17 Des 2026)
- [x] Email akun E2E organizer tidak ada di dalam AAB
- [x] Crash monitoring Firebase Crashlytics (`firebase_crashlytics` 4.3.10):
      error Flutter (`FlutterError.onError`) dan error platform
      (`PlatformDispatcher.onError`) dilaporkan sebagai fatal; collection
      aktif di build release, nonaktif di debug
- [ ] Verifikasi laporan crash test muncul di Firebase Crashlytics Console
      dari build release/internal testing (perlu perangkat + login Firebase)

## 5. Build

- [x] `flutter analyze` — bersih
- [x] `flutter test` — 340/340 lulus
- [x] `flutter build appbundle --release --dart-define-from-file=supabase.release.json`
      (tanpa `--obfuscate`; opsional)
- [x] AAB build 4 di-rebuild dari commit `c8a500a` (21 Des 2026) dan disalin ke
      `release/EventKuy-1.0.1-build4-release.aab` — 75.972.166 byte (±72,5 MB),
      SHA-256 `9E476F9EE6EA4ACA6D555574C0828C66FE1154BC7C5400E7C7FB9CB334464B27`;
      checksum ada di `release/SHA256SUMS.txt`
- [x] AAB ditandatangani keystore release (`CN=EventKuy`, SHA-256
      `F8:7A:…:D0:96`, sama dengan build3; `jarsigner -verify` = `jar verified`)
- [x] `versionName` = `1.0.1`, `versionCode` = `4`, `minSdk` = 24,
      `targetSdkVersion` = 36
- [x] `supabase.release.json` hanya berisi `SUPABASE_URL`, `SUPABASE_ANON_KEY`,
      `GOOGLE_WEB_CLIENT_ID` (gitignored)
- [x] 16 KB page size — Flutter 3.47.9 mendukung
- [ ] Cek `versionCode` 4 belum dipakai di Play Console; kalau sudah, rebuild `1.0.1+5`
- [x] SHA-1 upload `7F:96:A7:9E:B1:71:E3:5D:F6:5C:11:38:40:6B:0B:73:EB:AC:D7:16`
      dan Play App Signing `B3:A0:00:B5:2D:1D:34:19:22:16:9E:F6:67:68:9E:E7:40:AE:9B:9E`
      sudah terdaftar di `android/app/google-services.json` (lokal, gitignored)
      bersama SHA-1 debug `76:D6:…` dan `47:F9:…`
- [ ] Opsional: build ulang dengan `--obfuscate --split-debug-info=build/symbols`
      lalu simpan `build/symbols` untuk membaca stack trace ter-obfuscate

## 6. Play Console

- [ ] Upload AAB `1.0.1+4` → Internal testing (artefak siap di
      `release/EventKuy-1.0.1-build4-release.aab`)
- [x] Play App Signing aktif — sertifikat App Signing SHA-1
      `B3:A0:00:B5:2D:1D:34:19:22:16:9E:F6:67:68:9E:E7:40:AE:9B:9E`
- [ ] Uji di perangkat: login Google, daftar, cari event, checkout, e-tiket,
      scan QR kamera, buat event + upload poster, atur kuota, Peserta, Laporan.
      Yang sudah: APK release 1.0.1+4 terpasang di Realme RMX3371 (Android 14),
      launch tanpa crash/ANR, dan stress test read-only lulus (lihat bagian 8).
      Belum: scan QR kamera dan alur organizer live dengan data nyata.
- [ ] Isi App access — akun demo reviewer (email/password) karena aplikasi butuh login
- [ ] Isi store listing: judul, deskripsi pendek/panjang, ikon 512, feature graphic,
      screenshot (aset di `store/`)
- [ ] Isi Data safety form (termasuk Crash logs + Diagnostics karena
      Crashlytics; data dikirim otomatis, tidak dibagikan untuk iklan)
- [ ] Isi Content rating questionnaire
- [ ] Tambahkan privacy policy URL + account deletion URL (lihat bagian 1)
- [x] Syarat closed testing terpenuhi — ≥12 penguji selama 14 hari
      (konfirmasi pemilik akun, 22 Des 2026); masukan tester sudah
      ditindaklanjuti lewat perbaikan di aplikasi
- [ ] Kirim formulir "Mengajukan permohonan akses ke produksi" — draf jawaban
      di `docs/play-production-access.md`; lengkapi angka `[X]`/`[Y]` dari
      Play Console → Testing → Closed testing sebelum dikirim
- [ ] Release notes: sebutkan **pembayaran masih mode simulasi** (draf di
      `docs/play-production-access.md`)
- [ ] Review release → Start rollout

## 7. Catatan pembayaran

- [x] Mode default `simulation` (`app_settings.payment_mode`)
- [x] Notifikasi "Mode simulasi: tidak ada dana yang ditarik." tampil setelah checkout
- [x] Penjelasan ada di Help Center
- [ ] Sebutkan juga di release notes Play Store
- [ ] Saat beralih ke Midtrans: set `payment_mode = 'live'`, deploy webhook,
      verifikasi signature, lalu uji `confirm_payment` / `fail_payment`

## 8. Stress test perangkat (21 Des 2026)

- [x] Integration test read-only ditambahkan:
      `integration_test/stress_read_only_test.dart` + `test_driver/integration_test.dart`
      (commit `c8a500a`, dev dependency `integration_test`). Skenario tidak
      melakukan checkout, create, delete, atau favorit ke Supabase produksi.
- [x] Dijalankan di **Realme RMX3371 (Android 14)** memakai build `1.0.1+4`:
      15 iterasi, 75 pindah tab, 15 refresh Beranda, 15 detail event dibuka &
      ditutup, 30 scroll, **0 exception**, 0 kegagalan, durasi 106 detik.
- [x] Memori: PSS 133–279 MB (rata-rata ±240 MB, 34 sampel, akhir 252 MB);
      tidak ada OOM.
- [x] Logcat: tidak ada `FATAL EXCEPTION` / ANR untuk `com.eventkuy.app`;
      hanya log StrictMode internal Firebase pada mode profile.
- [x] APK release `1.0.1+4` terpasang dan launch tanpa crash/ANR di Realme
      (`versionName=1.0.1`, `versionCode=4`).
- Catatan: build Play lama `1.0.0+3` di-uninstall dari HP karena memakai Play
  App Signing dan tidak bisa ditimpa APK lokal; data lokal aplikasi lama ikut
  terhapus.

## 9. Catatan audit — diperbarui 22 Desember 2026

Sudah selesai sejak audit 17 Des 2026:

- `flutter test` naik dari 338 menjadi **340/340 lulus**; `flutter analyze` bersih.
- `organizer_single_event.sql` sudah diterapkan; tidak ada migrasi manual tertunda.
- SHA-1 upload + Play App Signing sudah terdaftar di `google-services.json`
  lokal dan Play App Signing aktif.
- Kebijakan privasi web sudah memuat bagian Crashlytics dan terverifikasi live.
- AAB build 4 di-rebuild dari `c8a500a` dan checksum diperbarui.
- Syarat closed testing (≥12 penguji, 14 hari) terpenuhi menurut pemilik akun;
  masukan tester sudah ditindaklanjuti.
- Stress test read-only di perangkat lulus (lihat bagian 8).

Blocker / pekerjaan tersisa:

- Upload AAB `1.0.1+4` ke Play Console dan cek `versionCode` 4 belum terpakai.
- Isi App access (akun demo reviewer), Data safety, Content rating, store
  listing, privacy/delete URL, dan kirim formulir permohonan akses produksi.
- Verifikasi laporan crash test di Firebase Crashlytics Console.
- Uji di perangkat: scan QR kamera dan alur organizer live (poster, kuota,
  Peserta, Laporan) dengan data nyata.
- `tool/verify-supabase.ps1` dan `tool/verify-e2e.ps1` belum dijalankan;
  rate limit server di Authentication → Rate Limits belum dikonfirmasi.
- Pastikan plan Supabase (daily backup hanya Pro+; Free perlu dump terjadwal
  `supabase db dump`/`pg_dump`).
- Pembayaran masih mode simulasi — wajib disebut di release notes.
