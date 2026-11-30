import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Halaman Syarat & Ketentuan di halaman Profil.
/// Menampilkan syarat penggunaan aplikasi EventKuy.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.canvas,
        foregroundColor: AppTheme.ink,
        title: const Text('Syarat & Ketentuan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Kembali',
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Syarat Penggunaan EventKuy',
                style: TextStyle(
                  fontFamily: AppTheme.headingFont,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.ink,
                ),
              ),
              const SizedBox(height: 24),
              _buildSection('Pendaftaran dan Akun', [
                '1.1 Setiap pengguna wajib memiliki akun Supabase yang valid untuk menggunakan aplikasi EventKuy.',
                '1.2 Pengguna berusia minimum 17 tahun atau memiliki persetujuan orang tua/penjaga.',
                '1.3 Setiap pengguna hanya boleh memiliki satu (1) akun per alamat email.',
                '1.4 EventKuy berhak menghapus akun yang tidak aktif dalam jangka waktu lama setelah pemberitahuan sebelumnya kepada pemilik akun.',
              ]),
              const SizedBox(height: 24),
              _buildSection('Pembelian Tiket', [
                '2.1 Semua pembelian tiket melalui EventKuy memerlukan pembayaran yang valid.',
                '2.2 EventKuy tidak bertanggung jawab atas kegagalan pembayaran yang disebabkan oleh jaringan atau bank.',
                '2.3 Setiap transaksi menyertai biaya layanan Rp 2.500 (kecuali voucher promosi berlaku).',
                '2.4 Tiket yang sudah dibayar tidak dapat dibatalkan atau dikaikan kembali demi tunai.',
              ]),
              const SizedBox(height: 24),
              _buildSection('Voucher dan Promo', [
                '3.1 Kode voucher hanya berlaku untuk pengguna yang belum pernah menggunakan kode tersebut (single-use global).',
                '3.2 Setiap kode voucher memiliki masa berlaku dan kuota yang terbatas.',
                '3.3 Voucher tidak dapat ditukarkan dengan uang tunai atau ditarik tunai.',
                '3.4 EventKuy berhak menolak penggunaan voucher yang mencurigakan atau ilegal.',
              ]),
              const SizedBox(height: 24),
              _buildSection('Check-In dan Tiket', [
                '4.1 Check-in valid hanya melalui scan QR di venue oleh petugas EventKuy.',
                '4.2 Pengguna tidak diperbolehkan membuat atau menggunakan QR kode yang tidak valid.',
                '4.3 Status tiket berubah menjadi "checked_in" hanya setelah verifikasi di venue.',
              ]),
              const SizedBox(height: 24),
              _buildSection('Kebijakan Privasi', [
                '5.1 Data pribadi pengguna disimpan di Supabase PostgreSQL dengan Row Level Security.',
                '5.2 EventKuy tidak menjual data pribadi ke pihak ketiga.',
                '5.3 Pengguna memiliki hak untuk meminta penetapan data atau penghapusan akun melalui menu "Hapus Akun".',
              ]),
              const SizedBox(height: 24),
              _buildSection('Konten User', [
                '6.1 pengguna bertanggung jawab atas konten yang mereka unggah atau bagikan di EventKuy.',
                '6.2 Konten ilegal, penghinaan, atau radical akan segera dihapus dan akun bisa diblokir.',
                '6.3 EventKuy berhak menghapus konten yang melanggar tanpa pemberitahuan sebelumnya.',
              ]),
              const SizedBox(height: 32),
              const Text(
                'Versi 1.0.0 · EventKuy · Terakhir diperbarui: November 2026',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.muted,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<String> points) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: AppTheme.headingFont,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppTheme.ink,
          ),
        ),
        const SizedBox(height: 8),
        ...List.generate(
          points.length,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 2, right: 8),
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: AppTheme.violet,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '•',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    points[index],
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
