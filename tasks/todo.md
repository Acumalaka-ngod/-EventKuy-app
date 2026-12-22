# Todo — Profil EventKuy

Spec: `docs/SPEC-profile.md`
Plan: `tasks/plan.md`

Status: implementasi selesai. Verifikasi otomatis (`flutter analyze`,
`flutter test`, build web) lulus. Tersisa migrasi Supabase dan uji manual.

## Phase 1 — Foundation & Data

- [x] Task 1: Model `TransactionRecord` + `fetchTransactions` (kontrak, Supabase, Mock)
  - Acceptance: mock checkout menghasilkan satu transaksi per tiket; Supabase join `tickets(code)` + `events(title)`
  - Verify: `flutter analyze`, test mock transaksi
  - Files: `lib/models/transaction_record.dart`, `lib/services/api_service.dart`, `lib/services/supabase_api.dart`, `lib/services/mock_api_service.dart`
- [x] Task 2: `AppUser.avatarUrl`, `AuthProvider.updateProfile/changePassword`, `AvatarService`, `supabase/avatars.sql`
  - Acceptance: profil bisa di-update tanpa logout; upload mengembalikan public URL
  - Verify: `flutter analyze`
  - Files: `lib/models/user.dart`, `lib/providers/auth_provider.dart`, `lib/services/avatar_service.dart`, `supabase/avatars.sql`
  - [x] Validasi avatar hanya JPG/PNG/WebP (GIF ditolak) lewat magic bytes + ekstensi + MIME di client dan `AvatarService`
  - [x] Bucket `avatars` dibatasi `file_size_limit` 5 MB dan `allowed_mime_types` di server

## Phase 2 — Identity

- [x] Task 3: `EditProfileScreen`
  - Acceptance: nama kosong/1 karakter ditolak; foto >5 MB ditolak; simpan sukses memperbarui provider
  - Verify: `flutter test test/edit_profile_test.dart` — 6 test lulus
  - Files: `lib/screens/profile/edit_profile_screen.dart`, `test/edit_profile_test.dart`
- [x] Task 4: `ProfileScreen` + `SettingsScreen`
  - Acceptance: statistik Check-in nyata; badge sesuai role; gear membuka Pengaturan; menu aktif
  - Verify: `flutter test test/profile_screen_test.dart` — 9 test lulus
  - Files: `lib/screens/profile/profile_screen.dart`, `lib/screens/profile/settings_screen.dart`, `test/profile_screen_test.dart`

## Phase 3 — Security

- [x] Task 5: `ChangePasswordScreen`
  - Acceptance: validasi panjang/konfirmasi/password lama; sukses mengosongkan form
  - Verify: `flutter test test/change_password_test.dart` — 6 test lulus
  - Files: `lib/screens/profile/change_password_screen.dart`, `test/change_password_test.dart`

## Phase 4 — History

- [x] Task 6: `TransactionHistoryScreen`
  - Acceptance: daftar terbaru dulu, format Rupiah, chip status, metode pembayaran, empty state, pull-to-refresh
  - Verify: `flutter test test/transaction_history_test.dart` — 4 test lulus
  - Files: `lib/screens/profile/transaction_history_screen.dart`, `test/transaction_history_test.dart`

## Phase 5 — Help

- [x] Task 7: `HelpCenterScreen`
  - Acceptance: minimal 8 FAQ dalam 3 kategori, accordion, pencarian, empty state
  - Verify: `flutter test test/help_center_test.dart` — 4 test lulus
  - Files: `lib/screens/profile/help_center_screen.dart`, `test/help_center_test.dart`

## Batch 1 — Perbaikan UI/UX Profil

- [x] C1/C2: semantics + target sentuh 48 pada gear, kamera avatar, Ganti Foto, dan Coba Lagi
- [x] H1: kontras `textFaint` dan `amber` memenuhi AA; token `amberSoft` untuk chip Menunggu
- [x] H2: label field terbaca pembaca layar (nama, email, peran, ketiga field password)
- [x] H3: error validasi inline lewat `InputDecoration.errorText` + fokus ke field invalid; error server lewat banner `liveRegion`, bukan SnackBar
- Verify: `flutter test test/profile_contrast_test.dart`, `test/profile_screen_test.dart`, `test/edit_profile_test.dart`, `test/change_password_test.dart`, `test/transaction_history_test.dart`

