# Implementation Plan: Profil EventKuy

## Overview

Melengkapi tab Profil: edit nama + avatar (Supabase Storage), ganti password,
riwayat transaksi, statistik/badge nyata, halaman Pengaturan, dan Pusat Bantuan
& FAQ. Semua fitur memakai tema, pola provider, dan layer API yang sudah ada.

## Architecture Decisions

- **Avatar disimpan di Storage, bukan base64 di database.** Bucket `avatars`
  publik untuk baca, policy insert/update/delete dibatasi folder `auth.uid()`.
  `profiles.avatar_url` menyimpan public URL.
- **Update profil lewat `AuthProvider`.** `profiles.name`/`avatar_url` di-update
  langsung, lalu metadata auth disinkronkan lewat `auth.updateUser`.
- **Riwayat transaksi lewat `EventKuyApi`.** SupabaseApi memakai join
  `tickets(code)` dan `events(title)`; MockApiService meniru RPC checkout
  (satu transaksi per tiket, diskon hanya di tiket pertama).
- **Tidak ada dependency baru.** `image_picker`, `intl`, dan `url_launcher`
  sudah tersedia.
- **Layar baca-saja memakai API injection.** `TransactionHistoryScreen` menerima
  `EventKuyApi?` agar bisa diuji dengan `MockApiService`.
- **Menu yang tidak dipilih dihapus dari UI.** "Metode Pembayaran" dan
  "Hubungi CS" dihapus supaya tidak ada menu mati.

## Task List

### Phase 1: Foundation & Data

- [x] Task 1: Model `TransactionRecord` + `fetchTransactions` di kontrak,
      SupabaseApi, dan MockApiService (termasuk transaksi saat checkout).
- [x] Task 2: `AppUser.avatarUrl`, `AuthProvider.updateProfile`,
      `AuthProvider.changePassword`, `AvatarService`, migrasi `avatars.sql`.

### Checkpoint: Foundation
- [x] `flutter analyze` bersih
- [x] Test mock transaksi lulus

### Phase 2: Identity

- [x] Task 3: `EditProfileScreen` (nama, avatar, validasi, upload) + test.
- [x] Task 4: `ProfileScreen` (avatar, statistik Check-in, badge role, menu
      aktif) + `SettingsScreen` + test.

### Checkpoint: Identity
- [ ] Edit profil tersimpan dan kartu profil berubah (uji manual)
- [x] Gear membuka Pengaturan

### Phase 3: Security

- [x] Task 5: `ChangePasswordScreen` + test validasi.

### Phase 4: History

- [x] Task 6: `TransactionHistoryScreen` + test daftar/empty state.

### Phase 5: Help

- [x] Task 7: `HelpCenterScreen` (FAQ + pencarian) + test.

### Checkpoint: Complete
- [x] `flutter analyze` tanpa issue
- [x] `flutter test` semua lulus (90 test)
- [x] `flutter build web --release` sukses
- [ ] Verifikasi manual dengan Supabase setelah `avatars.sql` dijalankan

## Risks and Mitigations

| Risk | Impact | Mitigation |
| --- | --- | --- |
| Bucket `avatars` belum dibuat | Tinggi | Pesan ramah + dokumentasi `avatars.sql` |
| Policy Storage salah | Tinggi | Path selalu `<user_id>/...`; uji upload manual |
| `image_picker` gagal di web | Sedang | Galeri sebagai jalur utama; tangkap error |
| Data transaksi kosong | Sedang | Empty state; checkout harus berhasil dulu |
| `context` dipakai setelah async | Sedang | Cek `mounted`/`context.mounted` sebelum navigasi |

## Open Questions

Tidak ada — tiga pertanyaan spec sudah disetujui dengan default.

---

# Implementation Plan: P1 UI/UX Remediation (Audit 6.1/10)

## Overview

Menutup seluruh temuan P1 audit UI/UX: kontrol kustom yang ramah keyboard dan
pembaca layar, target sentuh minimum 48 px, checkout yang bisa dipakai di HP
dan tablet 768, validasi/autofill form, state error/empty yang jujur,
sinkronisasi pencarian, perilaku favorit, label rail tablet, notifikasi, dan
self check-in attendee. Tidak ada dependency baru.

## Architecture Decisions

- **Satu widget tombol ikon.** `AppIconButton` membungkus `IconButton`/`InkWell`
  dengan `tooltip`, `Semantics`, dan target minimum 48 px. Semua tombol ikon
  kustom memakai widget ini agar perilaku keyboard dan pembaca layar konsisten.
- **Satu CTA checkout.** Di bawah 1024 px, tombol bayar menjadi sticky bottom
  bar; di atas 1024 px, CTA tetap di kartu ringkasan. Layout 768 memakai satu
  kolom agar tidak terpotong.
- **Data pemesan tidak dipalsukan.** Nama/email hanya di-prefill dari akun.
  Form memakai `Form`, validator inline, `AutofillGroup`, dan fokus ke field
  pertama yang invalid. RPC `checkout` belum menyimpan data pemesan; persistensi
  backend dicatat sebagai follow-up, bukan bagian P1.
- **Pencarian punya satu sumber kebenaran.** `EventProvider.query` menjadi
  sumber kebenaran; controller di Beranda dan Jelajahi disinkronkan lewat
  listener provider.
- **Favorit langsung hilang saat dilepas.** Shelf tertunda dihapus karena
  membingungkan. "Hapus Semua" memakai dialog konfirmasi dan aksi "Urungkan".
- **Self check-in attendee dihapus dari UI.** RPC `check_in_ticket` hanya
  mengizinkan organizer pemilik event; attendee cukup menunjukkan QR.
- **Notifikasi jujur.** Tombol notifikasi membuka bottom sheet empty state;
  badge palsu dihapus sampai ada sistem notifikasi nyata.

## Task List

### Phase 1: Interaction & Accessibility

- [x] **Task 1: Widget `AppIconButton` + tombol navigasi/filter**
  - Description: Buat widget tombol ikon aksesibel dan terapkan pada tombol
    kembali, bagikan, favorit detail, filter pencarian, serta tombol clear.
  - Acceptance:
    - [x] Semua tombol ikon punya label semantics dan tooltip.
    - [x] Target sentuh minimal 48x48 px.
    - [x] Bisa difokuskan dan diaktifkan lewat keyboard.
  - Verification: `flutter test test/accessibility_controls_test.dart`,
    `flutter test test/ui_smoke_test.dart`, `flutter analyze`.
  - Dependencies: None.
  - Files: `lib/widgets/app_icon_button.dart`,
    `lib/screens/checkout/checkout_screen.dart`,
    `lib/screens/event/event_detail_screen.dart`,
    `lib/screens/ticket/my_tickets_screen.dart`,
    `lib/screens/favorite/favorite_screen.dart`,
    `lib/screens/explore/explore_screen.dart`,
    `lib/widgets/app_search_bar.dart`,
    `test/accessibility_controls_test.dart`.
  - Estimated scope: Medium (7 files + test).

