import 'package:flutter_test/flutter_test.dart';

import 'package:eventkuy/core/phone.dart';

void main() {
  group('normalizePhone', () {
    test('menghapus spasi dan pemisah umum', () {
      expect(normalizePhone(' +62 (812) 3456-7890 '), '+6281234567890');
      expect(normalizePhone('0812.3456.7890'), '081234567890');
      expect(normalizePhone(null), '');
    });
  });

  group('validatePhone', () {
    test('kosong wajib ditolak secara default', () {
      expect(validatePhone(''), 'Nomor HP wajib diisi.');
      expect(validatePhone('   '), 'Nomor HP wajib diisi.');
    });

    test('kosong diterima saat allowEmpty', () {
      expect(validatePhone('', allowEmpty: true), isNull);
      expect(validatePhone('0812-3456-7890', allowEmpty: true), isNull);
    });

    test('menerima format 08 dan +62', () {
      expect(validatePhone('081234567890'), isNull);
      expect(validatePhone('+6281234567890'), isNull);
      expect(validatePhone('0812 3456 7890'), isNull);
    });

    test('menolak format tidak valid', () {
      expect(validatePhone('0812'), 'Nomor HP tidak valid.');
      expect(validatePhone('+62abc12345678'), 'Nomor HP tidak valid.');
      expect(validatePhone('0812345678901234567'), 'Nomor HP tidak valid.');
    });
  });
}
