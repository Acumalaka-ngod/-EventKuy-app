import 'package:flutter_test/flutter_test.dart';

import 'package:eventkuy/core/password_reset.dart';
import 'package:eventkuy/models/user.dart';
import 'package:eventkuy/providers/auth_provider.dart';

const _organizer = AppUser(
  id: 'u-organizer',
  name: 'Organizer Demo',
  email: 'organizer@example.com',
  role: 'organizer',
);

const _admin = AppUser(
  id: 'u-admin',
  name: 'Admin Demo',
  email: 'admin@example.com',
  role: 'admin',
);

const _regular = AppUser(
  id: 'u-regular',
  name: 'Siti Rahma',
  email: 'siti@example.com',
);

void main() {
  group('AuthProvider.changePassword', () {
    test('menolak organizer sebelum menghubungi Supabase', () async {
      final auth = AuthProvider(initialUser: _organizer);

      final error = await auth.changePassword(
        currentPassword: 'PasswordLama1!',
        newPassword: 'PasswordBaru1!',
      );

      expect(error, organizerPasswordLockedMessage);
    });

    test('menolak admin sebelum menghubungi Supabase', () async {
      final auth = AuthProvider(initialUser: _admin);

      final error = await auth.changePassword(
        currentPassword: 'PasswordLama1!',
        newPassword: 'PasswordBaru1!',
      );

      expect(error, organizerPasswordLockedMessage);
    });
  });

  group('AuthProvider.completePasswordReset', () {
    test('menolak bila tidak ada sesi recovery aktif', () async {
      final auth = AuthProvider(initialUser: _regular);

      final error = await auth.completePasswordReset('PasswordBaru1!');

      expect(
        error,
        'Tautan reset password tidak valid atau sudah kedaluwarsa.',
      );
    });

    test('awalnya bukan mode recovery', () {
      final auth = AuthProvider(initialUser: _regular);

      expect(auth.isPasswordRecovery, isFalse);
      expect(auth.recoveryUser, isNull);
    });
  });
}
