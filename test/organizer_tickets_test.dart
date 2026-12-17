import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:eventkuy/core/theme.dart';
import 'package:eventkuy/models/event.dart';
import 'package:eventkuy/models/event_draft.dart';
import 'package:eventkuy/models/user.dart';
import 'package:eventkuy/providers/auth_provider.dart';
import 'package:eventkuy/providers/event_provider.dart';
import 'package:eventkuy/screens/organizer/organizer_tickets_screen.dart';
import 'package:eventkuy/services/mock_api_service.dart';

const _organizer = AppUser(
  id: 'a14d6633-bdd9-4af6-a012-cda59d8cc9fa',
  name: 'Organizer Demo',
  email: 'eventkuy.organizer@gmail.com',
  role: 'organizer',
);

const _soundEventId = '11111111-1111-4111-8111-000000000001';
const _uiuxEventId = '11111111-1111-4111-8111-000000000006';

Widget _app({required EventProvider events}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => AuthProvider(initialUser: _organizer),
      ),
      ChangeNotifierProvider<EventProvider>.value(value: events),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      home: const OrganizerTicketsScreen(),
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

Future<EventProvider> _pumpScreen(
  WidgetTester tester, {
  required MockApiService api,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final events = await _loadEvents(tester, api);
  await tester.pumpWidget(_app(events: events));
  await tester.pumpAndSettle();
  return events;
}

Future<void> _seedSoldTickets(WidgetTester tester, MockApiService api) async {
  await tester.runAsync(
    () => api.checkout(
      eventId: _soundEventId,
      qty: 2,
      buyerName: 'Andi Pratama',
      buyerEmail: 'andi@example.com',
      buyerPhone: '081234567890',
    ),
  );
}

class _FailingUpdateApi extends MockApiService {
  @override
  Future<Event> updateEvent(String eventId, EventDraft draft) async {
    throw StateError('Kuota ditolak oleh server.');
  }
}

void main() {
  testWidgets('hanya menampilkan event milik organizer yang login', (
    tester,
  ) async {
    final events = await _pumpScreen(tester, api: MockApiService());

    expect(find.text('Sound of Tomorrow'), findsOneWidget);
    expect(find.text('UI/UX Design Workshop'), findsOneWidget);
    expect(find.text('We The Fest 2025'), findsNothing);
    expect(find.text('Photography Workshop'), findsNothing);
    expect(events.allEvents, isNotEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kuota lebih kecil dari tiket terjual ditolak', (tester) async {
    final api = MockApiService();
    final events = await _pumpScreen(tester, api: api);
    await _seedSoldTickets(tester, api);
    await tester.runAsync(() => events.loadEvents(force: true));

    expect(events.eventById(_soundEventId)?.sold, 2);

    await tester.tap(find.byKey(const ValueKey('quota-button-$_soundEventId')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('quota-input')), '1');
    await tester.tap(find.byKey(const ValueKey('quota-save')));
    await tester.pump();

    expect(
      find.text('Kuota tidak boleh kurang dari tiket terjual (2).'),
      findsOneWidget,
    );
    expect(events.eventById(_soundEventId)?.quota, 3000);
    expect(find.byKey(const ValueKey('quota-dialog')), findsOneWidget);
  });

  testWidgets('menyimpan kuota baru dan menerima 0 sebagai tanpa batas', (
    tester,
  ) async {
    final api = MockApiService();
    final events = await _pumpScreen(tester, api: api);
    await _seedSoldTickets(tester, api);
    await tester.runAsync(() => events.loadEvents(force: true));

    await tester.tap(find.byKey(const ValueKey('quota-button-$_soundEventId')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('quota-input')), '5000');
    await tester.tap(find.byKey(const ValueKey('quota-save')));
    await tester.pumpAndSettle();

    expect(events.eventById(_soundEventId)?.quota, 5000);
    expect(find.text('Kuota event diperbarui.'), findsOneWidget);
    expect(find.byKey(const ValueKey('quota-dialog')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('quota-button-$_soundEventId')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('quota-input')), '0');
    await tester.tap(find.byKey(const ValueKey('quota-save')));
    await tester.pumpAndSettle();

    expect(events.eventById(_soundEventId)?.quota, 0);
    expect(find.text('2 terjual · tanpa batas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kegagalan simpan ditampilkan di dialog kuota', (tester) async {
    final events = await _pumpScreen(tester, api: _FailingUpdateApi());

    await tester.tap(find.byKey(const ValueKey('quota-button-$_uiuxEventId')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('quota-input')), '50');
    await tester.tap(find.byKey(const ValueKey('quota-save')));
    await tester.pumpAndSettle();

    expect(find.text('Kuota ditolak oleh server.'), findsOneWidget);
    expect(events.eventById(_uiuxEventId)?.quota, 300);
    expect(find.byKey(const ValueKey('quota-dialog')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
