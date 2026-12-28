import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:eventkuy/core/password_reset.dart';
import 'package:eventkuy/core/theme.dart';
import 'package:eventkuy/models/user.dart';
import 'package:eventkuy/providers/auth_provider.dart';
import 'package:eventkuy/screens/auth/reset_password_screen.dart';

const _regular = AppUser(
  id: 'u-regular',
  name: 'Siti Rahma',
  email: 'siti@example.com',
);

const _organizer = AppUser(
  id: 'u-organizer',
  name: 'Organizer Demo',
  email: 'organizer@example.com',
  role: 'organizer',
);

class _FakeRecoveryAuth extends AuthProvider {
  _FakeRecoveryAuth({this.fakeUser, this.active = true});

  AppUser? fakeUser;
  bool active;
  String? result;
  int completeCalls = 0;
  int cancelCalls = 0;
  String? submittedPassword;

  @override
  bool get isPasswordRecovery => active;

  @override
  AppUser? get recoveryUser => fakeUser;

  @override
  Future<String?> completePasswordReset(String newPassword) async {
    completeCalls += 1;
    submittedPassword = newPassword;
    if (result == null) {
      active = false;
      fakeUser = null;
      notifyListeners();
    }
    return result;
  }

  @override
  Future<void> cancelPasswordRecovery() async {
    cancelCalls += 1;
    active = false;
    fakeUser = null;
    notifyListeners();
  }
}

Widget _app(AuthProvider auth) {
  return ChangeNotifierProvider<AuthProvider>.value(
    value: auth,
    child: MaterialApp(
      theme: AppTheme.light(),
      home: const ResetPasswordScreen(),
    ),
  );
}

Future<void> _pump(WidgetTester tester, AuthProvider auth) async {
  tester.view.physicalSize = const Size(390, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(_app(auth));
  await tester.pump();
}

Future<void> _fill(
  WidgetTester tester, {
  String next = '',
  String confirm = '',
}) async {
  await tester.enterText(
    find.byKey(const ValueKey('reset-new-password')),
    next,
  );
  await tester.enterText(
    find.byKey(const ValueKey('reset-confirm-password')),
    confirm,
  );
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('reset-password-submit')));
  await tester.pump();
}

void main() {
  testWidgets('pengguna biasa melihat form password baru', (tester) async {
    final auth = _FakeRecoveryAuth(fakeUser: _regular);
    await _pump(tester, auth);

    expect(find.text('Buat Password Baru'), findsOneWidget);
    expect(find.byKey(const ValueKey('reset-new-password')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('reset-confirm-password')),
      findsOneWidget,
    );
    expect(find.text(organizerPasswordLockedMessage), findsNothing);
  });

  testWidgets('saat sesi recovery dimuat tampil status memuat', (tester) async {
    final auth = _FakeRecoveryAuth();
    await _pump(tester, auth);

    expect(find.text('Menyiapkan reset password...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('password lemah dan konfirmasi tidak cocok ditolak inline', (
    tester,
  ) async {
    final auth = _FakeRecoveryAuth(fakeUser: _regular);
    await _pump(tester, auth);

    await _fill(tester, next: 'pendek', confirm: 'pendek');
    await _submit(tester);
    expect(find.text('Password baru minimal 8 karakter.'), findsOneWidget);

    await _fill(tester, next: 'password1!', confirm: 'password1!');
    await _submit(tester);
    expect(
      find.text('Password baru harus mengandung huruf besar.'),
      findsOneWidget,
    );

    await _fill(tester, next: 'Password1', confirm: 'Password1');
    await _submit(tester);
    expect(
      find.text('Password baru harus mengandung karakter spesial.'),
      findsOneWidget,
    );

    await _fill(tester, next: 'PasswordBaru1!', confirm: 'PasswordLain1!');
    await _submit(tester);
    expect(find.text('Konfirmasi password tidak cocok.'), findsOneWidget);
    expect(auth.completeCalls, 0);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('sukses mengirim password baru lalu kembali ke login', (
    tester,
  ) async {
    final auth = _FakeRecoveryAuth(fakeUser: _regular);
    await _pump(tester, auth);

    await _fill(tester, next: 'PasswordBaru1!', confirm: 'PasswordBaru1!');
    await _submit(tester);
    await tester.pumpAndSettle();

    expect(auth.completeCalls, 1);
    expect(auth.submittedPassword, 'PasswordBaru1!');
    expect(
      find.text(
        'Password berhasil direset. Silakan masuk dengan password baru.',
      ),
      findsOneWidget,
    );
    expect(find.text('Selamat Datang Kembali'), findsOneWidget);
  });

  testWidgets('error server tampil inline dan form tidak dikosongkan', (
    tester,
  ) async {
    final auth = _FakeRecoveryAuth(fakeUser: _regular)
      ..result = 'Password baru harus berbeda dari password lama.';
    await _pump(tester, auth);

    await _fill(tester, next: 'PasswordBaru1!', confirm: 'PasswordBaru1!');
    await _submit(tester);
    await tester.pump();

    expect(
      find.text('Password baru harus berbeda dari password lama.'),
      findsOneWidget,
    );
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('reset-new-password')),
    );
    expect(field.controller?.text, 'PasswordBaru1!');
    expect(find.text('Selamat Datang Kembali'), findsNothing);
  });

  testWidgets('organizer diblokir dan bisa kembali ke login', (tester) async {
    final auth = _FakeRecoveryAuth(fakeUser: _organizer);
    await _pump(tester, auth);

    expect(find.text(organizerPasswordLockedMessage), findsOneWidget);
    expect(find.byKey(const ValueKey('reset-new-password')), findsNothing);
    expect(find.byKey(const ValueKey('reset-password-submit')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('reset-password-blocked-back')));
    await tester.pumpAndSettle();

    expect(auth.cancelCalls, 1);
    expect(find.text('Selamat Datang Kembali'), findsOneWidget);
  });

  testWidgets('sesi recovery yang sudah berakhir menampilkan pesan', (
    tester,
  ) async {
    final auth = _FakeRecoveryAuth(active: false);
    await _pump(tester, auth);

    expect(find.text('Sesi reset password sudah berakhir.'), findsOneWidget);
    expect(find.byKey(const ValueKey('reset-new-password')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('reset-password-expired-back')));
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang Kembali'), findsOneWidget);
  });
}
