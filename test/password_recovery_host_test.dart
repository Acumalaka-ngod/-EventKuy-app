import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:eventkuy/core/theme.dart';
import 'package:eventkuy/models/user.dart';
import 'package:eventkuy/providers/auth_provider.dart';
import 'package:eventkuy/widgets/password_recovery_host.dart';

const _regular = AppUser(
  id: 'u-regular',
  name: 'Siti Rahma',
  email: 'siti@example.com',
);

class _ToggleRecoveryAuth extends AuthProvider {
  bool active = false;
  AppUser? recovery;

  @override
  bool get isPasswordRecovery => active;

  @override
  AppUser? get recoveryUser => recovery;

  void startRecovery(AppUser user) {
    active = true;
    recovery = user;
    notifyListeners();
  }

  @override
  Future<String?> completePasswordReset(String newPassword) async => null;

  @override
  Future<void> cancelPasswordRecovery() async {
    active = false;
    recovery = null;
    notifyListeners();
  }
}

Widget _app({
  required GlobalKey<NavigatorState> navigatorKey,
  required AuthProvider auth,
}) {
  return ChangeNotifierProvider<AuthProvider>.value(
    value: auth,
    child: PasswordRecoveryHost(
      navigatorKey: navigatorKey,
      child: MaterialApp(
        navigatorKey: navigatorKey,
        theme: AppTheme.light(),
        home: const Scaffold(body: Center(child: Text('Halaman Utama'))),
      ),
    ),
  );
}

void main() {
  testWidgets('tautan recovery saat aplikasi berjalan membuka reset password', (
    tester,
  ) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    final auth = _ToggleRecoveryAuth();
    await tester.pumpWidget(_app(navigatorKey: navigatorKey, auth: auth));
    await tester.pump();

    expect(find.text('Halaman Utama'), findsOneWidget);

    auth.startRecovery(_regular);
    await tester.pumpAndSettle();

    expect(find.text('Buat Password Baru'), findsOneWidget);
    expect(find.text('Halaman Utama'), findsNothing);
  });

  testWidgets('cold start dengan sesi recovery langsung membuka reset', (
    tester,
  ) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    final auth = _ToggleRecoveryAuth()
      ..active = true
      ..recovery = _regular;
    await tester.pumpWidget(_app(navigatorKey: navigatorKey, auth: auth));
    await tester.pumpAndSettle();

    expect(find.text('Buat Password Baru'), findsOneWidget);
    expect(find.text('Halaman Utama'), findsNothing);
  });
}
