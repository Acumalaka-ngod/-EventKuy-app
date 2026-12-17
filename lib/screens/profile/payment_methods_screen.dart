import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Halaman Metode Pembayaran Tersimpan di halaman Profil.
/// Menampilkan daftar metode pembayaran yang tersimpan/tersedia
/// dan opsi mengelolanya.
class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.canvas,
        foregroundColor: AppTheme.ink,
        title: const Text('Metode Pembayaran Tersimpan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Kembali',
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Metode yang tersedia',
              style: TextStyle(
                fontFamily: AppTheme.headingFont,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(height: 24),
            _buildPaymentOption(
              'GoPay',
              'Bebas biaya admin & konfirmasi instan',
              Icons.account_balance_wallet_rounded,
              true,
            ),
            const SizedBox(height: 12),
            _buildPaymentOption(
              'BCA Virtual Account',
              'Transfer otomatis via m-Banking atau ATM',
              Icons.account_balance_rounded,
              false,
            ),
            const SizedBox(height: 12),
            _buildPaymentOption(
              'Mandiri Virtual Account',
              'Transfer otomatis via m-Banking atau ATM',
              Icons.account_balance_rounded,
              false,
            ),
            _buildPaymentOption(
              'Kartu Kredit/Debit',
              'Visa, Mastercard, JCB dengan 3D Secure',
              Icons.credit_card_rounded,
              false,
            ),
            const SizedBox(height: 24),
            const Text(
              'Catatan: Metode pembayaran ini digunakan untuk transaksi saat checkout. '
              'Data tidak disimpan permanen di perangkat.',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.muted,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(
    String title,
    String subtitle,
    IconData icon,
    bool isSelected,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppTheme.violet : AppTheme.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.violet, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: AppTheme.headingFont,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: AppTheme.muted),
          ),
        ],
      ),
    );
  }
}
