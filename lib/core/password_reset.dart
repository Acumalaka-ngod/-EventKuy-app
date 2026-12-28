import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Pesan bersama saat akun organizer/admin mencoba mengubah atau mereset
/// password. Dipakai oleh provider, layar, dan pemetaan error server.
const String organizerPasswordLockedMessage =
    'Akun organizer/admin tidak dapat mengubah atau mereset password melalui '
    'aplikasi. Hubungi pengelola EventKuy.';

/// Tujuan redirect email reset password Supabase dan helper sesi recovery.
///
/// - Native: custom scheme `eventkuy://reset-password` (terdaftar di
///   AndroidManifest dan Info.plist).
/// - Web: origin + path aplikasi saat ini, tanpa query/fragment.
class PasswordResetLink {
  const PasswordResetLink._();

  static const String scheme = 'eventkuy';
  static const String host = 'reset-password';
  static const String customUri = '$scheme://$host';

  static String redirectUri({bool web = kIsWeb, Uri? baseUri}) {
    if (!web) return customUri;
    final uri = baseUri ?? Uri.base;
    final path = uri.path.isEmpty ? '/' : uri.path;
    return '${uri.origin}$path';
  }

  /// Deteksi apakah access token lahir dari alur recovery (`amr` berisi
  /// `recovery`). Dipakai saat halaman web/mobile dimuat ulang dengan sesi
  /// recovery yang sudah tersimpan sebelum listener auth sempat terpasang.
  static bool isRecoveryToken(String? accessToken) {
    if (accessToken == null || accessToken.isEmpty) return false;
    try {
      final parts = accessToken.split('.');
      if (parts.length < 2) return false;
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final decoded = jsonDecode(payload);
      if (decoded is! Map) return false;
      final amr = decoded['amr'];
      if (amr is! List) return false;
      for (final entry in amr) {
        if (entry == 'recovery') return true;
        if (entry is Map && entry['method'] == 'recovery') return true;
      }
    } catch (_) {
      // Bukan JWT yang dapat dibaca — anggap sesi biasa.
    }
    return false;
  }
}
