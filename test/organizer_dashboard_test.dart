import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:eventkuy/core/theme.dart';
import 'package:eventkuy/models/ticket.dart';
import 'package:eventkuy/models/user.dart';
import 'package:eventkuy/providers/auth_provider.dart';
import 'package:eventkuy/providers/event_provider.dart';
import 'package:eventkuy/providers/ticket_provider.dart';
import 'package:eventkuy/screens/organizer/organizer_dashboard_screen.dart';
import 'package:eventkuy/services/api_service.dart';
import 'package:eventkuy/services/mock_api_service.dart';

const _organizer = AppUser(
  id: 'a14d6633-bdd9-4af6-a012-cda59d8cc9fa',
  name: 'Organizer Demo',
  email: 'eventkuy.organizer@gmail.com',
  role: 'organizer',
);

const _soundEventId = '11111111-1111-4111-8111-000000000001';

Widget _app({
  required AuthProvider auth,
  required EventProvider events,
  required TicketProvider tickets,
  EventKuyApi? api,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: auth),
      ChangeNotifierProvider<EventProvider>.value(value: events),
      ChangeNotifierProvider<TicketProvider>.value(value: tickets),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      home: OrganizerDashboardScreen(api: api),
    ),
  );
}

Future<EventProvider> _loadEvents(
  WidgetTester tester,
  MockApiService api,
) async {
  final provider = EventProvider(api: api);
  await tester.runAsync(() => provider.loadEvents());
  return provider;
}

class _DelayedTicketsApi extends MockApiService {
  final completer = Completer<List<Ticket>>();

  @override
  Future<List<Ticket>> fetchEventTickets(String eventId) => completer.future;
}

class _FlakyTicketsApi extends MockApiService {
  bool failing = true;

  @override
  Future<List<Ticket>> fetchEventTickets(String eventId) async {
    if (failing) throw StateError('Jaringan bermasalah.');
    return const [];
  }
}

void main() {
  testWidgets('dashboard tetap menampilkan event walau filter pembeli aktif', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final api = MockApiService();
    final events = await _loadEvents(tester, api);
    events.setQuery('photography');
    events.setCategory('Workshop');

    await tester.pumpWidget(
      _app(
        auth: AuthProvider(initialUser: _organizer),
        events: events,
        tickets: TicketProvider(api: api, pollInterval: null),
      ),
    );
    await tester.pump();

    expect(find.text('Sound of Tomorrow'), findsOneWidget);
    expect(find.text('Belum ada event yang dikelola'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('statistik menampilkan indikator memuat, bukan angka 0', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final api = _DelayedTicketsApi();
    final events = await _loadEvents(tester, api);

    await tester.pumpWidget(
      _app(
        auth: AuthProvider(initialUser: _organizer),
        events: events,
        tickets: TicketProvider(api: api, pollInterval: null),
      ),
    );
    await tester.pump();

    expect(find.text('Memuat statistik...'), findsOneWidget);

    api.completer.complete(const []);
    await tester.pumpAndSettle();
    expect(find.text('Memuat statistik...'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kegagalan statistik menampilkan pesan dan bisa dicoba lagi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final api = _FlakyTicketsApi();
    final events = await _loadEvents(tester, api);

    await tester.pumpWidget(
      _app(
        auth: AuthProvider(initialUser: _organizer),
        events: events,
        tickets: TicketProvider(api: api, pollInterval: null),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Statistik gagal dimuat.'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);

    api.failing = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Statistik gagal dimuat.'), findsNothing);
    expect(find.text('Total Peserta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('statistik terisi dari tiket event organizer', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final api = MockApiService();
    final events = await _loadEvents(tester, api);
    await tester.runAsync(
      () => api.checkout(
        eventId: _soundEventId,
        qty: 2,
        buyerName: 'Andi Pratama',
        buyerEmail: 'andi@example.com',
        buyerPhone: '08123456789',
      ),
    );

    await tester.pumpWidget(
      _app(
        auth: AuthProvider(initialUser: _organizer),
        events: events,
        tickets: TicketProvider(api: api, pollInterval: null),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total Peserta'), findsOneWidget);
    expect(find.text('2'), findsNWidgets(2)); // peserta dan tiket terjual
    expect(find.text('Statistik gagal dimuat.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu Kelola Event membuka Peserta, Tiket, dan Laporan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final api = MockApiService();
    final events = await _loadEvents(tester, api);

    await tester.pumpWidget(
      _app(
        auth: AuthProvider(initialUser: _organizer),
        events: events,
        tickets: TicketProvider(api: api, pollInterval: null),
        api: api,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Peserta'));
    await tester.pumpAndSettle();
    expect(find.text('Peserta'), findsOneWidget);
    expect(find.byKey(const ValueKey('participants-empty')), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiket'));
    await tester.pumpAndSettle();
    expect(find.text('Tiket & Kuota'), findsOneWidget);
    expect(find.byKey(const ValueKey('tickets-list')), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan'), findsOneWidget);
    expect(find.byKey(const ValueKey('reports-empty')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