- [x] **Task 2A: Hati favorit, opsi pembayaran, qty, dan Lihat Semua**
  - Description: Ganti `GestureDetector` pada kontrol pilihan dengan kontrol
    yang punya semantics, state selected/disabled, dan target 48.
  - Acceptance:
    - [x] Hati favorit mengumumkan "Simpan ke favorit"/"Hapus dari favorit"
      dan status `toggled`; target 48 dengan visual tetap 36.
    - [x] Opsi pembayaran mengumumkan status selected dan bisa diaktifkan
      lewat keyboard.
    - [x] Tombol +/- qty mengumumkan aksi dan status disabled.
    - [x] Tombol "Lihat Semua" punya target minimal 48.
  - Verification: `flutter test test/selection_controls_test.dart`,
    `flutter test test/favorite_hold_test.dart`,
    `flutter test test/ui_smoke_test.dart`, `flutter analyze`.
  - Dependencies: Task 1 (pola widget/semantics).
  - Files: `lib/widgets/event_card.dart`, `lib/widgets/payment_option.dart`,
    `lib/screens/checkout/checkout_screen.dart`, `lib/widgets/section_header.dart`,
    `test/selection_controls_test.dart`.
  - Estimated scope: Medium (4 file + test).

- [x] **Task 2B: Chip kategori dan quick filter**
  - Description: Jadikan chip kategori Beranda/Jelajahi dan quick filter
    sebagai kontrol aksesibel dengan status selected dan target 48.
  - Acceptance:
    - [x] `CategoryChip` mengumumkan label + selected dan target 48.
    - [x] `CategoryIconItem` mengumumkan label + selected dan target 48;
      baris kategori Beranda tidak overflow.
    - [x] Quick filter Jelajahi mengumumkan label + selected dan target 48.
  - Verification: `flutter test test/selection_controls_test.dart`,
    `flutter test test/ui_smoke_test.dart`, `flutter analyze`.
  - Dependencies: Task 2A.
  - Files: `lib/widgets/category_chip.dart`, `lib/screens/home/home_screen.dart`,
    `lib/screens/explore/explore_screen.dart`, `test/selection_controls_test.dart`.
  - Estimated scope: Small/Medium (3 file + test).

- [x] **Task 2C: Tab tiket, hero, dan aksi tiket**
  - Description: Tab tiket, hero banner, judul tiket, dan Unduh PDF memakai
    semantics serta target sentuh yang benar.
  - Acceptance:
    - [x] Tab tiket mengumumkan label + jumlah + selected dan target 48.
    - [x] Hero banner mengumumkan "Lihat detail <judul>" dan bisa diaktifkan
      lewat keyboard.
    - [x] Judul tiket bisa diaktifkan lewat keyboard.
    - [x] Tombol Unduh PDF punya target minimal 48.
  - Verification: `flutter test test/selection_controls_test.dart`,
    `flutter test test/ui_smoke_test.dart`, `flutter analyze`.
  - Dependencies: Task 2A.
  - Files: `lib/screens/ticket/my_tickets_screen.dart`,
    `lib/widgets/hero_banner.dart`, `lib/widgets/ticket_item.dart`,
    `test/selection_controls_test.dart`.
  - Estimated scope: Small/Medium (3 file + test).

### Checkpoint: Interaction & Accessibility
- [x] `flutter analyze` bersih.
- [x] Test aksesibilitas + smoke test lulus.
- [x] Review manual: Tab/Enter pada tombol ikon di 390 dan 768 (test otomatis).

### Phase 2: Checkout & Search

- [x] **Task 3: Checkout sticky, layout 768, dan validasi pemesan**
  - Description: Perbaiki layout checkout agar CTA selalu terjangkau, hapus
    data pemesan palsu, dan validasi form dengan autofill.
  - Acceptance:
    - [x] Di 390x844 dan 768x1024, CTA terlihat tanpa menggulir dan tidak
      overflow.
    - [x] Di 1400x900, layout tetap dua kolom.
    - [x] Nama kosong, email kosong/invalid, dan HP invalid menampilkan error
      inline serta fokus ke field pertama yang salah.
    - [x] Tidak ada lagi default "Andi Pratama", "andi@eventkuy.id", atau
      "0812 3456 7890".
    - [x] Field punya autofill hint yang sesuai.
    - [x] Error API tampil inline, bukan hanya SnackBar.
  - Verification: `flutter test test/checkout_form_test.dart`,
    `flutter test test/stock_soldout_test.dart`,
    `flutter test test/ui_smoke_test.dart`, `flutter analyze`.
  - Dependencies: Task 1 (tombol ikon header).
  - Files: `lib/screens/checkout/checkout_screen.dart`,
    `test/checkout_form_test.dart`, `test/stock_soldout_test.dart`,
    `test/ui_smoke_test.dart`.
  - Estimated scope: Medium (1 layar + 3 test).

- [x] **Task 4: Sinkronisasi pencarian + state error/empty Beranda & Jelajahi**
  - Description: Jadikan `EventProvider.query` sumber kebenaran, sinkronkan
    controller pencarian, dan tampilkan error/empty state yang berbeda.
  - Acceptance:
    - [x] Mengetik di Jelajahi langsung terlihat di field Beranda, dan sebaliknya.
    - [x] Clear pencarian mengosongkan kedua field dan hasil.
    - [x] Saat load gagal dan data kosong, muncul pesan error + tombol Coba Lagi,
      bukan "Event Tidak Ditemukan".
    - [x] Empty state hanya muncul saat load sukses tetapi hasil kosong.
    - [x] Controller internal `AppSearchBar` di-dispose dengan benar.
  - Verification: `flutter test test/search_sync_test.dart`,
    `flutter test test/home_states_test.dart`,
    `flutter test test/ui_smoke_test.dart`, `flutter analyze`.
  - Dependencies: Task 3 tidak wajib, tetapi checkpoint Phase 2 menunggu keduanya.
  - Files: `lib/providers/event_provider.dart`, `lib/screens/home/home_screen.dart`,
    `lib/screens/explore/explore_screen.dart`, `lib/widgets/app_search_bar.dart`,
    `test/search_sync_test.dart`, `test/home_states_test.dart`.
  - Estimated scope: Medium (4 file + 2 test).