## Batch 2 — Perbaikan UI/UX Beranda & Keamanan

- [x] H5: avatar beranda punya label "Buka profil", tombol notifikasi berlabel "Notifikasi", keduanya target sentuh 48
- [x] Toggle password berubah antara "Lihat password" dan "Sembunyikan password" (tooltip + semantics) dengan target 48
- Verify: `flutter test test/home_topbar_test.dart`, `test/change_password_test.dart`, `test/avatar_service_test.dart`, `test/edit_profile_test.dart`

## Perbaikan Share Event

- [x] Tombol bagikan benar-benar menyalin info event (judul, tanggal/waktu, lokasi, harga) ke clipboard, bukan hanya menampilkan SnackBar
- Verify: `flutter test test/event_share_test.dart`

## Final Verification

- [x] `flutter analyze` — No issues found
- [x] `flutter test` — 120 test lulus
- [x] `flutter build web --release --dart-define-from-file=supabase.local.json` — sukses
- [x] Jalankan `supabase/avatars.sql` versi awal (bucket + policy Storage)
- [ ] Jalankan ulang `supabase/avatars.sql` untuk batas MIME/ukuran di bucket
- [x] Jalankan `supabase/qty_voucher_stock.sql`
- [ ] Uji manual: edit profil, avatar (termasuk tolak GIF), password, riwayat transaksi, FAQ

---

# Todo — P1 UI/UX Remediation (Audit 6.1/10)

Plan: `tasks/plan.md` — bagian **P1 UI/UX Remediation**.
Status: rencana disetujui, implementasi belum dimulai.

## Phase 1 — Interaction & Accessibility

- [x] Task 1: `AppIconButton` + tombol navigasi/filter (semantics, tooltip, target 48, keyboard)
  - Verify: `test/accessibility_controls_test.dart` (6 test), `test/ui_smoke_test.dart`, `flutter analyze`
- [x] Task 2A: Hati favorit, opsi pembayaran, qty, dan Lihat Semua
  - Verify: `test/selection_controls_test.dart`, `test/favorite_hold_test.dart`, `test/ui_smoke_test.dart`
- [x] Task 2B: Chip kategori Beranda/Jelajahi dan quick filter
  - Verify: `test/selection_controls_test.dart` (7 test), `test/ui_smoke_test.dart`, `flutter analyze`
- [x] Task 2C: Tab tiket, hero banner, judul tiket, dan Unduh PDF
  - Verify: `test/selection_controls_test.dart` (11 test), `test/ui_smoke_test.dart`, `flutter analyze`

### Checkpoint 1
- [x] `flutter analyze` bersih
- [x] Test aksesibilitas + smoke lulus
- [x] Review keyboard Tab/Enter di 390 dan 768 (test otomatis)

## Phase 2 — Checkout & Search

- [x] Task 3: Checkout sticky + layout 768 + validasi/autofill pemesan
  - Verify: `test/checkout_form_test.dart` (8 test), `test/stock_soldout_test.dart`, `test/ui_smoke_test.dart`
- [x] Task 4: Sinkronisasi pencarian + error/empty state Beranda & Jelajahi
  - Verify: `test/search_sync_test.dart` (2 test), `test/home_states_test.dart` (3 test), `test/ui_smoke_test.dart`

### Checkpoint 2
- [x] `flutter analyze` bersih
- [x] Test checkout/search lulus
- [x] Review visual 390/768/1400 (smoke test)

## Phase 3 — Data States, Favorites, Navigation

- [x] Task 5: State tiket/favorit + hapus shelf + konfirmasi/undo Hapus Semua
  - Verify: `test/favorite_hold_test.dart` (2 test), `test/favorite_tab_sync_test.dart` (1 test), `test/data_state_test.dart` (8 test), `test/ui_smoke_test.dart`
- [x] Task 6: Label rail tablet + notifikasi empty state + hapus self check-in
  - Verify: `test/navigation_notifications_test.dart` (3 test), `test/ui_smoke_test.dart`, `test/ticket_watch_test.dart`

### Checkpoint 3
- [x] `flutter analyze` bersih
- [x] Test tiket/favorit/navigasi lulus
- [x] Review manual rail 768, notifikasi, QR attendee (test otomatis)

