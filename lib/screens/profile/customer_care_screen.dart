import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Halaman Customer Care di halaman Profil.
/// Menyediakan kontak dukungan dan bantuan eventkuy.
class CustomerCareScreen extends StatelessWidget {
  const CustomerCareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.canvas,
        foregroundColor: AppTheme.ink,
        title: const Text('Customer Care'),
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
                'Bantuan EventKuy',
                style: TextStyle(
                  fontFamily: AppTheme.headingFont,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.ink,
                ),
              ),
              const SizedBox(height: 24),
              _buildContactCard(
                '📧 Email',
                'support@eventkuy.id',
                'Kirim pertanyaan atau masalah yang Anda hadapi. Kami membalas dalam 24 jam.',
              ),
              const SizedBox(height: 16),
              _buildContactCard(
                '💬 Bantuan Cepat',
                'Center Bantuan di aplikasi',
                'Cari jawaban cepat di center bantuan dengan kategori FAQ, troubleshooting, dan panduan.',
              ),
              const SizedBox(height: 16),
              _buildContactCard(
                '📱 Media Sosial',
                '@eventkuy_id',
                'Ikuti kami di media sosial untuk update terbaru, promosi, dan acara-event terbaru.',
              ),
              const SizedBox(height: 32),
              const Divider(height: 32),
              const Text(
                'Center Bantuan Online',
                style: TextStyle(
                  fontFamily: AppTheme.headingFont,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.ink,
                ),
              ),
              const SizedBox(height: 12),
              _buildFaqItem(
                'Bagaimana cara mengubah password akun?',
                'Masuk ke Settings → Change Password, masukan password lama lalu password baru.',
              ),
              const SizedBox(height: 8),
              _buildFaqItem(
                'Bagaimana cara mengganti avatar?',
                'Di halaman Profil, tap avatar lalu pilih gambar dari galeri atau kamera. Format JPG/PNG max 5MB.',
              ),
              const SizedBox(height: 8),
              _buildFaqItem(
                'Bagaimana cara menghubungi organizer event?',
                'Di halaman Detail Event, tap tombol "Ikuti" atau kirim pesan melalui fitur internal EventKuy.',
              ),
              const SizedBox(height: 8),
              _buildFaqItem(
                'Apa yang terjadi jika event dibatalkan?',
                'Uang akan dikembalikan sepenuhnya ke akun pembayar melalui proses refund otomatis.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard(String title, String contact, String description) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            contact,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.violet,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.muted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.muted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}