### Checkpoint: Checkout & Search
- [x] `flutter analyze` bersih.
- [x] Test checkout/search lulus.
- [x] Review visual 390/768/1400: CTA, error state, dan field pencarian (test otomatis).

### Phase 3: Data States, Favorites, Navigation

- [x] **Task 5: State tiket/favorit + perilaku favorit**
  - Description: Tambahkan state loading/error yang jujur pada tiket dan
    favorit, hapus shelf tertunda, dan beri konfirmasi/undo pada Hapus Semua.
  - Acceptance:
    - [x] Gagal memuat tiket menampilkan pesan + Coba Lagi, bukan empty state.
    - [x] Gagal memuat favorit menampilkan pesan + Coba Lagi.
    - [x] Melepas favorit langsung menghilangkan kartu dari layar Favorit.
    - [x] "Hapus Semua" membuka dialog konfirmasi dengan jumlah event.
    - [x] Setelah konfirmasi, SnackBar "Urungkan" mengembalikan favorit.
  - Verification: `flutter test test/favorite_hold_test.dart`,
    `flutter test test/favorite_tab_sync_test.dart`,
    `flutter test test/data_state_test.dart`,
    `flutter test test/ui_smoke_test.dart`, `flutter analyze`.
  - Dependencies: Task 2 (semantics hati favorit).
  - Files: `lib/providers/ticket_provider.dart`,
    `lib/providers/favorite_provider.dart`,
    `lib/screens/ticket/my_tickets_screen.dart`,
    `lib/screens/favorite/favorite_screen.dart`,
    `test/favorite_hold_test.dart`, `test/favorite_tab_sync_test.dart`,
    `test/data_state_test.dart`.
  - Estimated scope: Medium (4 file + 3 test).

- [x] **Task 6: Label rail tablet, notifikasi, dan self check-in**
  - Description: Tampilkan label di rail tablet, ganti tombol notifikasi mati
    dengan empty state yang jujur, dan hapus self check-in attendee.
  - Acceptance:
    - [x] Rail 720-1100 px menampilkan ikon + label teks.
    - [x] Tombol notifikasi membuka bottom sheet "Notifikasi" dengan empty state.
    - [x] Badge notifikasi palsu tidak lagi tampil.
    - [x] Layar tiket tidak lagi menampilkan tombol "Check-in Tiket".
    - [x] Layar tiket menampilkan instruksi "Tunjukkan QR ini ke petugas".
    - [x] Alur Scan QR organizer tetap berfungsi.
  - Verification: `flutter test test/navigation_notifications_test.dart`,
    `flutter test test/ui_smoke_test.dart`,
    `flutter test test/ticket_watch_test.dart`, `flutter analyze`.
  - Dependencies: Task 5 (state tiket).
  - Files: `lib/screens/main_navigation.dart`, `lib/screens/home/home_screen.dart`,
    `lib/widgets/ticket_item.dart`, `lib/screens/ticket/my_tickets_screen.dart`,
    `test/navigation_notifications_test.dart`, `test/ui_smoke_test.dart`.
  - Estimated scope: Medium (4 file + 2 test).

### Checkpoint: Data States, Favorites, Navigation
- [x] `flutter analyze` bersih.
- [x] Test tiket/favorit/navigasi lulus.
- [x] Review manual: rail 768, notifikasi, dan QR attendee (test otomatis).

### Phase 4: Auth Forms

- [x] **Task 7: Validasi, autofill, dan aksesibilitas Login/Register**
  - Description: Samakan kualitas form auth dengan form profil: validator
    inline, autofill, error banner, target 48, dan terms tidak pre-checked.
  - Acceptance:
    - [x] Login dengan field kosong/email invalid menampilkan error inline.
    - [x] Register menolak nama <2 karakter, email invalid, password <8,
      konfirmasi tidak cocok, dan terms belum dicentang — semuanya inline.
    - [x] Checkbox "Ingat saya", link "Lupa Password?", dan "Daftar Sekarang"
      punya target minimal 48.
    - [x] Field punya autofill hint email/password/nama.
    - [x] Error server tampil di banner, bukan SnackBar.
    - [x] Toggle password punya tooltip dinamis.
  - Verification: `flutter test test/auth_form_test.dart`, `flutter analyze`.
  - Dependencies: Task 1 (pola tombol ikon) dan `FormErrorBanner` yang sudah ada.
  - Files: `lib/screens/auth/login_screen.dart`,
    `lib/screens/auth/register_screen.dart`, `test/auth_form_test.dart`.
  - Estimated scope: Medium (2 layar + test).

### Checkpoint: Auth Forms
- [x] `flutter analyze` bersih.
- [x] Test auth lulus (9 test).
- [x] Review error inline, autofill, dan target 48 di 390 (test otomatis).

### Phase 5: Verification & Documentation

- [x] **Task 8: Verifikasi akhir + dokumentasi**
  - Description: Perbarui dokumentasi dan jalankan Definition of Done.
  - Acceptance:
    - [x] `flutter analyze` — No issues found.
    - [x] `flutter test` — 168 test lulus.
    - [x] `flutter build web --release --dart-define-from-file=supabase.local.json`
      sukses.
    - [x] `DESIGN_SPEC.md`, `LAPORAN_PROGRESS.md`, dan `tasks/todo.md` diperbarui.
  - Verification: tiga perintah Definition of Done + review dokumen.
  - Dependencies: Tasks 1-7.
  - Files: `DESIGN_SPEC.md`, `LAPORAN_PROGRESS.md`, `tasks/todo.md`.
  - Estimated scope: Small.

### Checkpoint: Complete
- [x] Semua acceptance criteria P1 terpenuhi.
- [x] Tidak ada dependency baru.
- [x] Temuan P2 yang tersisa dicatat untuk sprint berikutnya.
- [x] Skor akhir: 6.1/10 (audit awal) → 7.8/10 (penilaian mandiri setelah P1).

## Risks and Mitigations

