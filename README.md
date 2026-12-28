# EventKuy

Aplikasi mobile event ticketing — temukan, ikuti, dan hadiri event favoritmu.
Dibangun dengan Flutter + Provider dan backend **Supabase** (Auth, PostgreSQL,
Row Level Security, dan RPC). Pembayaran Midtrans masih disimulasikan di RPC
`checkout`.

## Fitur

- Beranda: sapaan, pencarian, hero carousel, kategori, dan event terdekat per kota.
- Jelajahi: filter kategori, urutan (terpopuler/terdekat), dan pemilih kota.
- Detail event + checkout (voucher, metode pembayaran, modal sukses).
- E-tiket QR dengan unduh PDF, check-in lewat kamera (input kode manual sebagai fallback), favorit, profil, dan dashboard organizer.
- Data event, tiket, transaksi, dan favorit tersimpan di Supabase.

## Setup Supabase

1. Buat project di [supabase.com](https://supabase.com) lalu salin **Project URL**
   dan **anon/publishable key** dari Settings > API.
2. Buka **SQL Editor**. Untuk database baru, jalankan berurutan:
   1. `supabase/schema.sql` — tabel, RLS dasar, trigger profil.
   2. `supabase/p2_event_content.sql` — organizer + rating.
   3. `supabase/p2_notifications.sql` — tabel notifikasi + device token.
   4. `supabase/p2_checkout_buyer.sql` — kolom data pembeli di transaksi.
   5. `supabase/qty_voucher_stock.sql` — beli banyak tiket, stok, voucher.
   6. `supabase/notification_generation.sql` — notifikasi otomatis transaksi & check-in.
   7. `supabase/push_webhook.sql` (opsional, butuh Vault + Edge Function).
   8. `supabase/avatars.sql` — bucket foto profil.
   9. `supabase/realtime_tickets.sql` — Realtime untuk tiket.
   10. `supabase/seed.sql` — 7 event demo + voucher.
   11. `supabase/security_hardening.sql` — versi final RPC, grant kolom, RLS,
       voucher single-use, dan aturan pembayaran.
   12. `supabase/organizer_reporting.sql` — RPC `organizer_transactions()`
       untuk layar Peserta dan Laporan organizer.
   13. `supabase/organizer_single_event.sql` — batas satu event per organizer
       (unique index, trigger, grant hapus event).
   14. `supabase/organizer_password_guard.sql` — **terakhir**; trigger
       `auth.users` yang menolak perubahan password akun organizer/admin.

   File lama `storage.sql`, `account_deletion.sql`, `voucher_single_use.sql`,
   dan `organizer_events.sql` sudah digantikan oleh `security_hardening.sql`.
   Urutan lengkap dan file yang tidak perlu dijalankan ada di
   [`supabase/RUN_ORDER.md`](supabase/RUN_ORDER.md).
3. (Disarankan untuk demo) Nonaktifkan konfirmasi email di
   Authentication > Providers > Email agar akun baru langsung dapat masuk.
4. Salin contoh konfigurasi lokal, lalu isi URL dan anon key:

```bash
cp supabase.local.example.json supabase.local.json
```

`supabase.local.json` sudah masuk `.gitignore` sehingga tidak ikut ter-commit.

5. Verifikasi koneksi, RLS, seed, dan RPC:

```powershell
pwsh -File tool/verify-supabase.ps1
```

6. Jalankan aplikasi:

```bash
flutter pub get
flutter run -d chrome --dart-define-from-file=supabase.local.json
```

Alternatif tanpa file konfigurasi:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...
```

Tanpa kedua define tersebut, aplikasi menampilkan layar panduan setup.

### Akun organizer

Seed event belum memiliki organizer. Setelah mendaftar, jadikan akunmu
organizer lewat SQL Editor (ganti email sesuai akun yang dipakai):

```sql
update public.profiles set role = 'organizer'
where id = (select id from auth.users where email = '<EMAIL_ORGANIZER>');

update public.events
set organizer_id = (select id from auth.users where email = '<EMAIL_ORGANIZER>')
where id = '11111111-1111-4111-8111-000000000001';
```

Verifikasi akun organizer dan kepemilikan event:

```powershell
pwsh -File tool/verify-organizer.ps1
```

Check-in hanya dapat dilakukan organizer pemilik event, dan baru dibuka pada
tanggal event (zona `Asia/Jakarta`). Voucher demo: `EVENTKUY` dan `DISKON10`
(diskon Rp 25.000). Sesuai Syarat & Ketentuan, setiap kode voucher hanya bisa
dipakai **sekali secara global**; kuotanya selalu 1.

### Lupa Password

Reset password hanya untuk akun `pengguna`:

- Dari halaman masuk, pilih **Lupa Password?**, isi email, lalu buka tautan
  reset dari email. Native (Android/iOS) kembali lewat
  `eventkuy://reset-password`; web kembali ke origin + path aplikasi saat ini.
- Isi **Redirect URLs** di Dashboard → Authentication → URL Configuration:
  `eventkuy://reset-password`, URL web produksi
  `https://acumalaka-ngod.github.io/-EventKuy-app/` (harus sudah di-deploy
  lewat workflow GitHub Pages), dan untuk development
  `http://localhost:*/*` / `http://127.0.0.1:*/*`.
- Template email **Reset Password** harus memakai `{{ .ConfirmationURL }}`
  (default Supabase) agar `redirect_to` dari aplikasi diteruskan.
- Custom SMTP (mis. Brevo) diatur di Dashboard → Authentication → SMTP
  Settings agar email reset bisa dikirim ke semua pengguna, bukan hanya
  anggota tim project.

Akun organizer/admin **tidak dapat** mengganti atau mereset password dari
aplikasi: menu **Ganti Password** disembunyikan, tautan reset menampilkan pesan
blokir, dan trigger `organizer_password_guard.sql` menolak perubahan
`auth.users.encrypted_password` untuk role `organizer`/`admin` (termasuk bila
endpoint Auth dipanggil langsung). Untuk provisioning, project admin dapat
mengubah password akun tersebut dari SQL Editor dengan penanda sementara:

```sql
begin;
set local eventkuy.allow_organizer_password_change = 'on';
update auth.users
set encrypted_password = crypt('<PASSWORD_BARU>', gen_salt('bf')),
    updated_at = now()
where email = '<EMAIL_ORGANIZER>';
commit;
```

### Mode pembayaran

`security_hardening.sql` membuat tabel `app_settings` dengan
`payment_mode = 'simulation'` sebagai default:

- **simulation** — tiket langsung `paid` tanpa uang sungguhan. Dialog checkout
  menampilkan label “Mode simulasi: tidak ada dana yang ditarik.”
- **live** — checkout hanya membuat tiket/transaksi `pending`. Tiket menjadi
  `paid` setelah server pembayaran memanggil RPC `confirm_payment` memakai
  service role. Jangan aktifkan mode ini sebelum gateway + webhook signature
  siap:

```sql
update public.app_settings
set value = 'live', updated_at = now()
where key = 'payment_mode';
```

### Kamera & e-tiket PDF

Izin kamera sudah dideklarasikan untuk Android (`CAMERA`), iOS, dan macOS.
Di web, kamera hanya aktif pada `https://` atau `localhost`. Pemindaian kamera
didukung di Android, iOS, macOS, dan web; pada Windows/Linux gunakan tombol
**Masukkan Kode Manual**. Tombol **Unduh PDF** memakai share sheet di
Android/iOS dan mengunduh berkas langsung di browser.

### Gambar event

Taruh foto/poster event di **`assets/images/events/`** (sudah terdaftar di
`pubspec.yaml`). Penamaan: huruf kecil, tanpa spasi, misal
`konser-kampus.jpg`. Ukuran disarankan 1200 x 800 px.

Lalu isi kolom `image_url` di tabel `events` dengan salah satu bentuk:

- `assets/images/events/konser-kampus.jpg` — aset lokal, perlu rebuild
  aplikasi setiap kali gambar diganti.
- `https://<project>.supabase.co/storage/v1/object/public/event-images/...`
  — Supabase Storage, bisa diganti tanpa rebuild.

Untuk opsi kedua, jalankan `supabase/security_hardening.sql` (bagian 14).
File itu membuat bucket publik `event-images` dengan batas 5 MB,
MIME type JPEG/PNG/WebP, dan policy upload yang mewajibkan folder
`<user_id>/`. `supabase/storage.sql` lama sudah deprecated. Detail lengkap ada
di [`assets/images/events/README.md`](assets/images/events/README.md).

## Deploy web (GitHub Pages)

URL web produksi: `https://acumalaka-ngod.github.io/-EventKuy-app/`.

Workflow `.github/workflows/deploy-web.yml` menjalankan `flutter analyze`,
`flutter test`, lalu build web dengan `--base-href "/-EventKuy-app/"` dan
men-deploy ke GitHub Pages setiap push ke `main` (atau manual dari tab
Actions). Halaman `privacy-policy.html` dan `delete-account.html` ikut
disalin dari `docs/` agar URL lama tetap hidup.

Setup sekali di GitHub:

1. **Settings → Secrets and variables → Actions → New repository secret**:
   `SUPABASE_URL`, `SUPABASE_ANON_KEY`; opsional `GOOGLE_WEB_CLIENT_ID` dan
   `FIREBASE_*` (API key, APP ID, messaging sender ID, project ID, storage
   bucket).
2. **Settings → Pages → Build and deployment → Source**: pilih
   **GitHub Actions** (bukan "Deploy from a branch" / folder `docs`).
3. Push ke `main` atau jalankan workflow **Deploy Web to GitHub Pages** dari
   tab Actions.

Sebelumnya GitHub Pages menyajikan folder `docs/` saja, sehingga root URL
menghasilkan 404 karena tidak ada `index.html` di sana.

## Verifikasi

```bash
flutter analyze
flutter test
```

Widget test memakai `MockApiService`, sehingga tidak membutuhkan Supabase.

Smoke test backend membutuhkan `supabase.local.json` dan memeriksa:

- signup/login akun uji `eventkuy.smoke@gmail.com`,
- trigger profil otomatis,
- event dan voucher hasil seed,
- CRUD favorit dengan RLS,
- RPC `check_in_ticket` terpasang,
- user biasa tidak bisa mengubah `role` sendiri,
- organizer demo memiliki event seed,
- checkout dengan voucher, tiket/transaksi tersimpan,
- check-in hanya oleh organizer dan duplikasi ditolak.

```powershell
pwsh -File tool/verify-supabase.ps1
pwsh -File tool/verify-organizer.ps1
pwsh -File tool/verify-e2e.ps1
```

`verify-e2e.ps1` membuat satu tiket uji baru setiap kali dijalankan.

### Checklist rilis

Lihat [`LAUNCH_CHECKLIST.md`](LAUNCH_CHECKLIST.md) untuk status kesiapan rilis
dan [`supabase/RUN_ORDER.md`](supabase/RUN_ORDER.md) untuk urutan migrasi SQL.

## Struktur

- `supabase/` - `schema.sql` (fondasi tabel/RLS/trigger), `seed.sql` (event + voucher), `security_hardening.sql` (migrasi final: RPC, grant kolom, RLS, storage, aturan bisnis), `organizer_reporting.sql` (RPC laporan organizer), `organizer_single_event.sql` (batas satu event per organizer), dan `organizer_password_guard.sql` (proteksi password organizer/admin). Urutan migrasi ada di `supabase/RUN_ORDER.md`.
- `assets/images/events/` — tempat menaruh foto/poster event milikmu.
- `lib/core/` — tema (`theme.dart`), breakpoint (`responsive.dart`), konfigurasi (`config.dart`), error (`errors.dart`).
- `lib/services/` — kontrak `EventKuyApi`, implementasi `SupabaseApi`, `TicketPdfService`, dan `MockApiService` untuk test.
- `lib/models/` — `Event`, `Ticket`, `CheckInResult`, `AppUser`, `Voucher`.
- `lib/providers/` — state management dengan Provider.
- `lib/screens/` — layar per fitur (auth, home, explore, event, checkout, ticket, favorite, profile, scan, organizer, setup).
- `DESIGN_SPEC.md` — acuan desain & kebutuhan teknis.
