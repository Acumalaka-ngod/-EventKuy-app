# Urutan menjalankan migrasi Supabase

Semua file di folder ini **idempotent** (aman dijalankan berulang), kecuali
yang ditandai DEPRECATED. Jalankan lewat **Supabase Dashboard → SQL Editor**
(satu file per Run), bukan lewat aplikasi.

## Urutan yang benar

| # | File | Wajib? | Isi singkat |
|---|------|--------|-------------|
| 1 | `schema.sql` | ya | Fondasi: tabel, trigger profil, RLS awal, RPC dasar |
| 2 | `p2_event_content.sql` | ya | Tabel `organizers`, rating event, kolom konten |
| 3 | `p2_notifications.sql` | ya | Tabel `notifications` + `device_tokens` |
| 4 | `p2_checkout_buyer.sql` | ya | Kolom data pembeli di `transactions` |
| 5 | `qty_voucher_stock.sql` | ya | Beli banyak tiket, stok, `voucher_redemptions` |
| 6 | `notification_generation.sql` | ya | Notifikasi otomatis dari transaksi & check-in |
| 7 | `push_webhook.sql` | opsional | Trigger webhook ke Edge Function `send-push` (butuh function sudah di-deploy) |
| 8 | `avatars.sql` | ya | Bucket `avatars` untuk foto profil |
| 9 | `realtime_tickets.sql` | ya | Aktifkan Realtime untuk tabel `tickets` |
| 10 | `seed.sql` | ya (demo) | Voucher `EVENTKUY`/`DISKON10` + 7 event demo |
| 11 | `security_hardening.sql` | **ya** | Mode pembayaran, RLS ketat, voucher single-use global, `delete_account`, `confirm_payment`, `fail_payment`, `claim_device_token`, storage policy |
| 12 | `organizer_reporting.sql` | **ya** | RPC `organizer_transactions()` + index `event_id` untuk layar Peserta dan Laporan organizer |
| 13 | `organizer_single_event.sql` | **ya** | Batas satu event per organizer: unique index `events_one_per_organizer_idx`, trigger `guard_event_write`, grant `DELETE` untuk `authenticated` (hapus event tanpa tiket) |
| 14 | `organizer_password_guard.sql` | **ya** | Trigger `auth.users` yang menolak perubahan password untuk role `organizer`/`admin` |
| 15 | `profile_phone.sql` | **ya, terakhir** | Kolom `phone` pada `profiles` + izin update nomor HP untuk pemilik |

`organizer_reporting.sql` wajib dijalankan setelah `security_hardening.sql`.
`organizer_single_event.sql` wajib dijalankan setelah
`organizer_reporting.sql`; tanpa file ini organizer masih bisa membuat lebih
dari satu event lewat REST dan tombol hapus event belum berizin.
`organizer_password_guard.sql` dijalankan setelah semua migrasi sebelumnya.
`profile_phone.sql` dijalankan terakhir setelah
`organizer_password_guard.sql`.

Status project live per 22 Desember 2026: seluruh migrasi wajib saat itu sudah
diterapkan — `security_hardening.sql`, `organizer_reporting.sql` (RPC
`organizer_transactions()` mengembalikan HTTP 200), dan
`organizer_single_event.sql` (batas satu event per organizer aktif: index
`events_one_per_organizer_idx`, trigger `guard_event_write`, grant `DELETE`
untuk `authenticated`). Migrasi baru `organizer_password_guard.sql`
(28 Desember 2026) dan `profile_phone.sql` (28 Desember 2026) **wajib
dijalankan manual** di project live sebelum rilis berikutnya. `push_webhook.sql`
tetap opsional dan hanya perlu dijalankan bila webhook push otomatis dipakai.

## Jangan dijalankan (sudah digantikan `security_hardening.sql`)

- `storage.sql` — sengaja kosong; policy final ada di bagian 14 hardening.
- `account_deletion.sql` — sengaja kosong; versi final ada di bagian 13.
- `voucher_single_use.sql` — sengaja kosong; versi final ada di bagian 8.
- `organizer_events.sql` — grant-nya diulang di `security_hardening.sql`.
  Boleh dijalankan, tapi tidak perlu.

## Setelah semua dijalankan

Jalankan dari root project (butuh PowerShell 7 / `pwsh`):

```powershell
pwsh -File tool/verify-supabase.ps1
pwsh -File tool/verify-organizer.ps1
pwsh -File tool/verify-e2e.ps1
```

Cek cepat di SQL Editor:

```sql
-- Harus ada dan bernilai 'simulation' (atau 'live' kalau sudah integrasi).
select key, value from public.app_settings;

-- Harus mengembalikan fungsi-fungsi ini.
select proname
from pg_proc
join pg_namespace n on n.oid = pg_proc.pronamespace
where n.nspname = 'public'
  and proname in ('is_admin', 'claim_device_token', 'confirm_payment',
                  'fail_payment', 'delete_account', 'checkout',
                  'organizer_transactions',
                  'guard_organizer_password_change')
order by proname;

-- Index pendukung laporan organizer harus ada.
select indexname
from pg_indexes
where schemaname = 'public'
  and indexname in ('transactions_event_id_idx',
                    'events_one_per_organizer_idx');

-- authenticated harus punya hak DELETE pada events (dibatasi RLS pemilik).
select has_table_privilege('authenticated', 'public.events', 'DELETE');

-- Voucher demo harus ada, kuota 1 (single-use global).
select code, discount, quota, active_from, active_to from public.vouchers;

-- Trigger proteksi password organizer/admin harus terpasang di auth.users.
select tgname
from pg_trigger
where tgrelid = 'auth.users'::regclass
  and tgname = 'guard_organizer_password_change';
```

## Rate limit

Rate limit login/register/reset password **wajib** diatur di
**Dashboard → Authentication → Rate Limits** (server-side). Aplikasi juga
punya pembatas lokal (`lib/core/attempt_limiter.dart`) untuk mencegah
tombol ditekan berulang, tetapi itu bukan pengganti rate limit server.

Saran nilai awal:

| Pengaturan | Nilai |
|---|---|
| Sign in / sign up | 30 per jam per IP |
| Token refresh | 150 per jam per IP |
| Email (reset password / verifikasi) | 30 per jam |

## Redirect URL reset password

Di **Dashboard → Authentication → URL Configuration → Redirect URLs**, tambahkan:

- `eventkuy://reset-password` untuk aplikasi Android/iOS.
- URL web produksi: `https://acumalaka-ngod.github.io/-EventKuy-app/` (harus
  sama dengan origin + path aplikasi saat dibuka; deploy web lewat workflow
  `.github/workflows/deploy-web.yml`).
- Untuk development web: `http://localhost:*/*` dan `http://127.0.0.1:*/*`.

Pastikan template email **Reset Password** memakai `{{ .ConfirmationURL }}`
(default Supabase) agar parameter `redirect_to` dari aplikasi diteruskan.
Aplikasi mengirim `redirect_to` saat memanggil `resetPasswordForEmail`.