| Risk | Impact | Mitigation |
| --- | --- | --- |
| Perubahan perilaku favorit memecahkan test lama | Sedang | Update test sesuai perilaku baru; jangan hapus assertion |
| Sticky CTA tertutup keyboard | Sedang | Uji 390x844 dengan keyboard terbuka; gunakan `SafeArea` + `resizeToAvoidBottomInset` |
| Layout dua kolom di 1024 terlalu sempit | Sedang | Uji 1024 dan 1400; fallback ke satu kolom bila perlu |
| Menghapus self check-in dianggap mengurangi fitur | Rendah | RPC memang organizer-only; alur organizer tetap di Scan QR |
| Listener pencarian memicu loop | Sedang | Guard `if (controller.text != provider.query)` dan lepas listener di dispose |
| Test auth mengenai jaringan | Tinggi | Uji jalur validasi saja atau pakai fake `AuthProvider` |
| Data pemesan belum tersimpan di backend | Sedang | Catat sebagai follow-up; P1 hanya menghapus data palsu dan validasi UI |

## Open Questions

- **Persistensi data pemesan:** RPC `checkout` saat ini tidak menerima nama,
  email, atau HP pemesan. P1 hanya memperbaiki UI dan validasi. Jika data harus
  disimpan, perlu perubahan RPC/schema — minta persetujuan terpisah.
- **P2 yang sengaja ditunda:** dark mode, lokalisasi, reduced motion, native
  share/deep link, push notification, normalisasi token radius/warna, dan
  konten rating/organizer nyata.

---

# P2 Implementation Plan: Fondasi, Konten, Checkout, Deep Link, Share, Notifikasi

Spec: `docs/P2_CAPABILITY_MAP.md`, `docs/P2_MODULE_SPECS.md`.
Ruang lingkup: P2 tanpa dark mode. Firebase/push live ditunda.

## Architecture Decisions

- **Locale dipaksa `id_ID`.** Aplikasi berbahasa Indonesia; format tanggal/angka
  memakai helper terpusat di `lib/core/formatters.dart`.
- **Reduced motion dibaca dari `MediaQuery.disableAnimations`.** Tidak ada
  preferensi aplikasi terpisah; pengaturan aksesibilitas OS menjadi sumber.
- **Token desain dinormalisasi.** Radius/permukaan/overlay baru ditambahkan dan
  alias lama dipertahankan agar pemanggil lama tidak pecah.
- **Organizer dinormalisasi, ownership event tetap `events.organizer_id`.**
  Kolom baru `organizer_profile_id` menghubungkan event ke tabel `organizers`
  tanpa merusak RLS/check-in yang sudah memakai `organizer_id` sebagai pemilik.
- **Rating read-only.** Tidak ada tabel review atau UI kirim rating di P2.
- **Buyer data di `transactions`.** RPC `checkout` diperluas; versi lama
  di-drop agar PostgREST tidak ambigu.
- **Deep link memakai custom scheme + web hash.** `DeepLinkService.eventUri`
  menjadi satu-satunya pembuat tautan event.
- **Share memakai abstraksi gateway.** Implementasi `share_plus`; clipboard
  tetap fallback dan dapat diuji tanpa platform channel.
- **Notifikasi hanya scaffold.** Tabel token + feed in-app + abstraksi push;
  tidak ada dependency Firebase.

## Task List

### Phase 1: Core

- [ ] Task 1: Lokalisasi `id_ID`, helper format terpusat, reduced motion, token desain
  - Acceptance: locale `id_ID` aktif; `formatRp`/`formatTanggal` tetap benar;
    `AppMotion.duration` nol saat reduced motion; token radius/permukaan dipakai.
  - Verify: `flutter test test/localization_test.dart test/reduced_motion_test.dart test/design_tokens_test.dart`, `flutter analyze`.
  - Files: `pubspec.yaml`, `lib/main.dart`, `lib/core/formatters.dart`,
    `lib/core/motion.dart`, `lib/core/theme.dart`, `lib/widgets/event_card.dart`,
    `lib/screens/splash/splash_screen.dart`, `lib/screens/main_navigation.dart`.
  - Estimated scope: Medium.

### Checkpoint: Core
- [ ] `flutter analyze` bersih
- [ ] Test core lulus
- [ ] Tidak ada regresi format tanggal/rupiah

### Phase 2: Event Content

- [ ] Task 2: Schema organizer/rating + model + API + UI Detail Event
  - Acceptance: rating dan organizer berasal dari model; fallback aman bila
    migrasi belum dijalankan; tombol "Ikuti" palsu dihapus.
  - Verify: `flutter test test/event_content_test.dart test/ui_smoke_test.dart`, `flutter analyze`.
  - Files: `supabase/p2_event_content.sql`, `lib/models/organizer.dart`,
    `lib/models/event.dart`, `lib/services/supabase_api.dart`,
    `lib/services/mock_api_service.dart`, `lib/screens/event/event_detail_screen.dart`.
  - Estimated scope: Medium.

### Checkpoint: Event Content
- [ ] Test event content lulus
- [ ] Smoke test Detail Event di 390/768/1400 lulus

### Phase 3: Checkout Buyer

- [ ] Task 3: Persistensi buyer di schema, RPC, model, provider, UI
  - Acceptance: nama/email/WhatsApp tersimpan di transaksi mock; UI mengirim
    nilai form; RPC baru memuat tiga parameter buyer.
  - Verify: `flutter test test/checkout_buyer_test.dart test/checkout_form_test.dart test/checkout_rules_test.dart`, `flutter analyze`.
  - Files: `supabase/p2_checkout_buyer.sql`, `lib/models/transaction_record.dart`,
    `lib/services/api_service.dart`, `lib/services/supabase_api.dart`,
    `lib/services/mock_api_service.dart`, `lib/providers/ticket_provider.dart`,
    `lib/screens/checkout/checkout_screen.dart`.
  - Estimated scope: Medium.

### Checkpoint: Checkout Buyer
- [ ] Test checkout lama dan baru lulus
- [ ] Tidak ada pemanggil RPC checkout tanpa buyer di aplikasi

### Phase 4: Deep Link

- [ ] Task 4: Parser/generator tautan, provider antrean, host, konfigurasi platform
  - Acceptance: `eventkuy://event/<id>` dan `/#/event/<id>` terurai; tautan
    tertunda dibuka setelah MainNavigation siap.
  - Verify: `flutter test test/deep_link_test.dart`, `flutter analyze`.
  - Files: `pubspec.yaml`, `lib/core/deep_link.dart`,
    `lib/providers/deep_link_provider.dart`, `lib/widgets/deep_link_host.dart`,
    `lib/main.dart`, `android/app/src/main/AndroidManifest.xml`,
    `ios/Runner/Info.plist`.
  - Estimated scope: Medium.

