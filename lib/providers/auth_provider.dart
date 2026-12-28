import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/attempt_limiter.dart';
import '../core/config.dart';
import '../core/errors.dart';
import '../core/password_reset.dart';
import '../core/phone.dart';
import '../models/user.dart';
import '../services/google_auth_service.dart';
import '../services/push_messaging_service.dart';

/// Auth Supabase (email + password) dengan profil dari tabel `profiles`.
class AuthProvider extends ChangeNotifier {
  AuthProvider({AppUser? initialUser}) : _user = initialUser {
    _listenAuthEvents();
  }

  AppUser? _user;
  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;

  StreamSubscription<AuthState>? _authSubscription;
  bool _isPasswordRecovery = false;
  AppUser? _recoveryUser;
  bool _preserveRecoveryOnSignOut = false;

  /// Apakah pengguna sedang berada di alur reset password dari tautan email.
  bool get isPasswordRecovery => _isPasswordRecovery;

  /// Profil pengguna yang sedang mereset password (null saat masih dimuat).
  AppUser? get recoveryUser => _recoveryUser;

  void _listenAuthEvents() {
    if (!AppConfig.hasSupabaseConfig) return;
    try {
      _authSubscription = _client.auth.onAuthStateChange.listen(
        _onAuthStateChanged,
        onError: (_) {},
      );
    } catch (_) {
      // Supabase belum diinisialisasi (mis. dalam widget test).
    }
  }

  void _onAuthStateChanged(AuthState state) {
    if (state.event == AuthChangeEvent.passwordRecovery) {
      unawaited(_beginPasswordRecovery(state.session));
    } else if (state.event == AuthChangeEvent.signedOut) {
      if (!_preserveRecoveryOnSignOut && _isPasswordRecovery) {
        _isPasswordRecovery = false;
        _recoveryUser = null;
        notifyListeners();
      }
    }
  }

  Future<void> _beginPasswordRecovery(Session? session) async {
    _isPasswordRecovery = true;
    _recoveryUser = null;
    notifyListeners();

    final authUser = session?.user ?? _client.auth.currentUser;
    if (authUser == null) return;
    await _resolveRecoveryUser(authUser);
  }

  Future<void> _resolveRecoveryUser(User user) async {
    final appUser = await _toAppUser(user);
    if (!_isPasswordRecovery) return;
    _recoveryUser = appUser;

    if (appUser.isOrganizer) {
      // Sesi recovery organizer tidak boleh tetap aktif setelah diketahuinya
      // peran akun. Layar tetap menampilkan pesan pemblokiran.
      _preserveRecoveryOnSignOut = true;
      try {
        await _client.auth.signOut();
      } catch (_) {}
      _preserveRecoveryOnSignOut = false;
    }
    if (!_isPasswordRecovery) return;
    notifyListeners();
  }

  /// Deteksi sesi recovery dari klaim `amr` di access token, mis. setelah
  /// halaman web di-refresh sebelum password sempat diganti.
  bool _isRecoverySession(Session? session) =>
      PasswordResetLink.isRecoveryToken(session?.accessToken);

  /// Batas percobaan login per email. Kunci `*` dipakai untuk membatasi
  /// seluruh perangkat agar satu HP tidak bisa mencoba banyak akun sekaligus.
  static const String _deviceKey = '*';

  final AttemptLimiter _loginLimiter = AttemptLimiter(
    maxAttempts: 5,
    window: const Duration(minutes: 15),
    lockout: const Duration(minutes: 1),
  );
  final AttemptLimiter _registerLimiter = AttemptLimiter(
    maxAttempts: 3,
    window: const Duration(minutes: 15),
    lockout: const Duration(minutes: 2),
  );

  /// Reset password memakai batas 1 permintaan per menit agar email
  /// pengguna tidak dibanjiri tautan.
  final AttemptLimiter _resetLimiter = AttemptLimiter(
    maxAttempts: 1,
    window: const Duration(minutes: 15),
    lockout: const Duration(seconds: 60),
  );

  SupabaseClient get _client {
    if (!AppConfig.hasSupabaseConfig) {
      throw StateError('Supabase belum dikonfigurasi.');
    }
    return Supabase.instance.client;
  }

