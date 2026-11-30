import 'package:eventkuy/core/attempt_limiter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late AttemptLimiter limiter;

  setUp(() {
    now = DateTime(2026, 1, 1, 12);
    limiter = AttemptLimiter(
      maxAttempts: 3,
      window: const Duration(minutes: 10),
      lockout: const Duration(minutes: 2),
      clock: () => now,
    );
  });

  test('mengizinkan percobaan di bawah batas', () {
    expect(limiter.retryAfter('a@b.com'), isNull);
    limiter.recordFailure('a@b.com');
    limiter.recordFailure('a@b.com');
    expect(limiter.retryAfter('a@b.com'), isNull);
  });

  test('memblokir setelah batas tercapai', () {
    for (var i = 0; i < 3; i++) {
      limiter.recordFailure('a@b.com');
    }
    final wait = limiter.retryAfter('a@b.com');
    expect(wait, isNotNull);
    expect(wait!.inSeconds, 120);
  });

  test('blokir berakhir setelah lockout lewat', () {
    for (var i = 0; i < 3; i++) {
      limiter.recordFailure('a@b.com');
    }
    now = now.add(const Duration(minutes: 2, seconds: 1));
    expect(limiter.retryAfter('a@b.com'), isNull);
  });

  test('kegagalan di luar window tidak dihitung', () {
    limiter.recordFailure('a@b.com');
    limiter.recordFailure('a@b.com');
    now = now.add(const Duration(minutes: 11));
    limiter.recordFailure('a@b.com');
    expect(limiter.retryAfter('a@b.com'), isNull);
  });

  test('reset menghapus riwayat kegagalan', () {
    for (var i = 0; i < 3; i++) {
      limiter.recordFailure('a@b.com');
    }
    limiter.reset('a@b.com');
    expect(limiter.retryAfter('a@b.com'), isNull);
  });

  test('key berbeda tidak saling mempengaruhi', () {
    for (var i = 0; i < 3; i++) {
      limiter.recordFailure('a@b.com');
    }
    expect(limiter.retryAfter('c@d.com'), isNull);
  });
}
