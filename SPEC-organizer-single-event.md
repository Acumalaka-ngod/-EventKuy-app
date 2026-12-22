# Spec: Batas Satu Event per Organizer

Status: **Disetujui, diimplementasikan & diterapkan** (17 Desember 2026) — kode + test
lulus; migrasi `supabase/organizer_single_event.sql` sudah diterapkan di project
live (status per 22 Desember 2026).

Keputusan yang disetujui user (rekomendasi spec):

1. Event yang sudah memiliki tiket **tetap tidak dapat dihapus** (trigger
   `prevent_event_delete_with_tickets` dipertahankan).
2. "Satu event" = total baris event yang masih ada milik organizer; event
   selesai tetap dihitung sampai dihapus.
3. Tombol hapus ada di **AppBar editor event** (ikon + dialog konfirmasi).

## Objective

Organizer hanya boleh memiliki **satu event**. Setelah organizer punya satu
event, pembuatan event baru ditolak; event yang sudah ada tetap bisa dibaca,
diubah, dan dihapus. Setelah event dihapus, organizer boleh membuat event lagi.

Masalah yang diselesaikan: saat ini organizer dapat membuat event tanpa batas,
sehingga aturan produk "1 organizer = 1 event" belum ditegakkan di aplikasi
maupun database.

Hasil yang diharapkan:

- Tombol "Buat Event Baru" tidak muncul di dashboard bila organizer sudah
  memiliki event; muncul keterangan "Maksimal 1 event".
- Editor menolak penyimpanan event baru bila organizer sudah punya event.
- Server menolak `INSERT` kedua lewat trigger dengan pesan bisnis, dan index
  unik mencegah balapan (`race`) dua insert bersamaan.
- Fitur hapus event tersedia di aplikasi untuk event milik organizer yang
  belum memiliki tiket.
- Baca dan ubah event tidak berubah.

## Asumsi yang dipakai

1. Batas berlaku untuk akun organizer (non-admin). Baris event dengan
   `organizer_id = NULL` (event demo/seed) tidak dibatasi.
2. Event lama yang sudah dimiliki organizer tetap dipertahankan. Jika ada
   organizer dengan lebih dari satu event (data legacy), semuanya tetap bisa
   dibaca/diubah/dihapus, tetapi tidak bisa menambah sampai jumlahnya di bawah
   batas.
3. "Satu event" berarti total baris event yang masih ada milik organizer.
   Event yang sudah selesai tetap dihitung selama belum dihapus.
4. Aplikasi saat ini **belum punya** fitur hapus event (hanya hapus poster) dan
   database mencabut hak `DELETE` untuk `authenticated`. Spec ini menambahkan
   hak `DELETE` + tombol hapus di editor karena tanpa hapus organizer tidak
   bisa pernah mengganti event-nya.
5. Menghapus event yang sudah memiliki tiket **tetap diblokir** oleh trigger
   `prevent_event_delete_with_tickets` agar tiket/transaksi pembeli tidak ikut
   terhapus. Hanya event tanpa tiket yang dapat dihapus.
6. Data live per 17 Desember 2026: organizer `a14d6633-…` memiliki 1 event
   (`Sound of Tomorrow`) dengan 3 tiket; 6 event demo memiliki
   `organizer_id = NULL`. Index unik aman dibuat.
7. Data mock `MockApiService` memiliki beberapa event per organizer sebagai
   data legacy; batas hanya ditegakkan saat membuat event baru.
8. Pesan batas yang dipakai konsisten di UI, mock, dan database:
   `"Setiap organizer hanya dapat memiliki satu event. Ubah atau hapus event yang sudah ada."`

## Tech Stack

- Flutter 3.47.9 / Dart 3.13.7, state management `provider` + `ChangeNotifier`
  (Layered Architecture, MVVM-style).
- Supabase Postgres: RLS, trigger `guard_event_write`, index unik parsial,
  PostgREST API.
- Test: `flutter_test`, `MockApiService`.

## Commands

```powershell
# Analyze
flutter analyze

# Test fitur (dan seluruh suite)
flutter test test/organizer_single_event_test.dart
flutter test

# Build release setelah perubahan kode (untuk uji perangkat)
flutter build appbundle --release --dart-define-from-file=supabase.release.json
```

Migrasi database dijalankan manual oleh user di Supabase Dashboard → SQL Editor
(tidak ada service role key di repo):

```text
supabase/organizer_single_event.sql
```

## Project Structure

| File | Perubahan |
|---|---|
| `lib/core/organizer_rules.dart` | Baru: konstanta batas + pesan error bersama |
| `lib/core/errors.dart` | Petakan unique violation `events_one_per_organizer_idx` ke pesan batas |
| `lib/services/api_service.dart` | Tambah `Future<void> deleteEvent(String eventId)` |
| `lib/services/supabase_api.dart` | Implementasi `deleteEvent` (delete + select untuk mendeteksi 0 baris) |
| `lib/services/mock_api_service.dart` | Tolak `createEvent` kedua; implementasi `deleteEvent` (tolak bila ada tiket) |
| `lib/providers/event_provider.dart` | Tambah `deleteEvent`, `canCreateEvent(userId)` / `ownedEventCount(userId)` |
| `lib/screens/organizer/organizer_dashboard_screen.dart` | Sembunyikan tombol buat saat batas tercapai; guard `_openEditor`; tangani hasil hapus |
| `lib/screens/organizer/organizer_event_editor_screen.dart` | Guard simpan event baru; aksi hapus + dialog konfirmasi di mode edit |
| `supabase/organizer_single_event.sql` | Baru: index unik parsial, grant delete, update `guard_event_write` |
| `supabase/RUN_ORDER.md`, `README.md`, `LAUNCH_CHECKLIST.md`, `tasks/todo.md` | Urutan migrasi #13, status live, catatan fitur |
| `test/organizer_single_event_test.dart` | Baru: test mock, provider, widget dashboard/editor |
| `test/event_crud_test.dart` | Sesuaikan bila perlu |