## Phase 4 — Auth Forms

- [x] Task 7: Validasi/autofill/aksesibilitas Login & Register
  - Verify: `test/auth_form_test.dart` (9 test), `flutter analyze`

### Checkpoint 4
- [x] `flutter analyze` bersih
- [x] Test auth lulus
- [x] Review error inline, autofill, dan target 48 di 390 (test otomatis)

## Phase 5 — Final Verification

- [x] Task 8: Update `DESIGN_SPEC.md`, `LAPORAN_PROGRESS.md`, `tasks/todo.md`
- [x] `flutter analyze` — No issues found
- [x] `flutter test` — 168 test lulus
- [x] `flutter build web --release --dart-define-from-file=supabase.local.json` — sukses
- [x] Catat temuan P2 yang tersisa
- [x] Catat skor audit: 6.1/10 sebelum P1 → 7.8/10 penilaian mandiri setelah P1 (belum audit independen)

---

# Todo — P2 (Fondasi, Konten, Checkout, Deep Link, Share, Notifikasi)

Spec: `docs/P2_CAPABILITY_MAP.md`, `docs/P2_MODULE_SPECS.md`
Plan: `tasks/plan.md` — bagian **P2 Implementation Plan**.
Status: belum dimulai.

## Phase 1 — Core

- [x] Task 1: Lokalisasi `id_ID`, format terpusat, reduced motion, token desain
  - Acceptance: locale aktif; format tetap; durasi nol saat reduced motion; token dipakai
  - Verify: `test/localization_test.dart`, `test/reduced_motion_test.dart`, `test/design_tokens_test.dart`, `flutter analyze`
  - Files: `pubspec.yaml`, `lib/main.dart`, `lib/core/formatters.dart`, `lib/core/motion.dart`, `lib/core/theme.dart`

### Checkpoint 1
- [x] `flutter analyze` bersih
- [x] Test core lulus (15 test)
- [x] Tidak ada regresi format tanggal/rupiah

## Phase 2 — Event Content

- [x] Task 2: Organizer + rating nyata
  - Acceptance: rating/organizer dari model; fallback tanpa migrasi; teks statis lama hilang
  - Verify: `test/event_content_test.dart`, `test/ui_smoke_test.dart`, `flutter analyze`
  - Files: `supabase/p2_event_content.sql`, `lib/models/organizer.dart`, `lib/models/event.dart`, `lib/screens/event/event_detail_screen.dart`

### Checkpoint 2
- [x] Test event content lulus (8 test)
- [x] Smoke 390/768/1400 lulus

## Phase 3 — Checkout Buyer

- [x] Task 3: Persistensi nama/email/WhatsApp pemesan
  - Acceptance: data tersimpan di transaksi; UI mengirim nilai form; RPC baru memuat tiga parameter buyer
  - Verify: `test/checkout_buyer_test.dart`, `test/checkout_form_test.dart`, `test/checkout_rules_test.dart`, `flutter analyze`
  - Files: `supabase/p2_checkout_buyer.sql`, `lib/models/transaction_record.dart`, `lib/services/*`, `lib/providers/ticket_provider.dart`, `lib/screens/checkout/checkout_screen.dart`

### Checkpoint 3
- [x] Test checkout lama dan baru lulus
- [x] Tidak ada pemanggil checkout tanpa buyer di aplikasi

## Phase 4 — Deep Link

- [x] Task 4: Parser/generator tautan + host + konfigurasi platform
  - Acceptance: scheme dan web hash terurai; tautan tertunda dibuka setelah MainNavigation siap
  - Verify: `test/deep_link_test.dart`, `flutter analyze`
  - Files: `lib/core/deep_link.dart`, `lib/providers/deep_link_provider.dart`, `lib/widgets/deep_link_host.dart`, `android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist`

### Checkpoint 4
- [x] Unit parsing lulus (11 test)
- [x] Konfigurasi Android/iOS diterapkan

## Phase 5 — Share

- [x] Task 5: Share sheet + fallback clipboard
  - Acceptance: teks berisi tautan event; kegagalan gateway menyalin ke clipboard
  - Verify: `test/event_share_test.dart`, `flutter analyze`
  - Files: `lib/services/share_service.dart`, `lib/screens/event/event_detail_screen.dart`

