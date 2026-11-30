import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/config.dart';

/// Hasil percobaan masuk dengan Google.
class GoogleAuthResult {
  const GoogleAuthResult.success(String this.idToken)
    : error = null,
      canceled = false;

  const GoogleAuthResult.canceled()
    : idToken = null,
      error = null,
      canceled = true;

  const GoogleAuthResult.failure(String this.error)
    : idToken = null,
      canceled = false;

  /// ID token yang ditukar ke Supabase lewat `signInWithIdToken`.
  final String? idToken;
  final String? error;
  final bool canceled;
}

/// Google Sign-In native (Android) memakai `google_sign_in` 7.x.
///
/// Alurnya: tampilkan pemilih akun Google, ambil ID token, lalu tukar token
/// tersebut menjadi sesi Supabase di [AuthProvider].
class GoogleAuthService {
  GoogleAuthService._();

  static final GoogleAuthService instance = GoogleAuthService._();

  bool _initialized = false;

  /// Native sign-in baru dikonfigurasi untuk Android. Platform lain belum
  /// memiliki OAuth client sendiri, jadi tombolnya diberi pesan yang jelas.
  bool get isAvailable =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<GoogleAuthResult> signIn() async {
    if (!isAvailable) {
      return const GoogleAuthResult.failure(
        'Masuk dengan Google saat ini hanya tersedia di aplikasi Android.',
      );
    }

    // `String.fromEnvironment` bernilai kosong bila build tidak menyertakan
    // `--dart-define-from-file`. Plugin Android lalu melaporkan
    // "serverClientId must be provided" yang sulit dipahami pengguna, jadi
    // kegagalan konfigurasi dideteksi lebih awal.
    if (AppConfig.googleWebClientId.isEmpty) {
      debugPrint(
        'Google Sign-In: GOOGLE_WEB_CLIENT_ID kosong. Build ulang dengan '
        '--dart-define-from-file=supabase.local.json; jalankan '
        '`flutter clean` bila nilai define baru diubah.',
      );
      return const GoogleAuthResult.failure(
        'Masuk dengan Google belum dikonfigurasi pada build ini.',
      );
    }

    try {
      await _ensureInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        return const GoogleAuthResult.failure(
          'Google tidak mengembalikan token masuk. Coba lagi.',
        );
      }
      return GoogleAuthResult.success(idToken);
    } on GoogleSignInException catch (error) {
      // `canceled` dipakai Google untuk dua hal berbeda: pengguna menutup
      // dialog, atau konfigurasi OAuth ditolak (mis. SHA-1 sertifikat belum
      // terdaftar). Detailnya selalu dicatat agar kegagalan konfigurasi tidak
      // lagi hilang tanpa jejak di logcat.
      debugPrint(
        'Google Sign-In tidak menghasilkan sesi: ${error.code} — '
        '${error.description} (details: ${error.details})',
      );
      if (error.code == GoogleSignInExceptionCode.canceled) {
        return const GoogleAuthResult.canceled();
      }
      return const GoogleAuthResult.failure(
        'Gagal masuk dengan Google. Coba lagi.',
      );
    } catch (error) {
      debugPrint('Google Sign-In gagal: $error');
      return const GoogleAuthResult.failure(
        'Gagal masuk dengan Google. Coba lagi.',
      );
    }
  }

  /// `initialize` wajib dipanggil tepat sekali sebelum method lain.
  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: AppConfig.googleWebClientId,
    );
    _initialized = true;
  }

  /// Putuskan sesi Google agar pemilih akun muncul lagi pada login berikutnya.
  Future<void> signOut() async {
    if (!_initialized) return;
    try {
      await GoogleSignIn.instance.signOut();
    } catch (error) {
      debugPrint('Gagal keluar dari sesi Google: $error');
    }
  }
}
