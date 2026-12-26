# Daftar Gambar Bab 7 — Testing, Optimization, and Deployment

Cara pakai:

1. Buka `Laporan_Progress_EventKuy_Bab7.docx` — kelima gambar sudah tersisip langsung
   di dalam dokumen (tidak perlu menempel ulang).
2. Bila ingin mengganti gambar, pakai file bernomor sama dari folder `contoh_terpasang/`,
   atau taruh tangkapan layar Anda sendiri di folder `gambar_anda/` lalu sisipkan dari sana.
3. Atur gambar ke lebar ± sesuai kolom "Ukuran di dokumen" (jaga rasio, jangan distretch).
   Papan lebar memakai ±5,45 in; tangkapan layar ponsel vertikal memakai ±2,2 in.
4. Caption di bawah setiap gambar sudah ditulis — sesuaikan kalimatnya bila asal gambar
   berubah (emulator / perangkat fisik / render widget).

Versi yang sudah terisi semua gambar: `Laporan_Progress_EventKuy_Bab7.docx`.

| No. | Figure | File di `contoh_terpasang/` | Isi gambar | Jenis / keterangan | Dimensi file (px) | Ukuran di dokumen |
|---|---|---|---|---|---|---|
| 1 | Figure 7.1 | 01_Figure_7.1_dashboard-dan-scan.png | Papan: Dashboard sebelum check-in (Check-in 0) + layar Scan QR dengan kamera aktif dan tombol Masukkan Kode Manual | Tangkapan layar live emulator (data produksi, akun organizer E2E, APK release 1.0.1+4) | 2312 x 2588 | lebar 5,45 in |
| 2 | Figure 7.2 | 02_Figure_7.2_scan-gagal-validasi.png | Papan: (a) kode tidak terdaftar `EVK-SALAH-999` ditolak; (b) tiket event lain `EVK-FDDA98E2FE72` ditolak | Tangkapan layar live emulator (input kode manual) | 2312 x 2588 | lebar 5,45 in |
| 3 | Figure 7.3 | 03_Figure_7.3_checkin-berhasil.png | Dialog "Check-in Berhasil" untuk tiket `EVK-B796EDFC3957` (Sound of Tomorrow) + kartu "tercatat" | Tangkapan layar live emulator (input kode manual) | 1080 x 2400 | lebar 2,2 in |
| 4 | Figure 7.4 | 04_Figure_7.4_checkin-gagal-duplikat.png | Dialog "Check-in Gagal / Tiket sudah pernah check-in"; spinner masih terlihat di belakang dialog | Tangkapan layar live emulator (temuan UX minor) | 1080 x 2400 | lebar 2,2 in |
| 5 | Figure 7.5 | 05_Figure_7.5_dashboard-dan-peserta.png | Papan: Dashboard setelah check-in (Check-in 2) + daftar Peserta (dua Hadir, satu Terdaftar) | Tangkapan layar live emulator (email dan nomor HP disamarkan) | 2312 x 2588 | lebar 5,45 in |

Catatan: nomor urut folder = urutan kemunculan di dokumen (Figure 7.1 sampai Figure 7.5);
tinggi gambar di dokumen mengikuti rasio file (papan ±6,10 in, ponsel ±4,89 in).
Semua gambar diambil dari APK release 1.0.1+4 pada emulator AVD EventKuy7 (Pixel 6, API 34,
layar 1080 x 2400) yang login dengan akun organizer E2E ke Supabase produksi. Kamera emulator
aktif menampilkan pemandangan virtual (virtualscene), tetapi kode tiket dimasukkan lewat tombol
**Masukkan Kode Manual** di layar Scan QR — bukan hasil pemindaian QR dari kamera fisik.
Papan pada Figure 7.1, 7.2, dan 7.5 adalah komposisi dua tangkapan layar emulator, bukan render widget.