### Checkpoint: Deep Link
- [ ] Unit parsing lulus
- [ ] Konfigurasi Android/iOS diperiksa manual

### Phase 5: Share

- [ ] Task 5: Share sheet + fallback clipboard
  - Acceptance: gateway menerima teks berisi tautan event; kegagalan gateway
    menyalin ke clipboard; snackbar sesuai hasil.
  - Verify: `flutter test test/event_share_test.dart`, `flutter analyze`.
  - Files: `pubspec.yaml`, `lib/services/share_service.dart`,
    `lib/screens/event/event_detail_screen.dart`, `test/event_share_test.dart`.
  - Estimated scope: Small.

### Checkpoint: Share
- [ ] Test share lulus
- [ ] Verifikasi share sheet perangkat dicatat sebagai pending

### Phase 6: Notifications Scaffold

- [ ] Task 6: Token table, feed in-app, provider, abstraksi push
  - Acceptance: feed tampil dari API; unread badge nyata; mark-read bekerja;
    token no-op tidak error; empty state lama tetap.
  - Verify: `flutter test test/notification_feed_test.dart test/navigation_notifications_test.dart`, `flutter analyze`.
  - Files: `supabase/p2_notifications.sql`, `lib/models/app_notification.dart`,
    `lib/services/api_service.dart`, `lib/services/supabase_api.dart`,
    `lib/services/mock_api_service.dart`, `lib/services/push_messaging_service.dart`,
    `lib/providers/notification_provider.dart`, `lib/screens/home/home_screen.dart`,
    `lib/main.dart`.
  - Estimated scope: Medium.

### Checkpoint: Notifications
- [ ] Test notifikasi lulus
- [ ] Pengiriman push live dinyatakan belum terverifikasi

### Phase 7: Final Verification

- [ ] Task 7: Dokumentasi + Definition of Done
  - Acceptance: `flutter analyze` bersih; seluruh test lulus; web build sukses;
    dokumen diperbarui; item belum terverifikasi dicatat.
  - Verify: tiga perintah Definition of Done.
  - Files: `DESIGN_SPEC.md`, `LAPORAN_PROGRESS.md`, `tasks/plan.md`, `tasks/todo.md`.
  - Estimated scope: Small.

### Phase 8: Organizer Event CRU

- [ ] Task 8: Form buat/edit event + upload poster
  - Acceptance: organizer dapat membuat dan mengubah nama, deskripsi,
    kategori, tanggal, jam mulai/selesai, lokasi, harga, kuota, dan poster;
    poster diunggah ke Supabase Storage `event-images` dan public URL-nya
    disimpan ke `events.image_url`; GIF dan file > 5 MB ditolak; dashboard
    menampilkan seluruh event milik organizer.
  - Verify: `flutter test test/event_crud_test.dart test/event_image_service_test.dart test/organizer_event_editor_test.dart`,
    `flutter test test/ui_smoke_test.dart --plain-name "OrganizerDashboard"`,
    `flutter analyze`.
  - Files: `lib/models/event_draft.dart`, `lib/services/image_validation.dart`,
    `lib/services/event_image_service.dart`, `lib/services/api_service.dart`,
    `lib/services/supabase_api.dart`, `lib/services/mock_api_service.dart`,
    `lib/providers/event_provider.dart`,
    `lib/screens/organizer/organizer_event_editor_screen.dart`,
    `lib/screens/organizer/organizer_dashboard_screen.dart`,
    `supabase/organizer_events.sql`, `assets/images/events/README.md`.
  - Estimated scope: Large.

### Checkpoint: Organizer Event CRU
- [ ] Test CRU event, validasi gambar, dan editor lulus
- [ ] Form 390x844 bebas overflow
- [ ] Migrasi `supabase/organizer_events.sql` dijalankan manual
- [ ] Upload poster live diverifikasi dengan akun organizer

### Phase 9: Navigasi Role-Aware Organizer

- [ ] Task 9: Pisahkan pengalaman organizer dari pembeli
  - Acceptance: organizer langsung masuk Dashboard Organizer sebagai Beranda;
    navbar mobile berisi Beranda, Scan QR besar di tengah, dan Profil; rail
    tablet dan sidebar desktop memakai aksi Scan QR menonjol; tab pembeli tidak
    dirender; deep link event dikonsumsi tanpa membuka detail; profil organizer
    tidak menampilkan statistik pembeli, Riwayat Transaksi, atau Mode Organizer;
    splash/login tidak memuat tiket/favorit organizer.
  - Verify: `flutter test test/organizer_navigation_test.dart test/profile_screen_test.dart`,
    `flutter test`, `flutter analyze`, web release build.
  - Files: `lib/screens/main_navigation.dart`,
    `lib/screens/profile/profile_screen.dart`,
    `lib/screens/organizer/organizer_dashboard_screen.dart`,
    `lib/screens/splash/splash_screen.dart`,
    `lib/screens/auth/login_screen.dart`,
    `test/organizer_navigation_test.dart`, `test/profile_screen_test.dart`.
  - Estimated scope: Medium.

### Checkpoint: Navigasi Role-Aware Organizer
- [ ] Test navigasi organizer mobile/tablet/desktop lulus
- [ ] Profil organizer bebas fitur pembeli
- [ ] Deep link event tidak membuka detail untuk organizer
- [ ] `flutter analyze`, seluruh test, dan web build lulus

## Risks and Mitigations

| Risk | Impact | Mitigation |
| --- | --- | --- |
| Migrasi Supabase belum dijalankan | Tinggi | Fallback select tanpa join; SQL idempotent; catat langkah manual |
| Overload RPC checkout ambigu | Tinggi | Drop signature lama sebelum membuat yang baru |
| Buyer fields memecahkan test lama | Sedang | Parameter opsional di Dart; UI selalu mengirim; test mock tetap jalan |
| `app_links`/`share_plus` gagal di platform | Sedang | Abstraksi gateway + fallback clipboard; verifikasi perangkat dicatat |
| Reduced motion mengubah animasi global | Rendah | Hanya durasi; test khusus |
| Feed notifikasi memecahkan empty state | Sedang | Empty state dipertahankan; badge hanya bila unread > 0 |
| Firebase dianggap selesai | Sedang | Nyatakan scaffold-only dan belum terverifikasi di laporan |

---

# Implementation Plan: Organizer Completion (Audit Follow-up)

## Overview

