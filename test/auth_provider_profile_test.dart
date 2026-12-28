import 'package:flutter_test/flutter_test.dart';

import 'package:eventkuy/providers/auth_provider.dart';

void main() {
  test(
    'updateProfile menolak nomor HP tidak valid tanpa memanggil Supabase',
    () async {
      final auth = AuthProvider();
      addTearDown(auth.dispose);

      final error = await auth.updateProfile(name: 'Siti Rahma', phone: '0812');

      expect(error, 'Nomor HP tidak valid.');
    },
  );

  test('updateProfile menolak nama kosong sebelum validasi nomor HP', () async {
    final auth = AuthProvider();
    addTearDown(auth.dispose);

    final error = await auth.updateProfile(name: ' ', phone: '0812');

    expect(error, 'Nama minimal 2 karakter.');
  });
}
