/// Pembatas percobaan untuk aksi sensitif (login, registrasi, reset password).
///
/// Ini **bukan** pengganti rate limit server. Supabase Auth sudah punya
/// rate limit sendiri di Dashboard -> Authentication -> Rate Limits.
/// Kelas ini mencegah tombol ditekan berulang kali, memberi pesan yang jelas
/// sebelum request dikirim, dan mengurangi percobaan brute force dari satu
/// perangkat.
///
/// Waktu disuntikkan lewat [clock] agar bisa diuji tanpa menunggu sungguhan.
class AttemptLimiter {
  AttemptLimiter({
    this.maxAttempts = 5,
    this.window = const Duration(minutes: 15),
    this.lockout = const Duration(minutes: 1),
    DateTime Function()? clock,
  })  : assert(maxAttempts > 0, 'maxAttempts harus lebih dari 0'),
        _clock = clock ?? DateTime.now;

  /// Jumlah kegagalan yang memicu blokir.
  final int maxAttempts;

  /// Rentang waktu pengamatan kegagalan.
  final Duration window;

  /// Lama blokir setelah [maxAttempts] tercapai.
  final Duration lockout;

  final DateTime Function() _clock;
  final Map<String, List<DateTime>> _failures = {};
  final Map<String, DateTime> _blockedUntil = {};

  /// Sisa waktu blokir untuk [key], atau `null` jika masih boleh mencoba.
  Duration? retryAfter(String key) {
    final now = _clock();
    final until = _blockedUntil[key];
    if (until != null) {
      if (now.isBefore(until)) {
        final left = until.difference(now);
        return left.inMilliseconds > 0 ? left : const Duration(seconds: 1);
      }
      _blockedUntil.remove(key);
      _failures.remove(key);
    }
    _prune(key, now);
    return null;
  }

  /// Catat satu percobaan gagal. Blokir aktif saat [maxAttempts] tercapai.
  void recordFailure(String key) {
    final now = _clock();
    final failures = _failures.putIfAbsent(key, () => <DateTime>[]);
    failures.add(now);
    failures.removeWhere((time) => now.difference(time) > window);
    if (failures.length >= maxAttempts) {
      _blockedUntil[key] = now.add(lockout);
      failures.clear();
    }
  }

  /// Hapus riwayat gagal, misalnya setelah login berhasil.
  void reset(String key) {
    _failures.remove(key);
    _blockedUntil.remove(key);
  }

  void _prune(String key, DateTime now) {
    final failures = _failures[key];
    if (failures == null) return;
    failures.removeWhere((time) => now.difference(time) > window);
    if (failures.isEmpty) _failures.remove(key);
  }
}
