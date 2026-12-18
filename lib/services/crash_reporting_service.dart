import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Kontrak pelapor crash agar handler error dapat dites tanpa Firebase.
abstract class CrashReporter {
  /// Laporkan error Flutter yang tidak tertangani.
  Future<void> recordFlutterError(
    FlutterErrorDetails details, {
    bool fatal = false,
  });

  /// Laporkan error asynchronous/platform yang tidak tertangani.
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    bool fatal = false,
  });
}

/// Pelapor crash ke Firebase Crashlytics.
class FirebaseCrashReporter implements CrashReporter {
  FirebaseCrashReporter({FirebaseCrashlytics? crashlytics})
    : _crashlytics = crashlytics ?? FirebaseCrashlytics.instance;

  final FirebaseCrashlytics _crashlytics;

  @override
  Future<void> recordFlutterError(
    FlutterErrorDetails details, {
    bool fatal = false,
  }) {
    return _crashlytics.recordFlutterError(details, fatal: fatal);
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    bool fatal = false,
  }) {
    return _crashlytics.recordError(error, stack, fatal: fatal);
  }
}

/// Apakah Crashlytics didukung di platform yang sedang berjalan.
bool get isCrashReportingSupported {
  if (kIsWeb) return false;
  return switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.macOS => true,
    _ => false,
  };
}

/// Pasang handler global agar error Flutter dan asynchronous tercatat.
///
/// Handler bawaan tetap dipanggil supaya log debug dan perilaku error Flutter
/// tidak berubah. Error platform dianggap fatal dan dicatat sebagai crash.
void installCrashHandlers(CrashReporter reporter) {
  final previousFlutterErrorHandler = FlutterError.onError;

  FlutterError.onError = (details) {
    if (previousFlutterErrorHandler != null) {
      previousFlutterErrorHandler(details);
    } else {
      FlutterError.presentError(details);
    }
    unawaited(reporter.recordFlutterError(details, fatal: true));
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(reporter.recordError(error, stack, fatal: true));
    return true;
  };
}

/// Inisialisasi Crashlytics setelah Firebase berhasil diinisialisasi.
///
/// Pengumpulan dinonaktifkan pada mode debug agar crash pengembangan tidak
/// mencemari dashboard production. Build release (termasuk internal testing
/// Play Store) mengaktifkan pengumpulan.
Future<void> initializeCrashReporting() async {
  if (!isCrashReportingSupported || Firebase.apps.isEmpty) return;

  try {
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    installCrashHandlers(FirebaseCrashReporter(crashlytics: crashlytics));
  } catch (error) {
    debugPrint('Crashlytics belum tersedia: $error');
  }
}