### Checkpoint 5
- [x] Test share lulus (3 test)
- [x] Web build sukses
- [ ] Verifikasi share sheet perangkat dicatat pending

## Phase 6 — Notifications Scaffold

- [x] Task 6: Token table, feed in-app, provider, abstraksi push
  - Acceptance: feed tampil; unread badge nyata; mark-read; token no-op tidak error; empty state tetap
  - Verify: `test/notification_feed_test.dart`, `test/navigation_notifications_test.dart`, `flutter analyze`
  - Files: `supabase/p2_notifications.sql`, `lib/models/app_notification.dart`, `lib/providers/notification_provider.dart`, `lib/services/push_messaging_service.dart`, `lib/screens/home/home_screen.dart`

### Checkpoint 6
- [x] Test notifikasi lulus (5 test)
- [x] Push live dinyatakan belum terverifikasi

## Phase 7 - Final Verification

- [ ] Task 7: Dokumentasi + Definition of Done
  - Verify: `flutter analyze`, `flutter test`, `flutter build web --release --dart-define-from-file=supabase.local.json`
- [ ] `flutter analyze` - bersih
- [ ] `flutter test` - seluruh test lulus (259 test)
- [ ] Web build sukses
- [ ] Item belum terverifikasi live dicatat di LAPORAN_PROGRESS.md

## Phase 8 - Organizer Event CRU

- [x] Task 8: Form buat/edit event + upload poster
  - Acceptance: organizer bisa mengubah nama, deskripsi, kategori, tanggal, jam, lokasi, harga, kuota, dan poster; poster diunggah ke Storage dan URL tersimpan di `events.image_url`
  - Verify: `test/event_crud_test.dart`, `test/event_image_service_test.dart`, `test/organizer_event_editor_test.dart`, `flutter analyze`
  - Files: `lib/models/event_draft.dart`, `lib/services/api_service.dart`, `lib/services/supabase_api.dart`, `lib/services/mock_api_service.dart`, `lib/services/image_validation.dart`, `lib/services/event_image_service.dart`, `lib/providers/event_provider.dart`, `lib/screens/organizer/organizer_event_editor_screen.dart`, `lib/screens/organizer/organizer_dashboard_screen.dart`, `supabase/organizer_events.sql`

### Checkpoint 8
- [x] Test CRU event + validasi gambar + editor lulus (28 test)
- [x] Dashboard menampilkan semua event organizer dan tombol Buat Event Baru
- [x] Form 390x844 tidak overflow
- [x] Grant event organizer sudah tercakup `security_hardening.sql` (live per 17 Desember 2026; `organizer_events.sql` tidak perlu dijalankan)
- [ ] Upload poster live diverifikasi di perangkat/browser dengan akun organizer

## Phase 9 - Navigasi Role-Aware Organizer

- [x] Task 9: Dashboard sebagai Beranda organizer + Scan QR besar di tengah navbar
  - Acceptance: organizer hanya melihat Beranda (dashboard), Scan QR, dan Profil; tab pembeli tidak dirender; rail tablet dan sidebar desktop memakai aksi Scan QR menonjol; deep link event diabaikan; profil organizer bebas fitur pembeli; splash/login tidak memuat tiket/favorit organizer
  - Verify: `test/organizer_navigation_test.dart`, `test/profile_screen_test.dart`, `flutter test` (266 lulus), `flutter analyze`, web release build
  - Files: `lib/screens/main_navigation.dart`, `lib/screens/profile/profile_screen.dart`, `lib/screens/organizer/organizer_dashboard_screen.dart`, `lib/screens/splash/splash_screen.dart`, `lib/screens/auth/login_screen.dart`, `test/organizer_navigation_test.dart`, `test/profile_screen_test.dart`

### Checkpoint 9
- [x] Navigasi organizer mobile/tablet/desktop lulus (6 test)
- [x] Profil organizer tidak menampilkan statistik pembeli, Riwayat Transaksi, atau Mode Organizer
- [x] Deep link event dikonsumsi tanpa membuka Detail Event untuk organizer
- [x] `flutter analyze` bersih, 266 test lulus, web release build sukses

---

# Todo — Organizer Completion (Audit Follow-up)

Plan: `tasks/plan.md` — bagian **Organizer Completion**.
Status: implementasi dan verifikasi otomatis selesai. Migrasi SQL dan uji live
masih menunggu tindakan manual.

