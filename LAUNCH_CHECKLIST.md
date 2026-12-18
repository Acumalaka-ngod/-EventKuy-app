# EventKuy — Launch Checklist

Status per 17 Desember 2026. Centang item setelah benar-benar dijalankan.

## 1. Ikon & aset visual

- [x] Legacy icon `mipmap-mdpi` … `mipmap-xxxhdpi` (48/72/96/144/192 px)
- [x] Adaptive icon foreground 108/162/216/324/432 px (mark saja)
- [x] `mipmap-anydpi-v26/ic_launcher.xml`
- [x] `values/colors.xml` → `ic_launcher_background` = `#F4F1E8`
- [x] Ikon Play Store 512×512 → `store/icon-512.png`
- [x] Feature graphic 1024×500 → `store/feature-graphic-1024x500.png`
- [x] Screenshot aplikasi — 7 file di `store/` lolos `store/check-screenshots.ps1`
      (rasio 2,12–2,13, di luar 9:16/16:9; tidak dapat promo large-format)
- [x] Privacy policy & delete account di-host publik (GitHub Pages, diverifikasi
      17 Des 2026): https://acumalaka-ngod.github.io/-EventKuy-app/privacy-policy.html
      dan https://acumalaka-ngod.github.io/-EventKuy-app/delete-account.html
      (isi sama dengan `docs/privacy-policy.html` dan `docs/delete-account.html`).
- [ ] Privacy policy URL + account deletion URL dimasukkan ke Play Console.

## 2. Supabase

Status project live per 17 Desember 2026: migrasi yang dibutuhkan aplikasi
sebelumnya sudah diterapkan; `organizer_reporting.sql` aktif dan RPC
`organizer_transactions()` mengembalikan HTTP 200. `organizer_single_event.sql`
**belum diterapkan** — jalankan manual di SQL Editor lalu verifikasi read-only
(probe `DELETE` id yang tidak ada = 204, index `events_one_per_organizer_idx`
ada). Checklist di bawah adalah urutan untuk database baru; detail ada di
`supabase/RUN_ORDER.md`.

- [ ] `schema.sql`
- [ ] `p2_event_content.sql`
- [ ] `p2_notifications.sql`
- [ ] `p2_checkout_buyer.sql`
- [ ] `qty_voucher_stock.sql`
- [ ] `notification_generation.sql`
- [ ] `push_webhook.sql` (opsional, hanya kalau Edge Function `send-push` sudah deploy)
- [ ] `avatars.sql`
- [ ] `realtime_tickets.sql`
- [ ] `seed.sql` (voucher `EVENTKUY`, `DISKON10`, 7 event demo)
- [ ] `security_hardening.sql` — versi final RPC/RLS/pembayaran
- [ ] `organizer_reporting.sql` — RPC `organizer_transactions()` untuk layar
      Peserta dan Laporan organizer
- [ ] `organizer_single_event.sql` — **terakhir**; batas satu event per
      organizer (unique index + trigger + grant hapus event tanpa tiket)
- [ ] Reload schema cache (Project Settings → API → Reload)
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
      dari build release/internal testing (perlu perangkat)

## 5. Build

- [x] `flutter analyze` — bersih (17 Des 2026)
- [x] `flutter test` — 338/338 lulus
- [x] `flutter build appbundle --release --dart-define-from-file=supabase.release.json`
      (tanpa `--obfuscate`; opsional)
- [x] AAB ada di `release/EventKuy-1.0.1-build4-release.aab` dan
      `build/app/outputs/bundle/release/app-release.aab` (75,8 MB)
- [x] AAB ditandatangani keystore release (`CN=EventKuy`, SHA-256
      `F8:7A:…:D0:96`, sama dengan build3; `jarsigner -verify` = `jar verified`)
- [x] `versionName` = `1.0.1`, `versionCode` = `4`, `minSdk` = 24,
      `targetSdkVersion` = 36
- [x] `supabase.release.json` hanya berisi `SUPABASE_URL`, `SUPABASE_ANON_KEY`,
      `GOOGLE_WEB_CLIENT_ID` (gitignored)
- [x] 16 KB page size — Flutter 3.47.9 mendukung
- [ ] Cek `versionCode` 4 belum dipakai di Play Console; kalau sudah, rebuild `1.0.1+5`
- [ ] Daftarkan SHA-1 upload
      `7F:96:A7:9E:B1:71:E3:5D:F6:5C:11:38:40:6B:0B:73:EB:AC:D7:16` di
      Firebase/Google Cloud agar Google Sign-In build release lokal tidak gagal
      (`ApiException: 10`). `android/app/google-services.json` saat ini hanya memuat
      SHA-1 debug `76:D6:…` dan hash `47:F9:…` — pastikan `47:F9:…` adalah
      Play App Signing.
- [ ] Opsional: build ulang dengan `--obfuscate --split-debug-info=build/symbols`
      lalu simpan `build/symbols` untuk membaca stack trace ter-obfuscate

## 6. Play Console

- [ ] Upload AAB `1.0.1+4` → Internal testing
- [ ] Aktifkan Play App Signing; catat SHA-1 sertifikat App Signing
- [ ] Uji di perangkat: login Google, daftar, cari event, checkout, e-tiket,
      scan QR kamera, buat event + upload poster, atur kuota, Peserta, Laporan
- [ ] Isi App access — akun demo reviewer (email/password) karena aplikasi butuh login
- [ ] Isi store listing: judul, deskripsi pendek/panjang, ikon 512, feature graphic,
      screenshot (aset di `store/`)
- [ ] Isi Data safety form (termasuk Crash logs + Diagnostics karena
      Crashlytics; data dikirim otomatis, tidak dibagikan untuk iklan)
- [ ] Isi Content rating questionnaire
- [ ] Tambahkan privacy policy URL + account deletion URL
- [ ] Pastikan syarat closed testing terpenuhi (jumlah tester dan durasi di akun Anda)
- [ ] Release notes: sebutkan **pembayaran masih mode simulasi**
- [ ] Review release → Start rollout

## 7. Catatan pembayaran

- [x] Mode default `simulation` (`app_settings.payment_mode`)
- [x] Notifikasi "Mode simulasi: tidak ada dana yang ditarik." tampil setelah checkout
- [x] Penjelasan ada di Help Center
- [ ] Sebutkan juga di release notes Play Store
- [ ] Saat beralih ke Midtrans: set `payment_mode = 'live'`, deploy webhook,
      verifikasi signature, lalu uji `confirm_payment` / `fail_payment`

## 8. Catatan audit 17 Desember 2026

- Blocker: `versionCode` 4 belum dicek; syarat closed testing belum diverifikasi;
  App access reviewer belum diisi.
- Risiko tinggi: SHA-1 upload release belum terdaftar di `google-services.json`
  (Google Sign-In build lokal gagal; build dari Play bergantung pada SHA-1
  Play App Signing).
- Belum diuji di perangkat: alur live organizer (poster, kuota, Peserta, Laporan)
  dan scan QR kamera.
- Crash monitoring Firebase Crashlytics sudah ditambahkan di kode; laporan
  crash belum diverifikasi muncul di console karena belum diuji di perangkat.
- Kebijakan privasi (web + ringkasan in-app) sudah diperbarui menyebut
  Crashlytics; versi web perlu di-push ke GitHub agar URL publik ikut berubah.
