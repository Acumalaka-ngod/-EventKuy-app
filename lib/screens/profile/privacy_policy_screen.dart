import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/theme.dart';

/// Halaman kebijakan privasi di dalam aplikasi.
///
/// Isinya sengaja berupa ringkasan: dokumen resmi dan paling baru tetap versi
/// web di [AppConfig.privacyPolicyUrl], yang juga ditautkan di listing Play
/// Store. Dengan begitu teks di aplikasi tidak pernah tertinggal dari versi
/// web karena hanya ada satu sumber kebenaran.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  Future<void> _openFullPolicy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final opened = await launchUrl(
        Uri.parse(AppConfig.privacyPolicyUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!opened) {
        throw Exception('peramban tidak tersedia');
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak dapat membuka kebijakan privasi. Periksa koneksi internet.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.canvas,
      appBar: AppBar(
        backgroundColor: AppTheme.canvas,
        foregroundColor: AppTheme.ink,
        title: const Text('Kebijakan Privasi'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                const Text(
                  'Kebijakan Privasi EventKuy',
                  style: TextStyle(
                    fontFamily: AppTheme.headingFont,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Terakhir diperbarui: 18 Desember 2026 · Berlaku untuk '
                  'aplikasi Android EventKuy (com.eventkuy.app)',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 20),
                _Section(
                  title: 'Data yang kami kumpulkan',
                  body:
                      'Nama, email, nomor telepon, foto profil (opsional), '
                      'riwayat pembelian tiket, token perangkat untuk '
                      'notifikasi, serta laporan crash dan diagnostik '
                      'perangkat (model, versi Android, versi aplikasi) saat '
                      'terjadi error. Data diambil dari yang kamu isi saat '
                      'mendaftar, membeli tiket, mengedit profil, atau dari '
                      'laporan error otomatis.',
                ),
                _Section(
                  title: 'Cara kami menyimpan data',
                  body:
                      'Data disimpan di Supabase (PostgreSQL) dengan Row Level '
                      'Security sehingga hanya kamu yang dapat mengakses data '
                      'milikmu. Seluruh lalu lintas data memakai HTTPS/TLS.',
                ),
                _Section(
                  title: 'Berbagi data',
                  body:
                      'Kami tidak menjual data pribadi ke pihak ketiga. '
                      'Supabase, Firebase Cloud Messaging, dan Firebase '
                      'Crashlytics hanya memproses data sebagai penyedia '
                      'layanan atas nama EventKuy.',
                ),
                _Section(
                  title: 'Usia pengguna',
                  body:
                      'EventKuy ditujukan untuk pengguna berusia 17 tahun ke '
                      'atas. Kami tidak dengan sengaja mengumpulkan data dari '
                      'anak di bawah 17 tahun.',
                ),
                _Section(
                  title: 'Hak kamu',
                  body:
                      'Kamu dapat menghapus akun beserta seluruh data terkait '
                      'kapan saja melalui menu "Hapus Akun" di halaman Profil. '
                      'Permintaan juga dapat dikirim lewat formulir web yang '
                      'tercantum pada kebijakan versi lengkap.',
                ),
                _Section(
                  title: 'Kontak',
                  body:
                      'Pertanyaan tentang data pribadi dapat dikirim ke '
                      '${AppConfig.supportEmail}.',
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => _openFullPolicy(context),
                  icon: const Icon(Icons.open_in_new_rounded, size: 20),
                  label: const Text('Buka kebijakan privasi lengkap'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Versi lengkap memuat rincian dasar hukum, masa penyimpanan, '
                  'dan formulir permintaan penghapusan data.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: AppTheme.ink,
            ),
          ),
        ],
      ),
    );
  }
}