Menutup tiga temuan Tinggi audit organizer dan melengkapi fitur operasional
yang sebelumnya masih placeholder: daftar Peserta, pengaturan Tiket & Kuota,
serta Laporan penjualan/check-in. Perubahan mencakup state dashboard, validasi
editor, reset filter antar-sesi, satu migrasi RLS transaksi, model/API baru,
tiga layar organizer, dan test regresi.

## Architecture Decisions

- **Dashboard memakai `EventProvider.allEvents`, bukan `events` yang terfilter.**
  Filter pencarian/kategori milik pembeli tidak boleh menentukan data organizer.
- **Statistik dashboard punya state loading/error/retry.** Kegagalan satu event
  tidak lagi dianggap nol; data yang berhasil dimuat tetap ditampilkan dengan
  banner peringatan, dan kegagalan total menampilkan tombol coba lagi.
- **Filter EventProvider direset saat logout/hapus akun.** Dashboard tetap aman
  karena memakai `allEvents`, reset mencegah filter bocor ke sesi berikutnya.
- **Editor memakai `friendlyError()` dan validasi klien.** Harga dikunci bila
  sudah ada tiket terjual; kuota terbatas tidak boleh lebih kecil dari `sold`.
- **Transaksi organizer dibaca lewat satu metode API.**
  `fetchOrganizerTransactions()` mengembalikan transaksi event milik organizer
  beserta data pembeli dan status check-in tiket. Satu sumber data dipakai
  Peserta dan Laporan agar angka konsisten.
- **Transaksi dibaca lewat RPC `organizer_transactions()`, bukan policy SELECT
  baru.** Fungsi `security definer` memfilter `e.organizer_id = auth.uid()` dan
  menyertakan status check-in tiket. RPC yang belum dibuat menghasilkan error
  yang terlihat, bukan daftar kosong yang sulit dibedakan dari "belum ada
  penjualan". Aplikasi tetap menyaring `event_id` milik organizer sebagai
  lapisan kedua.
- **Tiket & Kuota memakai `EventProvider.saveEvent`.** Tidak ada endpoint baru;
  editor kuota hanya mengirim draft event dengan kuota baru, sehingga aturan
  backend (harga terkunci, kuota >= sold) tetap berlaku.
- **Layar baru menerima `EventKuyApi?` untuk test.** Pola ini sama dengan
  `TransactionHistoryScreen`; produksi memakai `SupabaseApi`.

## Task List

### Phase A: Correctness Fixes

- [x] **Task A1: Dashboard stats loading/error/allEvents**
  - Acceptance: dashboard memakai `allEvents`; kartu menampilkan placeholder
    saat memuat, bukan 0; error total menampilkan banner + Coba Lagi; error
    sebagian tetap menampilkan data yang berhasil; tidak ada fallback event
    pertama saat user null.
  - Verify: `flutter test test/organizer_dashboard_test.dart`,
    `flutter test test/ui_smoke_test.dart --plain-name "OrganizerDashboard"`.
  - Dependencies: None.
  - Files: `lib/screens/organizer/organizer_dashboard_screen.dart`,
    `test/ui_smoke_test.dart`, `test/organizer_dashboard_test.dart`.
  - Estimated scope: Medium.

- [x] **Task A2: Editor save errors + price/quota guards**
  - Acceptance: error server ditampilkan lewat `friendlyError()`; field harga
    disabled dan diberi alasan bila `event.sold > 0`; kuota terbatas < sold
    ditolak sebelum request; pesan "Stok tiket habis." dsb. terlihat.
  - Verify: `flutter test test/organizer_event_editor_test.dart`.
  - Dependencies: None.
  - Files: `lib/screens/organizer/organizer_event_editor_screen.dart`,
    `lib/models/event_draft.dart`, `test/organizer_event_editor_test.dart`.
  - Estimated scope: Small.

- [x] **Task A3: EventProvider allEvents/resetFilters + logout cleanup**
  - Acceptance: `allEvents` mengabaikan query/kategori; `resetFilters()`
    mengosongkan keduanya; logout dan hapus akun memanggil reset; filter
    pembeli tidak menyembunyikan event organizer di dashboard.
  - Verify: `flutter test test/organizer_event_provider_test.dart`,
    `flutter test test/organizer_dashboard_test.dart`.
  - Dependencies: A1.
  - Files: `lib/providers/event_provider.dart`,
    `lib/screens/profile/profile_screen.dart`,
    `test/organizer_event_provider_test.dart`.
  - Estimated scope: Small.

### Checkpoint A
- [x] Test dashboard/editor/provider lulus
- [x] `flutter analyze` bersih

### Phase B: Organizer Data Layer

- [x] **Task B1: SQL migration `organizer_reporting.sql`**
  - Acceptance: RPC `organizer_transactions()` security definer hanya
    mengembalikan transaksi event milik `auth.uid()`, menyertakan status dan
    waktu check-in tiket; index `transactions(event_id)`; idempotent.
  - Verify: review SQL; tidak ada service role key.
  - Dependencies: None.
  - Files: `supabase/organizer_reporting.sql`.
  - Estimated scope: Small.

- [x] **Task B2: Model + API transaksi organizer**
  - Acceptance: `OrganizerTransaction` memuat event, tiket, pembeli, nominal,
    waktu bayar/check-in; `fetchOrganizerTransactions()` ada di kontrak,
    SupabaseApi, dan Mock; `Ticket.checkedInAt` terisi dari Supabase/mock.
  - Verify: `flutter test test/organizer_reporting_test.dart`,
    `flutter test test/ticket_watch_test.dart`.
  - Dependencies: B1 (untuk live), model/API bisa paralel.
  - Files: `lib/models/organizer_transaction.dart`, `lib/models/ticket.dart`,
    `lib/services/api_service.dart`, `lib/services/supabase_api.dart`,
    `lib/services/mock_api_service.dart`,
    `test/organizer_reporting_test.dart`.
  - Estimated scope: Medium.

### Checkpoint B
- [x] Mock checkout menghasilkan transaksi organizer yang bisa dibaca
- [x] `flutter analyze` bersih

### Phase C: Organizer Screens

- [x] **Task C1: Layar Peserta**
  - Acceptance: daftar peserta paid/checked-in dengan nama, email, telepon,
    kode tiket, event, status, dan waktu check-in; pencarian + filter event;
    loading/error/empty state; pull-to-refresh.
  - Verify: `flutter test test/organizer_participants_test.dart`.
  - Dependencies: B2.
  - Files: `lib/screens/organizer/organizer_participants_screen.dart`,
    `test/organizer_participants_test.dart`.
  - Estimated scope: Medium.

