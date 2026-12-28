import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/reset_password_screen.dart';

/// Mengarahkan pengguna ke [ResetPasswordScreen] saat tautan email Supabase
/// menghasilkan sesi recovery — baik saat aplikasi baru dibuka maupun saat
/// aplikasi sudah berjalan.
class PasswordRecoveryHost extends StatefulWidget {
  const PasswordRecoveryHost({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<PasswordRecoveryHost> createState() => _PasswordRecoveryHostState();
}

class _PasswordRecoveryHostState extends State<PasswordRecoveryHost> {
  AuthProvider? _auth;
  bool _navigated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = context.read<AuthProvider>();
    if (!identical(auth, _auth)) {
      _auth?.removeListener(_onAuthChanged);
      _auth = auth;
      auth.addListener(_onAuthChanged);
      _onAuthChanged();
    }
  }

  @override
  void dispose() {
    _auth?.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    final active = _auth?.isPasswordRecovery == true;
    if (!active) {
      _navigated = false;
      return;
    }
    if (_navigated) return;
    _navigated = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_auth?.isPasswordRecovery != true) {
        _navigated = false;
        return;
      }
      final navigator = widget.navigatorKey.currentState;
      if (navigator == null) {
        _navigated = false;
        return;
      }
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ResetPasswordScreen()),
        (route) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
