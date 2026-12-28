import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/password_reset.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/form_error_banner.dart';
import 'login_screen.dart';

/// Layar reset password yang dibuka dari tautan email Supabase.
///
/// Hanya untuk akun pengguna biasa. Organizer/admin melihat pesan blokir dan
/// tidak bisa mengisi password baru.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  final _newFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _saving = false;

  String? _newError;
  String? _confirmError;
  String? _formError;

  @override
  void dispose() {
    _newController.dispose();
    _confirmController.dispose();
    _newFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final next = _newController.text;
    final confirm = _confirmController.text;

    String? newError;
    String? confirmError;

    if (next.length < 8) {
      newError = 'Password baru minimal 8 karakter.';
    } else if (!RegExp(r'[A-Z]').hasMatch(next)) {
      newError = 'Password baru harus mengandung huruf besar.';
    } else if (!RegExp(r'[a-z]').hasMatch(next)) {
      newError = 'Password baru harus mengandung huruf kecil.';
    } else if (!RegExp(r'[0-9]').hasMatch(next)) {
      newError = 'Password baru harus mengandung angka.';
    } else if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(next)) {
      newError = 'Password baru harus mengandung karakter spesial.';
    } else if (next != confirm) {
      confirmError = 'Konfirmasi password tidak cocok.';
    }

    if (newError != null || confirmError != null) {
      setState(() {
        _newError = newError;
        _confirmError = confirmError;
        _formError = null;
      });
      if (newError != null) {
        _newFocus.requestFocus();
      } else {
        _confirmFocus.requestFocus();
      }
      return;
    }

    setState(() {
      _newError = null;
      _confirmError = null;
      _formError = null;
      _saving = true;
    });

    final error = await context.read<AuthProvider>().completePasswordReset(
      next,
    );
    if (!mounted) return;

    if (error != null) {
      setState(() {
        _saving = false;
        _formError = error;
      });
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Password berhasil direset. Silakan masuk dengan password baru.',
          ),
          backgroundColor: AppTheme.green,
        ),
      );
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _leave() async {
    await context.read<AuthProvider>().cancelPasswordRecovery();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final recoveryUser = auth.recoveryUser;

    Widget body;
    if (recoveryUser != null && recoveryUser.isOrganizer) {
      body = _statusView(
        icon: Icons.lock_person_rounded,
        title: 'Reset Password Tidak Tersedia',
        message: organizerPasswordLockedMessage,
        actionKey: const ValueKey('reset-password-blocked-back'),
        actionLabel: 'Kembali ke Halaman Masuk',
        onAction: _leave,
      );
    } else if (recoveryUser != null) {
      body = _buildForm(recoveryUser.email);
    } else if (auth.isPasswordRecovery) {
      body = _statusView(
        icon: Icons.lock_clock_rounded,
        title: 'Menyiapkan reset password...',
        message: 'Memeriksa tautan reset password kamu.',
        showProgress: true,
      );
    } else {
      body = _statusView(
        icon: Icons.link_off_rounded,
        title: 'Sesi reset password sudah berakhir.',
        message: 'Minta tautan reset password baru dari halaman masuk.',
        actionKey: const ValueKey('reset-password-expired-back'),
        actionLabel: 'Kembali ke Halaman Masuk',
        onAction: _leave,
      );
    }

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppTheme.canvas,
        appBar: AppBar(title: const Text('Reset Password')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: body,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(String email) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        const SizedBox(height: 8),
        Center(
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.violetSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.lock_reset_rounded,
              color: AppTheme.violet,
              size: 28,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Buat Password Baru', style: AppTheme.h2.copyWith(fontSize: 24)),
        const SizedBox(height: 8),
        Text(
          email.isEmpty
              ? 'Masukkan password baru untuk akunmu.'
              : 'Masukkan password baru untuk akun $email.',
          style: const TextStyle(
            fontSize: 13.5,
            height: 1.6,
            color: AppTheme.muted,
          ),
        ),
        const SizedBox(height: 28),
        _passwordField(
          fieldKey: const ValueKey('reset-new-password'),
          controller: _newController,
          focusNode: _newFocus,
          label: 'Password Baru',
          hint: 'Minimal 8 karakter',
          obscure: _obscureNew,
          errorText: _newError,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          onChanged: (_) {
            if (_newError != null || _formError != null) {
              setState(() {
                _newError = null;
                _formError = null;
              });
            }
          },
          onToggle: () => setState(() => _obscureNew = !_obscureNew),
        ),
        const SizedBox(height: 16),
        _passwordField(
          fieldKey: const ValueKey('reset-confirm-password'),
          controller: _confirmController,
          focusNode: _confirmFocus,
          label: 'Konfirmasi Password Baru',
          hint: 'Ulangi password baru',
          obscure: _obscureConfirm,
          errorText: _confirmError,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          onChanged: (_) {
            if (_confirmError != null || _formError != null) {
              setState(() {
                _confirmError = null;
                _formError = null;
              });
            }
          },
          onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
        ),
        if (_formError != null) ...[
          const SizedBox(height: 16),
          FormErrorBanner(message: _formError!),
        ],
        const SizedBox(height: 28),
        CustomButton(
          key: const ValueKey('reset-password-submit'),
          label: 'Simpan Password Baru',
          icon: Icons.check_rounded,
          loading: _saving,
          onPressed: _saving ? null : _submit,
        ),
        const SizedBox(height: 8),
        TextButton(
          key: const ValueKey('reset-password-cancel'),
          onPressed: _saving ? null : _leave,
          child: const Text('Batalkan'),
        ),
        const SizedBox(height: 8),
        const Text(
          'Setelah password berhasil direset, masuk kembali menggunakan '
          'password baru.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppTheme.muted),
        ),
      ],
    );
  }

  Widget _statusView({
    required IconData icon,
    required String title,
    required String message,
    bool showProgress = false,
    Key? actionKey,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.violetSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: AppTheme.violet, size: 28),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTheme.h2.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13.5,
            height: 1.6,
            color: AppTheme.muted,
          ),
        ),
        if (showProgress) ...[
          const SizedBox(height: 24),
          const Center(child: CircularProgressIndicator()),
        ],
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 28),
          CustomButton(
            key: actionKey,
            label: actionLabel,
            icon: Icons.login_rounded,
            onPressed: onAction,
          ),
        ],
      ],
    );
  }

  Widget _passwordField({
    required Key fieldKey,
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required String hint,
    required bool obscure,
    required String? errorText,
    required TextInputAction textInputAction,
    required Iterable<String> autofillHints,
    required ValueChanged<String> onChanged,
    required VoidCallback onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.ink,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: TextField(
            key: fieldKey,
            controller: controller,
            focusNode: focusNode,
            obscureText: obscure,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            onChanged: onChanged,
            onSubmitted: textInputAction == TextInputAction.done
                ? (_) => _submit()
                : null,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              errorText: errorText,
              suffixIcon: Semantics(
                container: true,
                button: true,
                label: obscure ? 'Lihat password' : 'Sembunyikan password',
                onTap: onToggle,
                child: ExcludeSemantics(
                  child: IconButton(
                    tooltip: obscure
                        ? 'Lihat password'
                        : 'Sembunyikan password',
                    icon: Icon(
                      obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                      color: AppTheme.textFaint,
                    ),
                    padding: EdgeInsets.zero,
                    style: IconButton.styleFrom(fixedSize: const Size(48, 48)),
                    onPressed: onToggle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
