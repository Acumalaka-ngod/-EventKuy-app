import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';

/// Halaman Daftar Voucher/Promo Aktif.
/// Menampilkan voucher yang bisa disalin dan dipakai saat checkout.
class PromoScreen extends StatelessWidget {
  const PromoScreen({super.key});

  static const _vouchers = <_VoucherData>[
    _VoucherData(
      code: 'EVENTKUY',
      discount: 25000,
      description: 'Diskon khusus untuk pengguna baru',
    ),
    _VoucherData(
      code: 'DISKON10',
      discount: 25000,
      description: 'Diskon untuk semua event',
    ),
  ];

  Future<void> _copyCode(BuildContext context, String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Kode "$code" disalin ke clipboard'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.violet,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.canvas,
        foregroundColor: AppTheme.ink,
        title: const Text('Voucher & Promo'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Voucher Tersedia',
            style: TextStyle(
              fontFamily: AppTheme.headingFont,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 24),
          for (final voucher in _vouchers) ...[
            _VoucherCard(
              voucher: voucher,
              onCopy: () => _copyCode(context, voucher.code),
            ),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 8),
          const Text(
            'Catatan: voucher bersifat single-use global. Setiap kode hanya '
            'bisa dipakai satu kali oleh satu pengguna.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppTheme.muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _VoucherData {
  const _VoucherData({
    required this.code,
    required this.discount,
    required this.description,
  });

  final String code;
  final int discount;
  final String description;
}

class _VoucherCard extends StatelessWidget {
  const _VoucherCard({required this.voucher, required this.onCopy});

  final _VoucherData voucher;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  voucher.code,
                  style: const TextStyle(
                    fontFamily: AppTheme.headingFont,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.ink,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.violetSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  formatRp(voucher.discount),
                  style: const TextStyle(
                    fontFamily: AppTheme.headingFont,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.violet,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            voucher.description,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.muted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.lock_clock_rounded,
                size: 18,
                color: AppTheme.muted,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Single-use global',
                  style: TextStyle(fontSize: 11, color: AppTheme.muted),
                ),
              ),
              TextButton.icon(
                onPressed: onCopy,
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Salin'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