- [x] **Task C2: Layar Tiket & Kuota**
  - Acceptance: daftar event dengan harga, terjual, kuota, progress; dialog
    kuota memvalidasi >= sold (0 = tanpa batas); simpan memperbarui provider;
    error ditampilkan jelas.
  - Verify: `flutter test test/organizer_tickets_test.dart`.
  - Dependencies: A2, A3.
  - Files: `lib/screens/organizer/organizer_tickets_screen.dart`,
    `lib/models/event_draft.dart`, `test/organizer_tickets_test.dart`.
  - Estimated scope: Medium.

- [x] **Task C3: Layar Laporan**
  - Acceptance: ringkasan tiket terjual, check-in, tingkat check-in,
    pendapatan tiket, total dibayar pembeli; rincian per event; loading/error/
    empty; pull-to-refresh.
  - Verify: `flutter test test/organizer_reports_test.dart`.
  - Dependencies: B2.
  - Files: `lib/screens/organizer/organizer_reports_screen.dart`,
    `test/organizer_reports_test.dart`.
  - Estimated scope: Medium.

- [x] **Task C4: Wire dashboard menu**
  - Acceptance: menu Peserta/Tiket/Laporan membuka layar masing-masing,
    bukan snackbar; kembali ke dashboard menyegarkan statistik.
  - Verify: `flutter test test/organizer_dashboard_test.dart`,
    `flutter test test/organizer_navigation_test.dart`.
  - Dependencies: C1, C2, C3.
  - Files: `lib/screens/organizer/organizer_dashboard_screen.dart`,
    `test/organizer_dashboard_test.dart`.
  - Estimated scope: Small.

### Checkpoint C
- [x] Tiga layar bebas overflow di 390/768/1400
- [x] Test navigasi menu lulus
- [x] `flutter analyze` bersih

### Phase D: Verification & Report

- [x] **Task D1: Full verification**
  - Acceptance: `flutter analyze` bersih; `flutter test` lulus;
    web release build sukses.
  - Verify: tiga perintah Definition of Done.
  - Dependencies: A-C.
  - Files: tidak ada perubahan kode baru.
  - Estimated scope: Small.

- [x] **Task D2: Koreksi Bab 6 + rebuild DOCX**
  - Acceptance: kalimat harga/kuota pada kartu event dihapus/disesuaikan;
    status menu Peserta/Tiket/Laporan diperbarui bila perlu; DOCX filled dan
    template dibangun ulang serta lolos validasi OpenXML.
  - Verify: cek jumlah gambar/tabel/placeholder; validasi zip XML.
  - Dependencies: D1.
  - Files: `C:\Users\Orang\AppData\Local\Temp\opencode\bab6_build\build_bab6.js`,
    `Laporan_Progress_EventKuy_Bab6.docx`,
    `Laporan_Progress_EventKuy_Bab6_TEMPLATE_GAMBAR.docx`.
  - Estimated scope: Small.

- [x] **Task D3: Catat migrasi manual**
  - Acceptance: instruksi menjalankan `supabase/organizer_reporting.sql`
    disampaikan; status live read-only diverifikasi bila memungkinkan.
  - Verify: SQL Editor manual oleh user.
  - Dependencies: B1.
  - Files: `supabase/organizer_reporting.sql`, `tasks/todo.md`.
  - Estimated scope: XS.
  - Catatan: instruksi sudah dicatat; verifikasi live belum dilakukan karena
    kredensial SQL Editor dipegang user.

### Checkpoint D
- [x] Definition of Done lulus
- [x] Dokumen Bab 6 akurat
- [x] Migrasi manual dan sisa keterbatasan dicatat

---

# Implementation Plan: MVVM Formalization

## Overview

Memformalkan arsitektur EventKuy dari “layered + Provider/ChangeNotifier yang
mirip MVVM” menjadi MVVM yang konsisten: View tidak mengetahui sumber data,
ViewModel menangani state dan orchestrasi, Model tetap DTO, dan `EventKuyApi`
tetap menjadi kontrak data. Pekerjaan dilakukan bertahap per layar, bukan
rewrite, agar 321 test yang sudah hijau tetap menjadi jaring pengaman.

## Architecture Decisions

- **ViewModel = `ChangeNotifier`.** Tidak menambah framework baru. `provider`
  tetap dipakai; yang berubah adalah disiplin pemisahan tanggung jawab.
- **Folder `lib/providers/` dipertahankan.** `Provider` adalah mekanisme,
  `ViewModel` adalah peran. Rename global tidak dilakukan karena kosmetik.
- **ViewModel layar didaftarkan per rute.** `ChangeNotifierProvider` membungkus
  layar, bukan didaftarkan di `MultiProvider` global, agar lifecycle mengikuti
  layar dan tidak bocor antar-tab.
- **View hanya boleh:** merender, meneruskan input ke ViewModel, dan menyimpan
  state UI murni (obscure password, index carousel, tab, controller teks).
- **ViewModel tidak mengimpor Flutter UI.** Boleh `ChangeNotifier`; tidak boleh
  `BuildContext`, widget, atau navigasi.
- **`EventKuyApi` tetap menjadi kontrak data.** Tidak dipecah per domain dalam
  pekerjaan ini; pemecahan kontrak bisa menjadi plan terpisah.
- **`AuthApi` adalah pengecualian yang diperbaiki.** `AuthProvider` saat ini
  memakai `Supabase.instance.client` langsung; task 2.1 menutup celah ini.
- **Tidak menambah UseCase/Repository per domain.** Itu Clean Architecture,
  bukan MVVM, dan bukan scope pekerjaan ini.

## Task List

### Phase 0: Baseline & Konvensi
- [ ] Task 0.1: Konvensi MVVM (`docs/MVVM_CONVENTION.md`)
- [ ] Task 0.2: Baseline `flutter analyze`, `flutter test`, web build

### Checkpoint: Baseline
- [ ] Baseline hijau
- [ ] Konvensi disetujui user

### Phase 1: Organizer
- [ ] Task 1.1: `ParticipantsViewModel`
- [ ] Task 1.2: `ReportsViewModel`
- [ ] Task 1.3: `TransactionHistoryViewModel`
- [ ] Task 1.4: `EventEditorViewModel`

### Checkpoint: Organizer
- [ ] Tidak ada `SupabaseApi()` di `lib/screens/organizer/`
- [ ] Test organizer lulus; smoke 390/768/1400 bebas overflow
- [ ] `flutter analyze` bersih

