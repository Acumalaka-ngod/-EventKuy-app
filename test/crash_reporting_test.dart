import 'package:eventkuy/services/crash_reporting_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingCrashReporter implements CrashReporter {
  final List<FlutterErrorDetails> flutterErrors = [];
  final List<({Object error, StackTrace stack, bool fatal})> errors = [];

  @override
  Future<void> recordFlutterError(
    FlutterErrorDetails details, {
    bool fatal = false,
  }) async {
    flutterErrors.add(details);
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    bool fatal = false,
  }) async {
    errors.add((error: error, stack: stack, fatal: fatal));
  }
}

void main() {
  test('handler Flutter meneruskan error ke reporter sebagai fatal', () async {
    final previousOnError = FlutterError.onError;
    final previousPlatformOnError = PlatformDispatcher.instance.onError;
    final reporter = _RecordingCrashReporter();

    try {
      FlutterError.onError = (_) {};

      installCrashHandlers(reporter);

      final details = FlutterErrorDetails(exception: StateError('boom'));
      FlutterError.onError!(details);

      expect(reporter.flutterErrors, [details]);
      expect(reporter.errors, isEmpty);
    } finally {
      FlutterError.onError = previousOnError;
      PlatformDispatcher.instance.onError = previousPlatformOnError;
    }
  });

  test('handler platform mencatat error dan mengembalikan true', () async {
    final previousOnError = FlutterError.onError;
    final previousPlatformOnError = PlatformDispatcher.instance.onError;
    final reporter = _RecordingCrashReporter();

    try {
      FlutterError.onError = (_) {};

      installCrashHandlers(reporter);

      final error = StateError('async boom');
      final stack = StackTrace.current;
      final handled = PlatformDispatcher.instance.onError!(error, stack);

      expect(handled, isTrue);
      expect(reporter.errors, hasLength(1));
      expect(reporter.errors.single.error, same(error));
      expect(reporter.errors.single.stack, same(stack));
      expect(reporter.errors.single.fatal, isTrue);
    } finally {
      FlutterError.onError = previousOnError;
      PlatformDispatcher.instance.onError = previousPlatformOnError;
    }
  });
}
