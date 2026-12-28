import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:eventkuy/core/password_reset.dart';

String _token(Map<String, dynamic> payload) {
  final header = base64Url
      .encode(utf8.encode('{"alg":"HS256"}'))
      .replaceAll('=', '');
  final body = base64Url
      .encode(utf8.encode(jsonEncode(payload)))
      .replaceAll('=', '');
  return '$header.$body.signature';
}

void main() {
  group('PasswordResetLink.redirectUri', () {
    test('native memakai custom scheme reset-password', () {
      expect(
        PasswordResetLink.redirectUri(web: false),
        'eventkuy://reset-password',
      );
    });

    test('web membuang query dan fragment, path tetap dipertahankan', () {
      expect(
        PasswordResetLink.redirectUri(
          web: true,
          baseUri: Uri.parse('https://eventkuy.id/app/?code=abc#frag'),
        ),
        'https://eventkuy.id/app/',
      );
    });

    test('web dengan port localhost dipertahankan', () {
      expect(
        PasswordResetLink.redirectUri(
          web: true,
          baseUri: Uri.parse('http://localhost:8080/reset?code=abc'),
        ),
        'http://localhost:8080/reset',
      );
    });

    test('web tanpa path menghasilkan garis miring root', () {
      expect(
        PasswordResetLink.redirectUri(
          web: true,
          baseUri: Uri.parse('https://eventkuy.id'),
        ),
        'https://eventkuy.id/',
      );
    });
  });

  group('PasswordResetLink.isRecoveryToken', () {
    test('true saat amr berisi objek method recovery', () {
      final token = _token({
        'amr': [
          {'method': 'recovery', 'timestamp': 1700000000},
        ],
      });
      expect(PasswordResetLink.isRecoveryToken(token), isTrue);
    });

    test('true saat amr berisi string recovery', () {
      final token = _token({
        'amr': ['recovery'],
      });
      expect(PasswordResetLink.isRecoveryToken(token), isTrue);
    });

    test('false untuk login password biasa', () {
      final token = _token({
        'amr': [
          {'method': 'password', 'timestamp': 1700000000},
        ],
      });
      expect(PasswordResetLink.isRecoveryToken(token), isFalse);
    });

    test('false untuk token null, kosong, atau bukan JWT', () {
      expect(PasswordResetLink.isRecoveryToken(null), isFalse);
      expect(PasswordResetLink.isRecoveryToken(''), isFalse);
      expect(PasswordResetLink.isRecoveryToken('bukan-jwt'), isFalse);
      expect(PasswordResetLink.isRecoveryToken('a.!!!.c'), isFalse);
    });
  });
}
