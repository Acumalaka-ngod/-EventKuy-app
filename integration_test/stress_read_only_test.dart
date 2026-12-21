import 'package:eventkuy/core/font_licenses.dart';
import 'package:eventkuy/main.dart';
import 'package:eventkuy/screens/event/event_detail_screen.dart';
import 'package:eventkuy/screens/explore/explore_screen.dart';
import 'package:eventkuy/screens/home/home_screen.dart';
import 'package:eventkuy/widgets/event_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Stress test read-only terhadap backend produksi.
///
/// Hanya melakukan login, membaca data (tab Beranda, Jelajahi, Tiket, Favorit,
/// Profil), refresh beranda, scroll, dan membuka/menutup detail event. Tidak
/// pernah menekan tombol beli, favorit, checkout, atau aksi tulis lain.
///
/// Jalankan di perangkat:
/// flutter drive --driver=test_driver/integration_test.dart \
///   --target=integration_test/stress_read_only_test.dart --profile \
///   -d DEVICE_ID --dart-define-from-file=supabase.local.json \
///   --dart-define=STRESS_ITERATIONS=12
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('stress test read-only navigasi utama dan detail event', (
    tester,
  ) async {
    const url = String.fromEnvironment('SUPABASE_URL');
    const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
    const email = String.fromEnvironment('E2E_ATTENDEE_EMAIL');
    const password = String.fromEnvironment('E2E_ATTENDEE_PASSWORD');

    if (url.isEmpty || anonKey.isEmpty || email.isEmpty || password.isEmpty) {
      markTestSkipped('Kredensial E2E/Supabase tidak tersedia.');
      return;
    }

    final iterations =
        int.tryParse(const String.fromEnvironment('STRESS_ITERATIONS')) ?? 12;

    await registerFontLicenses();
    await initializeDateFormatting('id_ID');
    await Supabase.initialize(url: url, publishableKey: anonKey);

    final auth = Supabase.instance.client.auth;
    await auth.signInWithPassword(email: email, password: password);
    expect(auth.currentUser, isNotNull, reason: 'Login attendee gagal');

    runApp(const EventKuyApp());
    final ready = await _waitFor(
      tester,
      find.byKey(const ValueKey('mobile-nav-bar')),
      timeout: const Duration(seconds: 60),
    );
    expect(ready, isTrue, reason: 'Navigasi utama tidak muncul setelah login');

    final stopwatch = Stopwatch()..start();
    var tabSwitches = 0;
    var homeRefreshes = 0;
    var detailOpened = 0;
    var scrolls = 0;
    var missingCards = 0;
    var detailFailures = 0;
    var backFailures = 0;

    for (var i = 0; i < iterations; i++) {
      // Telusuri semua tab pembeli. Tab 0 = Beranda, 1 = Jelajahi,
      // 2 = Tiket, 3 = Favorit, 4 = Profil.
      for (var tab = 0; tab < 5; tab++) {
        await tester.tap(find.byKey(ValueKey('mobile-nav-item-$tab')));
        await _settle(tester, const Duration(milliseconds: 350));
        tabSwitches++;

        if (tab == 0) {
          // Tarik-ke-bawah untuk memicu refresh data dari Supabase (read-only).
          final home = find.byType(HomeScreen);
          if (home.evaluate().isNotEmpty) {
            final rect = tester.getRect(home);
            await tester.dragFrom(
              Offset(rect.center.dx, rect.top + 180),
              const Offset(0, 340),
            );
            await _settle(tester, const Duration(milliseconds: 1200));
            homeRefreshes++;
          }
        }
      }

      // Buka detail event pertama dari tab Jelajahi, lalu kembali.
      await tester.tap(find.byKey(const ValueKey('mobile-nav-item-1')));
      await _settle(tester, const Duration(milliseconds: 600));

      final cards = find.byWidgetPredicate(
        (widget) => widget is EventCard || widget is EventGridCard,
      );
      final hasCards = await _waitFor(
        tester,
        cards,
        timeout: const Duration(seconds: 12),
      );
      if (!hasCards) {
        missingCards++;
        continue;
      }

      final card = cards.first;
      await tester.ensureVisible(card);
      await _settle(tester, const Duration(milliseconds: 150));
      await tester.tap(card);

      final opened = await _waitFor(
        tester,
        find.byType(EventDetailScreen),
        timeout: const Duration(seconds: 10),
      );
      if (!opened) {
        detailFailures++;
        continue;
      }

      detailOpened++;
      await _settle(tester, const Duration(milliseconds: 500));

      final detailScroll = find.descendant(
        of: find.byType(EventDetailScreen),
        matching: find.byType(Scrollable),
      );
      if (detailScroll.evaluate().isNotEmpty) {
        await tester.drag(detailScroll.first, const Offset(0, -260));
        await _settle(tester, const Duration(milliseconds: 250));
        scrolls++;
      }

      await _back(tester);
      await _settle(tester, const Duration(milliseconds: 700));
      if (find.byType(EventDetailScreen).evaluate().isNotEmpty) {
        backFailures++;
      }

      // Scroll daftar event di tab Jelajahi.
      final explore = find.byType(ExploreScreen);
      if (explore.evaluate().isNotEmpty) {
        final rect = tester.getRect(explore);
        await tester.dragFrom(rect.center, const Offset(0, -300));
        await _settle(tester, const Duration(milliseconds: 300));
        scrolls++;
      }
    }

    stopwatch.stop();
    final errors = _takeAllExceptions(tester);

    // ignore: avoid_print
    print(
      'STRESS_RESULT iterations=$iterations '
      'tabSwitches=$tabSwitches homeRefreshes=$homeRefreshes '
      'detailOpened=$detailOpened scrolls=$scrolls '
      'missingCards=$missingCards detailFailures=$detailFailures '
      'backFailures=$backFailures durationMs=${stopwatch.elapsedMilliseconds} '
      'exceptions=${errors.length}',
    );

    expect(
      errors,
      isEmpty,
      reason: 'Ada exception Flutter selama stress test: $errors',
    );
    expect(missingCards, 0, reason: 'Kartu event tidak muncul di Jelajahi');
    expect(detailFailures, 0, reason: 'Layar detail event gagal dibuka');
    expect(backFailures, 0, reason: 'Gagal kembali dari detail event');

    await auth.signOut();
  });
}

Future<void> _settle(WidgetTester tester, Duration duration) async {
  await tester.pump(duration);
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pump();
}

Future<bool> _waitFor(
  WidgetTester tester,
  Finder finder, {
  required Duration timeout,
}) async {
  final stopwatch = Stopwatch()..start();
  while (stopwatch.elapsed < timeout) {
    if (finder.evaluate().isNotEmpty) return true;
    await tester.pump(const Duration(milliseconds: 200));
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  return false;
}

List<Object> _takeAllExceptions(WidgetTester tester) {
  final errors = <Object>[];
  while (true) {
    final error = tester.takeException();
    if (error == null) break;
    errors.add(error);
  }
  return errors;
}
