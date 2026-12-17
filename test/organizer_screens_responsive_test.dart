import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:eventkuy/core/theme.dart';
import 'package:eventkuy/models/user.dart';
import 'package:eventkuy/providers/auth_provider.dart';
import 'package:eventkuy/providers/event_provider.dart';
import 'package:eventkuy/screens/organizer/organizer_participants_screen.dart';
import 'package:eventkuy/screens/organizer/organizer_reports_screen.dart';
import 'package:eventkuy/screens/organizer/organizer_tickets_screen.dart';
import 'package:eventkuy/services/mock_api_service.dart';

const _organizer = AppUser(
  id: 'a14d6633-bdd9-4af6-a012-cda59d8cc9fa',
  name: 'Organizer Demo',
  email: 'eventkuy.organizer@gmail.com',
  role: 'organizer',
);

const _soundEventId = '11111111-1111-4111-8111-000000000001';

const _sizes = [
  Size(390, 844), // HP
  Size(768, 1024), // Tablet
  Size(1400, 900), // Desktop
];

Widget _wrap({required EventProvider events, required Widget child}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => AuthProvider(initialUser: _organizer),
      ),
      ChangeNotifierProvider<EventProvider>.value(value: events),
    ],
    child: MaterialApp(theme: AppTheme.light(), home: child),
  );
}

Future<EventProvider> _seed(WidgetTester tester, MockApiService api) async {
  final events = EventProvider(api: api);
  await tester.runAsync(() async {
    await events.loadEvents();
    final result = await api.checkout(
      eventId: _soundEventId,
      qty: 2,
      buyerName: 'Andi Pratama',
      buyerEmail: 'andi.pratama@example.com',
      buyerPhone: '081234567890',
    );
    await api.checkIn(result.tickets.first.code);
  });
  return events;
}

void main() {
  for (final size in _sizes) {
    final label = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('Peserta bebas overflow di $label', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final api = MockApiService();
      final events = await _seed(tester, api);

      await tester.pumpWidget(
        _wrap(
          events: events,
          child: OrganizerParticipantsScreen(api: api),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Andi Pratama'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tiket & Kuota bebas overflow di $label', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final api = MockApiService();
      final events = await _seed(tester, api);

      await tester.pumpWidget(
        _wrap(events: events, child: const OrganizerTicketsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sound of Tomorrow'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Laporan bebas overflow di $label', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final api = MockApiService();
      final events = await _seed(tester, api);

      await tester.pumpWidget(
        _wrap(
          events: events,
          child: OrganizerReportsScreen(api: api),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('reports-list')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