  Future<AppUser> _toAppUser(User user) async {
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    var name = (metadata['name'] as String?)?.trim() ?? '';
    if (name.isEmpty) {
      name = (metadata['full_name'] as String?)?.trim() ?? '';
    }
    var role = 'pengguna';
    String? avatarUrl;
    String? phone;

    try {
      final profile = await _client
          .from('profiles')
          .select('name, role, avatar_url, phone')
          .eq('id', user.id)
          .maybeSingle();
      final profileName = profile?['name'] as String?;
      if (profileName != null && profileName.trim().isNotEmpty) {
        name = profileName.trim();
      }
      final profileRole = profile?['role'] as String?;
      if (profileRole != null && profileRole.trim().isNotEmpty) {
        role = profileRole.trim();
      }
      final profileAvatar = profile?['avatar_url'] as String?;
      if (profileAvatar != null && profileAvatar.trim().isNotEmpty) {
        avatarUrl = profileAvatar.trim();
      }
      final profilePhone = profile?['phone'] as String?;
      if (profilePhone != null && profilePhone.trim().isNotEmpty) {
        phone = normalizePhone(profilePhone);
      }
    } catch (_) {
      // Profil belum terbaca — pakai metadata auth sebagai fallback.
    }

    if (avatarUrl == null) {
      final metadataAvatar = metadata['avatar_url'] ?? metadata['picture'];
      if (metadataAvatar is String && metadataAvatar.trim().isNotEmpty) {
        avatarUrl = metadataAvatar.trim();
      }
    }

    if (name.isEmpty) {
      name = user.email?.split('@').first ?? 'Pengguna';
    }

    return AppUser(
      id: user.id,
      name: name,
      email: user.email ?? '',
      role: role,
      avatarUrl: avatarUrl,
      phone: phone,
    );
  }