## Phase A — Correctness Fixes

- [x] Task A1: Dashboard stats loading/error/allEvents
  - Verify: `test/organizer_dashboard_test.dart`, `test/ui_smoke_test.dart --plain-name "OrganizerDashboard"`
- [x] Task A2: Editor `friendlyError`, harga terkunci, validasi kuota >= sold
  - Verify: `test/organizer_event_editor_test.dart`
- [x] Task A3: `EventProvider.allEvents/resetFilters` + reset saat logout/hapus akun
  - Verify: `test/organizer_event_provider_test.dart`, `test/organizer_dashboard_test.dart`

### Checkpoint A
- [x] Test lulus
- [x] `flutter analyze` bersih

## Phase B — Data Layer

- [x] Task B1: `supabase/organizer_reporting.sql`
  - Acceptance: RPC `organizer_transactions()` security definer hanya membaca transaksi event milik `auth.uid()`; index `event_id`; idempotent
- [x] Task B2: `OrganizerTransaction`, `fetchOrganizerTransactions()`, `Ticket.checkedInAt`
  - Verify: `test/organizer_reporting_test.dart`, `test/ticket_watch_test.dart`

### Checkpoint B
- [x] Mock checkout bisa dibaca sebagai transaksi organizer
- [x] `flutter analyze` bersih

## Phase C — Screens

- [x] Task C1: Layar Peserta
  - Verify: `test/organizer_participants_test.dart`
- [x] Task C2: Layar Tiket & Kuota
  - Verify: `test/organizer_tickets_test.dart`
- [x] Task C3: Layar Laporan
  - Verify: `test/organizer_reports_test.dart`
- [x] Task C4: Dashboard menu membuka tiga layar + refresh statistik
  - Verify: `test/organizer_dashboard_test.dart`, `test/organizer_navigation_test.dart`

### Checkpoint C
- [x] 390/768/1400 bebas overflow
- [x] Test navigasi menu lulus
- [x] `flutter analyze` bersih

## Phase D — Verification & Report

- [x] Task D1: `flutter analyze`, `flutter test`, web release build
- [x] Task D2: Koreksi Bab 6 + rebuild DOCX filled/template
- [x] Task D3: Catat instruksi migrasi manual + sisa keterbatasan

### Checkpoint D
- [x] Definition of Done lulus
- [x] Bab 6 akurat
- [x] Migrasi manual tercatat

## Hasil Verifikasi

- `flutter analyze` — No issues found
- `flutter test` — 321 test lulus
- `flutter build web --release --dart-define-from-file=supabase.local.json` — sukses
- `Laporan_Progress_EventKuy_Bab6.docx` — 20 halaman, 15 gambar, 15 caption, 0 placeholder
- `Laporan_Progress_EventKuy_Bab6_TEMPLATE_GAMBAR.docx` — 18 halaman, 15 placeholder
- Kedua DOCX lolos validasi OpenXML dengan 0 error

## Tindakan Manual yang Tersisa

1. `supabase/organizer_reporting.sql` sudah diterapkan di live (17 Desember 2026):
   RPC `organizer_transactions()` aktif dan index `transactions_event_id_idx`
   ada. `supabase/organizer_single_event.sql` juga sudah diterapkan di project
   live (status per 22 Desember 2026): batas satu event per organizer aktif
   (unique index + trigger + grant hapus). Detail di `supabase/RUN_ORDER.md`.
2. Uji live dengan akun organizer: buat/ubah event dan unggah poster, atur kuota,
   buka Peserta/Laporan dengan data nyata, lalu scan QR dari perangkat.
   Semua alur tersebut baru terverifikasi lewat widget test dan mock, belum E2E
   di Supabase/perangkat sungguhan.

---

# Todo — MVVM Formalization (Rencana, Belum Dimulai)

Plan: `tasks/plan.md` — bagian **MVVM Formalization**.
Status: dicatat sebagai rencana; belum ada perubahan kode. Baseline: `flutter analyze`
bersih, 321 test lulus, web release build sukses.

## Keputusan Arsitektur