## Code Style

Ikuti pola yang sudah ada: `EventKuyApi` sebagai kontrak, implementasi di
`SupabaseApi`/`MockApiService`, state di `EventProvider`, pesan error bisnis
lewat `friendlyError`.

```dart
// lib/core/organizer_rules.dart
const int maxEventsPerOrganizer = 1;
const String organizerEventLimitMessage =
    'Setiap organizer hanya dapat memiliki satu event. '
    'Ubah atau hapus event yang sudah ada.';

// EventProvider
bool canCreateEvent(String? userId) =>
    ownedEventCount(userId) < maxEventsPerOrganizer;

// MockApiService.createEvent
if (organizerId != null && _events.any((e) => e.organizerId == organizerId)) {
  throw StateError(organizerEventLimitMessage);
}
```

Rencana SQL (`supabase/organizer_single_event.sql`, idempotent):

```sql
create unique index if not exists events_one_per_organizer_idx
  on public.events (organizer_id)
  where organizer_id is not null;

grant delete on table public.events to authenticated;

-- guard_event_write: sebelum INSERT, tolak bila sudah ada baris
-- events dengan organizer_id = new.organizer_id (kecuali system write).
-- RLS events_delete_organizer + trigger prevent_event_delete_with_tickets
-- tetap dipakai untuk DELETE.
```

## Testing Strategy

- **Mock/unit** (`test/organizer_single_event_test.dart`):
  - `createEvent` pertama untuk satu organizer berhasil; `createEvent` kedua
    melempar `StateError` dengan pesan batas dan tidak menambah daftar.
  - `updateEvent` tetap berhasil setelah batas tercapai.
  - `deleteEvent` event tanpa tiket berhasil dan membebaskan slot sehingga
    `createEvent` berikutnya berhasil.
  - `deleteEvent` event yang punya tiket ditolak dengan pesan trigger.
  - `EventProvider.canCreateEvent` / `ownedEventCount` benar untuk user dengan
    0, 1, dan 2 event legacy.
  - `friendlyError` memetakan `23505` dengan nama constraint ke pesan batas.
- **Widget**:
  - Dashboard organizer yang sudah punya event: kartu event tampil, tombol
    "Buat Event Baru" tidak ada, keterangan "Maksimal 1 event" tampil.
  - Dashboard organizer tanpa event: "Buat Event Baru" tampil dan bisa membuka
    editor.
  - Editor mode buat dengan organizer yang sudah punya event: simpan ditolak
    dengan pesan batas dan tidak memanggil upload/API.
  - Editor mode edit: tombol hapus muncul, konfirmasi menghapus event, dan
    organizer kembali ke dashboard; event bertiket menampilkan pesan gagal.
  - Test edit yang sudah ada tetap lulus.
- **Database (manual)**: user menjalankan `organizer_single_event.sql`, lalu
  verifikasi read-only: probe `DELETE` id yang tidak ada mengembalikan 204
  (bukan 403) dan index `events_one_per_organizer_idx` ada. Uji insert kedua
  dilakukan lewat aplikasi/observer, bukan di data produksi.
- **Definition of Done**: `flutter analyze` bersih, `flutter test` lulus
  (jumlah test bertambah), tidak ada file sensitif ikut berubah.

## Boundaries

- **Always**: tegakkan aturan di database (bukan hanya UI); jalankan test
  sebelum menyatakan selesai; pertahankan aturan perlindungan tiket pembeli;
  migrasi SQL idempotent; ikuti pola layered + Provider yang ada.
- **Ask first**: mengizinkan hapus event yang sudah bertiket; mengubah skema
  selain menambah index/trigger/grant di migrasi baru; menambah dependency.
- **Never**: menghapus/mengubah data event lama milik organizer; cascade hapus
  tiket atau transaksi; commit `supabase.local.json`, `supabase.release.json`,
  atau kredensial; mengubah fitur baca/ubah event di luar guard yang diminta.

## Success Criteria

1. Organizer dengan minimal 1 event tidak bisa membuat event baru dari UI,
   provider/editor, maupun REST/Supabase (trigger + index unik).
2. Organizer tanpa event, atau yang baru menghapus event-nya, bisa membuat
   satu event baru.
3. Event yang sudah ada tetap bisa dibaca dan diubah tanpa perubahan perilaku.
4. Organizer bisa menghapus event miliknya yang belum memiliki tiket; event
   yang sudah memiliki tiket tetap tidak bisa dihapus dan menampilkan pesan
   yang jelas.
5. RLS + grant memastikan hanya pemilik yang bisa menghapus event miliknya.
6. Data legacy dengan lebih dari satu event per organizer tidak hilang dan
   tetap bisa dibaca/diubah/dihapus.
7. `flutter analyze` bersih dan seluruh `flutter test` lulus.

## Open Questions

Tidak ada — seluruh pertanyaan sudah diputuskan (lihat bagian Status di atas):

1. **Hapus event bertiket**: tetap diblokir (melindungi tiket/transaksi pembeli).
2. **Cakupan "1 event"**: total event yang masih ada.
3. **Lokasi tombol hapus**: ikon hapus di AppBar editor event + dialog konfirmasi.