  Future<bool> tryAutoLogin() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return false;
      if (_isPasswordRecovery ||
          _isRecoverySession(_client.auth.currentSession)) {
        _isPasswordRecovery = true;
        if (_recoveryUser == null) await _resolveRecoveryUser(user);
        return false;
      }
      _user = await _toAppUser(user);
      notifyListeners();
      return true;
    } catch (_) {
      _user = null;
      return false;
    }
  }

  String _emailKey(String email) => email.trim().toLowerCase();

  String _tooManyAttempts(Duration wait) {
    final seconds = wait.inSeconds < 1 ? 1 : wait.inSeconds;
    return 'Terlalu banyak percobaan. Coba lagi dalam $seconds detik.';
  }

  Future<String?> login(String email, String password) async {
    final key = _emailKey(email);
    final wait =
        _loginLimiter.retryAfter(key) ?? _loginLimiter.retryAfter(_deviceKey);
    if (wait != null) return _tooManyAttempts(wait);

    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      _loginLimiter.reset(key);
      final user = response.user;
      if (user != null) {
        _user = await _toAppUser(user);
        notifyListeners();
      }
      return null;
    } catch (error) {
      // Hanya kredensial salah yang dihitung. Gangguan jaringan atau email
      // belum dikonfirmasi bukan percobaan brute force.
      if (error is AuthException && error.code == 'invalid_credentials') {
        _loginLimiter.recordFailure(key);
        _loginLimiter.recordFailure(_deviceKey);
      }
      return friendlyError(error);
    }
  }

  /// Masuk dengan Google lalu tukar ID token menjadi sesi Supabase.
  Future<String?> signInWithGoogle() async {
    try {
      final result = await GoogleAuthService.instance.signIn();
      if (result.canceled) return null;
      if (result.error != null) return result.error;

      final response = await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: result.idToken!,
      );
      final user = response.user;
      if (user != null) {
        _user = await _toAppUser(user);
        notifyListeners();
      }
      return null;
    } catch (error) {
      return friendlyError(error);
    }
  }

  Future<String?> register(String name, String email, String password) async {
    final key = _emailKey(email);
    final wait = _registerLimiter.retryAfter(key);
    if (wait != null) return _tooManyAttempts(wait);

    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );
      _registerLimiter.reset(key);
      final user = response.user;
      if (response.session != null && user != null) {
        _user = await _toAppUser(user);
        notifyListeners();
      }
      return null;
    } catch (error) {
      if (error is AuthException) _registerLimiter.recordFailure(key);
      return friendlyError(error);
    }
  }

  /// Simpan nama, nomor HP, dan/atau avatar baru. Parameter null berarti
  /// tidak diubah; string kosong pada `phone` menghapus nomor tersimpan.
  Future<String?> updateProfile({
    required String name,
    String? avatarUrl,
    String? phone,
  }) async {
    final trimmed = name.trim();
    if (trimmed.length < 2) return 'Nama minimal 2 karakter.';
    if (trimmed.length > 60) return 'Nama maksimal 60 karakter.';

    String? normalizedPhone;
    if (phone != null) {
      final phoneError = validatePhone(phone, allowEmpty: true);
      if (phoneError != null) return phoneError;
      normalizedPhone = normalizePhone(phone);
    }

    try {
      final current = _client.auth.currentUser;
      if (current == null) return 'Sesi login tidak ditemukan.';

      final updates = <String, dynamic>{
        'name': trimmed,
        if (avatarUrl != null && avatarUrl.isNotEmpty) 'avatar_url': avatarUrl,
      };
      if (normalizedPhone != null) updates['phone'] = normalizedPhone;

      await _client
          .from('profiles')
          .update(updates)
          .eq('id', current.id);

      await _client.auth.updateUser(UserAttributes(data: {'name': trimmed}));
      await _refreshUser();
      return null;
    } catch (error) {
      return friendlyError(error);
    }
  }

  /// Ganti password setelah memverifikasi password saat ini.
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_user?.isOrganizer == true || _recoveryUser?.isOrganizer == true) {
      return organizerPasswordLockedMessage;
    }
    if (newPassword.length < 8) {
      return 'Password baru minimal 8 karakter.';
    }
    if (newPassword == currentPassword) {
      return 'Password baru harus berbeda dari password lama.';
    }

    final storedEmail = _user?.email;
    final email = (storedEmail != null && storedEmail.isNotEmpty)
        ? storedEmail
        : _client.auth.currentUser?.email;
    if (email == null || email.isEmpty) {
      return 'Sesi login tidak ditemukan.';
    }

    try {
      await _client.auth.signInWithPassword(
        email: email,
        password: currentPassword,
      );
    } catch (_) {
      return 'Password saat ini salah.';
    }

    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
      return null;
    } catch (error) {
      return _passwordUpdateError(error);
    }
  }

  String _passwordUpdateError(Object error) {
    if (error.toString().contains('ORGANIZER_PASSWORD_LOCKED')) {
      return organizerPasswordLockedMessage;
    }
    return friendlyError(error);
  }

  /// Selesaikan reset password dari tautan email. Hanya untuk akun pengguna
  /// biasa; organizer/admin ditolak di klien dan oleh trigger database.
  Future<String?> completePasswordReset(String newPassword) async {
    if (!_isPasswordRecovery) {
      return 'Tautan reset password tidak valid atau sudah kedaluwarsa.';
    }
    final recovery = _recoveryUser;
    if (recovery == null) {
      return 'Sesi reset password belum siap. Coba lagi sebentar.';
    }
    if (recovery.isOrganizer) return organizerPasswordLockedMessage;
    if (newPassword.length < 8) {
      return 'Password baru minimal 8 karakter.';
    }

    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } catch (error) {
      return _passwordUpdateError(error);
    }
    await _endPasswordRecovery();
    return null;
  }

  /// Batalkan alur reset password dan bersihkan sesi recovery.
  Future<void> cancelPasswordRecovery() async {
    if (!_isPasswordRecovery && _recoveryUser == null) return;
    await _endPasswordRecovery();
  }

  Future<void> _endPasswordRecovery() async {
    _isPasswordRecovery = false;
    _recoveryUser = null;
    _preserveRecoveryOnSignOut = true;
    try {
      await _client.auth.signOut();
    } catch (_) {
      // Sesi mungkin sudah tidak ada; state lokal tetap dibersihkan.
    }
    _preserveRecoveryOnSignOut = false;
    _user = null;
    notifyListeners();
  }

  Future<void> _refreshUser() async {
    final current = _client.auth.currentUser;
    if (current == null) return;
    _user = await _toAppUser(current);
    notifyListeners();
  }

  Future<String?> resetPassword(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      return 'Masukkan email terlebih dahulu.';
    }

    final key = _emailKey(trimmed);
    final wait = _resetLimiter.retryAfter(key);
    if (wait != null) {
      final seconds = wait.inSeconds < 1 ? 1 : wait.inSeconds;
      return 'Tautan reset sudah diminta. Tunggu $seconds detik sebelum mencoba lagi.';
    }

    try {
      await _client.auth.resetPasswordForEmail(
        trimmed,
        redirectTo: PasswordResetLink.redirectUri(),
      );
      // Catat pengiriman berhasil supaya tombol tidak bisa ditekan berulang.
      _resetLimiter.recordFailure(key);
      return null;
    } catch (error) {
      return friendlyError(error);
    }
  }

  Future<void> logout() async {
    // Hapus token push sebelum sesi Supabase berakhir agar notifikasi
    // pengguna ini tidak ikut terkirim ke pengguna berikutnya di perangkat.
    await PushMessagingService.instance.clearToken();
    try {
      await _client.auth.signOut();
    } catch (_) {
      // Tetap bersihkan state lokal walau jaringan bermasalah.
    }
    await GoogleAuthService.instance.signOut();
    _user = null;
    notifyListeners();
  }

  /// Hapus akun beserta data terkait di Supabase, lalu bersihkan sesi lokal.
  ///
  /// RPC `delete_account` (supabase/security_hardening.sql) berjalan sebagai
  /// security definer, menganonimkan riwayat pembeli, lalu menghapus baris
  /// auth.users sehingga token lama otomatis tidak valid lagi.
  Future<void> deleteAccount() async {
    await PushMessagingService.instance.clearToken();
    await _client.rpc('delete_account');
    try {
      // Baris auth sudah hilang, jadi signOut bisa gagal secara jaringan.
      // State lokal tetap dibersihkan di bawah.
      await _client.auth.signOut();
    } catch (_) {}
    await GoogleAuthService.instance.signOut();
    _user = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