- ViewModel tetap memakai `ChangeNotifier` + `provider`; tidak ganti framework.
- Folder `lib/providers/` dipertahankan. `Provider` adalah mekanisme, `ViewModel`
  adalah peran. Rename global tidak termasuk scope karena hanya kosmetik.
- ViewModel layar didaftarkan di level rute (`ChangeNotifierProvider`), bukan di
  `MultiProvider` global.
- State UI murni (obscure password, index carousel, tab) tetap di widget.
- Tidak migrasi ke Clean Architecture, DDD, atau BLoC dalam pekerjaan ini.

## Phase 0 — Baseline & Konvensi

- [ ] Task 0.1: Tulis konvensi MVVM di `docs/MVVM_CONVENTION.md`
  - Acceptance: aturan View/ViewModel/Model, batas state yang boleh di widget,
    contoh before/after, dan daftar layar yang belum patuh
  - Verify: review dokumen; tidak ada perubahan kode
  - Files: `docs/MVVM_CONVENTION.md`, `tasks/plan.md`
  - Scope: XS
- [ ] Task 0.2: Baseline verifikasi sebelum refactor
  - Acceptance: analyze bersih, seluruh test lulus, web release build sukses
  - Verify: `flutter analyze`, `flutter test`,
    `flutter build web --release --dart-define-from-file=supabase.local.json`
  - Files: tidak ada
  - Scope: XS

### Checkpoint 0
- [ ] Baseline hijau
- [ ] Konvensi disetujui user

## Phase 1 — Organizer (celah utama)

- [ ] Task 1.1: `ParticipantsViewModel`
  - Acceptance: layar tidak lagi membuat `SupabaseApi`; VM menangani
    load/error/query/filter event; injeksi `EventKuyApi` tetap; perilaku UI sama
  - Verify: `flutter test test/organizer_participants_test.dart`,
    `flutter test test/participants_view_model_test.dart`, `flutter analyze`
  - Files: `lib/providers/organizer/participants_view_model.dart`,
    `lib/screens/organizer/organizer_participants_screen.dart`,
    `test/organizer_participants_test.dart`,
    `test/participants_view_model_test.dart`
  - Scope: S

- [ ] Task 1.2: `ReportsViewModel`
  - Acceptance: ringkasan dan rincian per event dipindah ke VM; loading/error/
    empty/pull-to-refresh ditangani VM; layar tidak lagi membuat `SupabaseApi`
  - Verify: `flutter test test/organizer_reports_test.dart`,
    `flutter test test/reports_view_model_test.dart`, `flutter analyze`
  - Files: `lib/providers/organizer/reports_view_model.dart`,
    `lib/screens/organizer/organizer_reports_screen.dart`,
    `test/organizer_reports_test.dart`, `test/reports_view_model_test.dart`
  - Scope: S

- [ ] Task 1.3: `TransactionHistoryViewModel`
  - Acceptance: layar tidak lagi mengimpor `supabase_api.dart`; fetch/loading/
    error di VM; test lama tetap lulus
  - Verify: `flutter test test/transaction_history_test.dart`,
    `flutter test test/transaction_history_view_model_test.dart`,
    `flutter analyze`
  - Files: `lib/providers/transaction_history_view_model.dart`,
    `lib/screens/profile/transaction_history_screen.dart`,
    `test/transaction_history_test.dart`,
    `test/transaction_history_view_model_test.dart`
  - Scope: S

- [ ] Task 1.4: `EventEditorViewModel`
  - Acceptance: state form, validasi, dan orchestrasi simpan pindah ke VM;
    pemilihan gambar tetap di View; `EventProvider.saveEvent` tetap dipakai;
    test editor lama lulus
  - Verify: `flutter test test/organizer_event_editor_test.dart`,
    `flutter test test/event_editor_view_model_test.dart`, `flutter analyze`
  - Files: `lib/providers/organizer/event_editor_view_model.dart`,
    `lib/screens/organizer/organizer_event_editor_screen.dart`,
    `test/organizer_event_editor_test.dart`,
    `test/event_editor_view_model_test.dart`
  - Scope: M

### Checkpoint 1
- [ ] Tidak ada `SupabaseApi()` di `lib/screens/organizer/`
- [ ] Test organizer lulus
- [ ] Smoke 390/768/1400 bebas overflow
- [ ] `flutter analyze` bersih

## Phase 2 — Auth & Checkout (Opsional, Risiko Sedang–Tinggi)