### Phase 2: Auth & Checkout (Opsional)
- [ ] Task 2.1: `AuthApi` + implementasi Supabase
- [ ] Task 2.2: `LoginViewModel` + `RegisterViewModel`
- [ ] Task 2.3: `CheckoutViewModel` — form, qty, voucher
- [ ] Task 2.4: `CheckoutViewModel` — proses bayar & navigasi

### Checkpoint: Auth & Checkout
- [ ] Test auth + checkout lulus
- [ ] Tidak ada `Supabase.instance` di provider selain implementasi `AuthApi`
- [ ] `flutter analyze` bersih

### Phase 3: Verifikasi & Dokumentasi
- [ ] Task 3.1: Perbarui `README.md` dan `LAPORAN_PROGRESS.md`
- [ ] Task 3.2: Definition of Done penuh
- [ ] Task 3.3: Regression manual

### Checkpoint: Selesai
- [ ] Definition of Done lulus
- [ ] Dokumentasi akurat
- [ ] Sisa keterbatasan dicatat

Detail acceptance criteria, file, dan scope per task ada di `tasks/todo.md`
bagian **MVVM Formalization**.

## Risks and Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| Big-bang rewrite memecahkan 321 test | Tinggi | Per layar; checkpoint di tiap phase |
| VM layar bocor state antar-tab | Sedang | Provider per rute, bukan global |
| `BuildContext` masuk ke VM | Sedang | Aturan konvensi + code review |
| Perilaku UI berubah saat ekstraksi | Sedang | Widget test lama wajib lulus tanpa diubah |
| Task checkout terlalu besar | Sedang | Dipecah menjadi 2.3 dan 2.4 |
| Waktu melebihi perkiraan | Rendah | Phase 2 opsional, bisa ditunda |

## Open Questions

- Apakah nama class lama (`EventProvider`, `TicketProvider`) perlu diubah
  menjadi `*ViewModel`? Rekomendasi: tidak, kecuali diminta rubrik/laporan.
- Apakah `AuthApi` masuk scope sekarang atau ditunda? Rekomendasi: tunda sampai
  Phase 1 selesai.
- Apakah `EventEditorViewModel` perlu menangani pemilihan gambar? Rekomendasi:
  tidak; View tetap memegang `ImagePicker`, VM hanya menerima file/bytes.

---

# Plan: Batas Satu Event per Organizer

Status: **Disetujui** (17 Desember 2026). Spec: `SPEC-organizer-single-event.md`.
Tidak mengubah rencana MVVM di atas; ini pekerjaan terpisah yang ditambahkan
setelahnya.

## Phase S0 — Kontrak & Aturan Bersama
- [x] Task S0.1: `lib/core/organizer_rules.dart` — konstanta `maxEventsPerOrganizer = 1` dan `organizerEventLimitMessage`.
  - Acceptance: satu sumber pesan batas untuk UI, mock, dan provider.
  - Verify: `test/organizer_single_event_test.dart`, `flutter analyze`.
- [x] Task S0.2: `lib/core/errors.dart` — petakan Postgrest `23505` dengan constraint `events_one_per_organizer_idx` ke `organizerEventLimitMessage`.
  - Acceptance: error unik index tampil sebagai pesan batas, bukan "Data sudah ada.".
  - Verify: unit test `friendlyError`.

## Phase S1 — Data Layer & Provider
- [x] Task S1.1: `EventKuyApi.deleteEvent(String eventId)` di `lib/services/api_service.dart`.
- [x] Task S1.2: `MockApiService` — tolak `createEvent` bila `organizerId` sudah memiliki event; implementasi `deleteEvent` (tolak bila event punya tiket; lempar `StateError` bila tidak ditemukan).
- [x] Task S1.3: `SupabaseApi.deleteEvent` — `.from('events').delete().eq('id', id).select('id')`; lempar `StateError('Event tidak ditemukan.')` bila 0 baris.
- [x] Task S1.4: `EventProvider` — `ownedEventCount(userId)`, `canCreateEvent(userId)`, `deleteEvent(eventId)` yang memperbarui daftar lokal.
  - Acceptance: update/baca tetap berjalan; hapus membebaskan slot.
  - Verify: `test/organizer_single_event_test.dart`, `test/event_crud_test.dart`.

## Phase S2 — UI Dashboard & Editor
- [x] Task S2.1: Dashboard — sembunyikan tombol "Buat Event Baru" bila `canCreateEvent(user?.id)` false; tampilkan "Maksimal 1 event"; guard `_openEditor`; setelah hapus tampilkan "Event berhasil dihapus.".
- [x] Task S2.2: Editor — guard `_save` mode buat bila batas tercapai; ikon hapus (`event-editor-delete`) di AppBar mode edit + dialog konfirmasi (`event-editor-delete-confirm`); pop `false` saat terhapus, `true` saat tersimpan, `null` saat kembali.
  - Acceptance: event bertiket menampilkan pesan gagal dan tetap ada.
  - Verify: widget test dashboard/editor.

## Phase S3 — Database, Dokumentasi & Verifikasi
- [x] Task S3.1: `supabase/organizer_single_event.sql` — unique partial index `events_one_per_organizer_idx`, `grant delete on table public.events to authenticated`, update `guard_event_write` (tolak INSERT kedua).
- [x] Task S3.2: Perbarui `supabase/RUN_ORDER.md` (#13), `README.md`, `LAUNCH_CHECKLIST.md`, dan catatan usang di `tasks/todo.md`.
- [x] Task S3.3: `flutter analyze` bersih dan seluruh `flutter test` lulus (340 test per 22 Desember 2026).
- [x] Task S3.4: (Manual user) `supabase/organizer_single_event.sql` sudah diterapkan di project live (22 Desember 2026); daftar verifikasi read-only ada di `supabase/RUN_ORDER.md`.

## Risiko
| Risiko | Mitigasi |
|---|---|
| Race dua insert bersamaan | Unique partial index `events_one_per_organizer_idx` |
| Organizer diuji lewat REST langsung | Trigger `guard_event_write` + index, bukan hanya UI |
| Hapus event bertiket menghapus tiket pembeli | Trigger `prevent_event_delete_with_tickets` dipertahankan |
| Data lama organizer dengan >1 event | Batas hanya ditegakkan saat INSERT; data lama tidak dihapus |
| Error unik bocor ke UI | `friendlyError` memetakan nama constraint ke pesan batas |
