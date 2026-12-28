import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:eventkuy/core/theme.dart';
import 'package:eventkuy/models/user.dart';
import 'package:eventkuy/providers/auth_provider.dart';
import 'package:eventkuy/screens/profile/settings_screen.dart';

const _regular = AppUser(
  id: 'u1',
  name: 'Siti Rahma',
  email: 'siti@example.com',
);
const _organizer = AppUser(
  id: 'u2',
  name: 'Organizer Demo',
  email: 'organizer@example.com',
  role: 'organizer',
);
const _admin = AppUser(
  id: 'u3',
  name: 'Admin Demo',
  email: 'admin@example.com',
  role: 'admin',
);

Widget _app(AuthProvider auth) {
  return ChangeNotifierProvider<AuthProvider>.value(
    value: auth,
    child: MaterialApp(theme: AppTheme.light(), home: const SettingsScreen()),
  );
}

void main() {
  testWidgets('pengguna biasa melihat menu Ganti Password', (tester) async {
    await tester.pumpWidget(_app(AuthProvider(initialUser: _regular)));
    await tester.pump();

    expect(find.text('Edit Profil'), findsOneWidget);
    expect(find.text('Ganti Password'), findsOneWidget);
  });

  testWidgets('organizer tidak melihat menu Ganti Password', (tester) async {
    await tester.pumpWidget(_app(AuthProvider(initialUser: _organizer)));
    await tester.pump();

    expect(find.text('Edit Profil'), findsOneWidget);
    expect(find.text('Ganti Password'), findsNothing);
    expect(find.text('Pusat Bantuan & FAQ'), findsOneWidget);
    expect(find.text('Tentang Aplikasi'), findsOneWidget);
  });

  testWidgets('admin tidak melihat menu Ganti Password', (tester) async {
    await tester.pumpWidget(_app(AuthProvider(initialUser: _admin)));
    await tester.pump();

    expect(find.text('Ganti Password'), findsNothing);
  });
}