- [ ] Task 2.1: `AuthApi` + implementasi Supabase
  - Acceptance: `AuthProvider` bergantung pada `AuthApi`, bukan
    `Supabase.instance.client`; implementasi produksi dan mock tersedia;
    test auth lulus
  - Verify: `flutter test test/auth_form_test.dart`,
    `flutter test test/auth_api_test.dart`, `flutter analyze`
  - Files: `lib/services/auth_api.dart`, `lib/services/supabase_auth_api.dart`,
    `lib/providers/auth_provider.dart`, `lib/main.dart`,
    `test/auth_api_test.dart`, `test/auth_form_test.dart`
  - Scope: M

- [ ] Task 2.2: `LoginViewModel` + `RegisterViewModel`
  - Acceptance: loading/error/validasi form pindah ke VM; state obscure password
    tetap di widget; test form auth lulus
  - Verify: `flutter test test/auth_form_test.dart`, `flutter analyze`
  - Files: `lib/providers/login_view_model.dart`,
    `lib/providers/register_view_model.dart`, `lib/screens/auth/login_screen.dart`,
    `lib/screens/auth/register_screen.dart`, `test/auth_form_test.dart`
  - Scope: M

- [ ] Task 2.3: `CheckoutViewModel` — form, qty, voucher
  - Acceptance: qty, metode, data pemesan, validasi, dan error form di VM;
    layar hanya merender; test checkout form/buyer/rules lulus
  - Verify: `flutter test test/checkout_form_test.dart`,
    `flutter test test/checkout_buyer_test.dart`,
    `flutter test test/checkout_rules_test.dart`, `flutter analyze`
  - Files: `lib/providers/checkout_view_model.dart`,
    `lib/screens/checkout/checkout_screen.dart`, `test/checkout_form_test.dart`,
    `test/checkout_buyer_test.dart`, `test/checkout_rules_test.dart`
  - Scope: M

- [ ] Task 2.4: `CheckoutViewModel` — proses bayar & navigasi
  - Acceptance: status processing, simulasi pembayaran, error, dan hasil
    checkout di VM; layar tidak memegang logika transaksi
  - Verify: `flutter test test/checkout_form_test.dart`,
    `flutter test test/stock_soldout_test.dart`, `flutter analyze`
  - Files: `lib/providers/checkout_view_model.dart`,
    `lib/screens/checkout/checkout_screen.dart`, `test/checkout_form_test.dart`,
    `test/stock_soldout_test.dart`
  - Scope: M
  - Catatan: dipisah dari 2.3 agar tiap task ≤5 file dan bisa diverifikasi sendiri.

### Checkpoint 2
- [ ] Test auth + checkout lulus
- [ ] Tidak ada `Supabase.instance` di provider selain implementasi `AuthApi`
- [ ] `flutter analyze` bersih

## Phase 3 — Verifikasi & Dokumentasi

- [ ] Task 3.1: Perbarui dokumentasi arsitektur
  - Acceptance: `README.md`/`LAPORAN_PROGRESS.md` menyebut MVVM berbasis
    Provider, ViewModel per layar, dan batasannya; tidak mengklaim Clean
    Architecture/DDD
  - Verify: review teks; konsisten dengan kode
  - Files: `README.md`, `LAPORAN_PROGRESS.md`, `docs/MVVM_CONVENTION.md`
  - Scope: S

- [ ] Task 3.2: Definition of Done penuh
  - Acceptance: analyze bersih, seluruh test lulus, web release build sukses
  - Verify: tiga perintah DoD
  - Files: tidak ada
  - Scope: XS

- [ ] Task 3.3: Regression manual
  - Acceptance: alur organizer, auth, checkout, riwayat transaksi, dan scan QR
    diuji di perangkat/browser; temuan dicatat
  - Verify: checklist manual; catat yang belum terverifikasi
  - Files: `tasks/todo.md`
  - Scope: S

### Checkpoint 3
- [ ] Definition of Done lulus
- [ ] Dokumentasi akurat
- [ ] Sisa keterbatasan dicatat

## Yang Sengaja Tidak Dikerjakan

- Rename `lib/providers/` menjadi `lib/viewmodels/` dan rename 6 class lama.
  Alasan: kosmetik, menyentuh banyak import, dan tidak menambah testability.
