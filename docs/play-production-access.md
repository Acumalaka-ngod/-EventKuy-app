# Formulir Permohonan Akses Produksi Play Console

Draf jawaban untuk formulir **Mengajukan permohonan akses ke produksi**
(Play Console). Disusun 22 Desember 2026 berdasarkan kondisi aplikasi dan
konfirmasi pemilik akun: closed testing sudah berjalan ≥12 penguji selama
14 hari, masukan tester sudah ditindaklanjuti, target pengguna adalah pembeli
tiket sekaligus organizer.

Setiap kotak teks dibatasi **300 karakter**; semua draf di bawah sudah di
bawah batas tersebut. Ganti placeholder sebelum mengirim.

## Halaman 1 — Tentang pengujian tertutup Anda

**Bagaimana Anda merekrut pengguna untuk pengujian tertutup?** (277 karakter)

```text
Saya merekrut teman, rekan sekelas, dan kenalan lewat grup WhatsApp dan obrolan pribadi. Mereka saya kirim tautan opt-in closed testing Play Console, lalu diminta memasang EventKuy dari Play Store dan mencoba alur utama: daftar, login, cari acara, beli tiket, dan buka e-tiket.
```

**Seberapa mudah Anda merekrut penguji untuk aplikasi Anda?** → **Mudah**

**Jelaskan engagement yang Anda terima dari penguji selama pengujian tertutup**
(250 karakter; isi `[X]` dan `[Y]` dengan angka nyata)

```text
Sebanyak [X] penguji opt-in dan memasang aplikasi dari Play Store. Selama 14 hari mereka aktif mencoba alur utama (daftar, login, cari acara, beli tiket, e-tiket, dan fitur organizer). [Y] penguji mengirim masukan lewat grup WhatsApp dan Google Form.
```

**Ringkasan masukan yang Anda terima dari penguji** (253 karakter)

```text
Masukan dikumpulkan lewat grup WhatsApp dan Google Form. Catatan utama: login Google berhenti tanpa pesan, kartu favorit langsung hilang saat unfavorit, dan stok tiket tidak sesuai data backend. Semua dicatat, diperbaiki, lalu diuji ulang sebelum rilis.
```

## Halaman 2 — Tentang aplikasi Anda

**Siapa target audiens aplikasi Anda?** (238 karakter)

```text
Dua kelompok: mahasiswa dan dewasa muda 18-35 tahun di Indonesia yang mencari dan membeli tiket acara musik, seni, dan komunitas; serta organizer acara kecil-menengah yang menjual tiket, mengatur kuota, dan memantau peserta secara online.
```

**Jelaskan bagaimana aplikasi Anda memberikan nilai kepada pengguna** (272 karakter)

```text
Pengguna dapat menemukan acara, membeli tiket langsung di aplikasi, dan menyimpan e-tiket ber-QR tanpa cetak. Organizer dapat membuat acara, mengatur kuota, memantau peserta, dan melihat laporan penjualan. Pembayaran masih mode simulasi, belum ada dana nyata yang ditarik.
```

**Berapa jumlah penginstalan yang Anda harapkan dari aplikasi Anda di tahun
pertama?** → **0 - 10 ribu**

## Halaman 3 — Kesiapan produksi Anda

**Perubahan apa yang Anda buat pada aplikasi berdasarkan hal yang Anda pelajari
selama pengujian tertutup?** (258 karakter)

```text
Dari masukan penguji kami memperbaiki login Google yang berhenti tanpa pesan, kartu favorit yang langsung hilang saat unfavorit, dan stok tiket yang tidak sesuai data backend. Kami juga menambah Crashlytics dan integration test stress read-only di perangkat.
```

**Bagaimana Anda memutuskan bahwa aplikasi Anda siap untuk diproduksi?**
(294 karakter)

```text
Kami memutuskan siap produksi setelah closed testing 14 hari dengan ≥12 penguji selesai dan masukannya ditindaklanjuti; flutter analyze bersih, 340 uji otomatis lulus, stress test read-only di Android 14 tanpa error; Crashlytics aktif di build release; aturan akses data Supabase terverifikasi.
```

## Perbaikan yang dirujuk

| Perbaikan | Commit | Ringkasan |
|---|---|---|
| Login Google berhenti tanpa pesan | `ae418bf` | Layar login kini menampilkan pesan singkat saat Google Sign-In gagal |
| Kartu favorit langsung hilang | `4090c12` | Melepas hati mengubah status favorit tanpa menghapus kartu seketika |
| Stok tiket tidak sesuai data backend | `5242274` | Stok dan konten event mengikuti data live; checkout me-refresh stok |
| Aplikasi terlihat restart saat perangkat Bluetooth terhubung | `b931590` | Activity tidak dibuat ulang saat keyboard/mouse/gamepad Bluetooth berubah |

## Aturan kejujuran sebelum mengirim

- Isi `[X]` dan `[Y]` dengan angka nyata; `[X]` bisa dicek di Play Console →
  Testing → Closed testing, `[Y]` hitung dari catatan masukan asli.
- Hanya sebut perbaikan yang benar-benar dilaporkan tester. Jika salah satu
  item di atas bukan berasal dari tester, hapus dari kedua jawaban (halaman 1
  ringkasan masukan dan halaman 3 perubahan).
- Jika tester tidak mencoba fitur organizer, hapus bagian "fitur organizer"
  dari jawaban engagement.

## Draf release notes Play Store (347 karakter)

```text
EventKuy 1.0.1 (4) - temukan acara, beli tiket, dan simpan e-tiket ber-QR tanpa cetak. Pembayaran masih dalam mode simulasi: tidak ada dana yang ditarik. Perbaikan: login Google kini memberi pesan saat gagal, kartu favorit tidak langsung hilang saat unfavorit, stok tiket mengikuti data terbaru, dan pemantauan crash untuk rilis yang lebih stabil.
```
