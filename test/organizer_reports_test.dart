import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:eventkuy/core/formatters.dart';
import 'package:eventkuy/core/theme.dart';
import 'package:eventkuy/models/organizer_transaction.dart';
import 'package:eventkuy/models/user.dart';
import 'package:eventkuy/providers/auth_provider.dart';
import 'package:eventkuy/providers/event_provider.dart';
import 'package:eventkuy/screens/organizer/organizer_reports_screen.dart';
import 'package:eventkuy/services/mock_api_service.dart';

const _organizer = AppUser(
  id: 'a14d6633-bdd9-4af6-a012-cda59d8cc9fa',
  name: 'Organizer Demo',
  email: 'eventkuy.organizer@gmail.com',
  role: 'organizer',
);

const _soundEventId = '11111111-1111-4111-8111-000000000001';
const _otherEventId = '11111111-1111-4111-8111-000000000002';

Widget _app({required EventProvider events, required MockApiService api}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => AuthProvider(initialUser: _organizer),
      ),
      ChangeNotifierProvider<EventProvider>.value(value: events),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      home: OrganizerReportsScreen(api: api),
    ),
  );
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required MockApiService api,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final events = EventProvider(api: api);
  await tester.runAsync(() => events.loadEvents());
  await tester.pumpWidget(_app(events: events, api: api));
  await tester.pumpAndSettle();
}

class _FailingApi extends MockApiService {
  bool failing = true;

  @override
  Future<List<OrganizerTransaction>> fetchOrganizerTransactions() async {
    if (failing) throw StateError('Laporan sedang tidak tersedia.');
    return super.fetchOrganizerTransactions();
  }
}

void main() {
  testWidgets('ringkasan menghitung terjual, check-in, dan pendapatan', (
    tester,
  ) async {
    final api = MockApiService();
    await tester.runAsync(() async {
      final result = await api.checkout(
        eventId: _soundEventId,
        qty: 2,
        buyerName: 'Andi Pratama',
        buyerEmail: 'andi@example.com',
        buyerPhone: '081234567890',
      );
      await api.checkIn(result.tickets.first.code);
    });

    await _pumpScreen(tester, api: api);

    expect(
      tester.widget<Text>(find.byKey(const ValueKey('report-sold'))).data,
      '2',
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('report-checkin'))).data,
      '1',
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('report-rate'))).data,
      '50%',
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('report-revenue'))).data,
      formatRp(1500000),
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('report-total'))).data,
      formatRp(1505000),
    );

    final eventCard = find.byKey(const ValueKey('report-event-$_soundEventId'));
    expect(eventCard, findsOneWidget);
    expect(
      find.descendant(
        of: eventCard,
        matching: find.text('2 terjual · 1 check-in'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('transaksi event organizer lain tidak masuk laporan', (
    tester,
  ) async {
    final api = MockApiService();
    await tester.runAsync(
      () => api.checkout(
        eventId: _otherEventId,
        buyerName: 'Budi Santoso',
        buyerEmail: 'budi@example.com',
        buyerPhone: '081200000000',
      ),
    );

    await _pumpScreen(tester, api: api);

    expect(find.text('Belum ada penjualan'), findsOneWidget);
    expect(find.byKey(const ValueKey('report-sold')), findsNothing);
  });

  testWidgets('kegagalan memuat menampilkan pesan dan bisa dicoba lagi', (
    tester,
  ) async {
    final api = _FailingApi();
    await _pumpScreen(tester, api: api);

    expect(find.text('Gagal memuat laporan'), findsOneWidget);
    expect(find.text('Laporan sedang tidak tersedia.'), findsOneWidget);

    api.failing = false;
    await tester.tap(find.byKey(const ValueKey('reports-retry')));
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat laporan'), findsNothing);
    expect(find.text('Belum ada penjualan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