- Migrasi ke Clean Architecture/DDD/BLoC.
- Memindahkan seluruh `setState`; state UI murni tetap di widget.
- Perubahan backend/SQL; pekerjaan ini hanya di lapisan Flutter.

---

# Todo: Batas Satu Event per Organizer

Spec: `SPEC-organizer-single-event.md` · Plan: bagian "Plan: Batas Satu Event per Organizer" di `tasks/plan.md`.

## Task S0 — Kontrak & Aturan Bersama
- [x] Task S0.1: `lib/core/organizer_rules.dart` — konstanta batas + pesan error
  - Acceptance: `maxEventsPerOrganizer = 1`, `organizerEventLimitMessage` dipakai UI/mock/errors
  - Verify: `flutter test test/organizer_single_event_test.dart`
  - Scope: S
- [x] Task S0.2: `lib/core/errors.dart` — map `23505` constraint `events_one_per_organizer_idx`
  - Acceptance: pesan batas tampil, bukan "Data sudah ada."
  - Verify: unit test `friendlyError`
  - Scope: S

### Checkpoint S0
- [x] Konstanta + mapping error lulus unit test

## Task S1 — Data Layer & Provider
- [x] Task S1.1: `EventKuyApi.deleteEvent` di `lib/services/api_service.dart`
- [x] Task S1.2: `MockApiService` — limit create + `deleteEvent` (tolak event bertiket)
- [x] Task S1.3: `SupabaseApi.deleteEvent` — delete + select, 0 baris = not found
- [x] Task S1.4: `EventProvider` — `ownedEventCount`, `canCreateEvent`, `deleteEvent`
  - Acceptance: organizer 1 event tidak bisa create; update/baca tetap; hapus membebaskan slot; event bertiket tidak bisa dihapus
  - Verify: `flutter test test/organizer_single_event_test.dart test/event_crud_test.dart`
  - Scope: M

### Checkpoint S1
- [x] Test mock/provider hijau, test CRUD lama tetap lulus

## Task S2 — UI Dashboard & Editor
- [x] Task S2.1: Dashboard — sembunyikan tombol buat saat batas tercapai, label "Maksimal 1 event", guard `_openEditor`, snackbar "Event berhasil dihapus."
- [x] Task S2.2: Editor — guard simpan mode buat, ikon hapus AppBar + dialog konfirmasi, hasil pop `false`/`true`
  - Acceptance: widget test dashboard & editor lulus; event bertiket menampilkan pesan gagal
  - Verify: `flutter test test/organizer_single_event_test.dart test/organizer_event_editor_test.dart test/organizer_dashboard_test.dart`
  - Scope: M

### Checkpoint S2
- [x] Widget test dashboard/editor hijau tanpa overflow

## Task S3 — Database, Dokumentasi & Verifikasi
- [x] Task S3.1: `supabase/organizer_single_event.sql` (index unik parsial, grant delete, guard insert)
- [x] Task S3.2: Update `supabase/RUN_ORDER.md`, `README.md`, `LAUNCH_CHECKLIST.md`, catatan usang todo
- [x] Task S3.3: `flutter analyze` bersih + `flutter test` penuh lulus (340 test per 22 Desember 2026)
- [x] Task S3.4: User menjalankan SQL di Supabase SQL Editor — `organizer_single_event.sql` sudah diterapkan di project live (22 Desember 2026); daftar verifikasi read-only ada di `supabase/RUN_ORDER.md`

### Checkpoint S3
- [x] Definition of Done kode lulus
- [x] Dokumentasi akurat
- [x] Status migrasi live dicatat (sudah diterapkan 22 Desember 2026)

## Definition of Done Fitur
- [x] Organizer dengan >=1 event tidak bisa membuat event baru dari UI, provider, dan lapisan database (migrasi sudah diterapkan di live 22 Desember 2026)
- [x] Baca & ubah event tetap berjalan
- [x] Hapus event tanpa tiket berhasil; event bertiket tetap diblokir
- [x] Setelah hapus, organizer bisa membuat event lagi
- [x] `flutter analyze` bersih dan seluruh `flutter test` lulus (340 test per 22 Desember 2026)
- [x] Tidak ada file sensitif (`supabase.local.json`, `supabase.release.json`) ikut berubah
