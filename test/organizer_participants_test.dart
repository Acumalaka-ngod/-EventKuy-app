import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:eventkuy/core/theme.dart';
import 'package:eventkuy/models/organizer_transaction.dart';
import 'package:eventkuy/models/user.dart';
import 'package:eventkuy/providers/auth_provider.dart';
import 'package:eventkuy/providers/event_provider.dart';
import 'package:eventkuy/screens/organizer/organizer_participants_screen.dart';
import 'package:eventkuy/services/mock_api_service.dart';

const _organizer = AppUser(
  id: 'a14d6633-bdd9-4af6-a012-cda59d8cc9fa',
  name: 'Organizer Demo',
  email: 'eventkuy.organizer@gmail.com',
  role: 'organizer',
);

const _soundEventId = '11111111-1111-4111-8111-000000000001';
const _uiuxEventId = '11111111-1111-4111-8111-000000000006';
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
      home: OrganizerParticipantsScreen(api: api),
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

Future<void> _pumpScreen(
  WidgetTester tester, {
  required MockApiService api,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final events = await _loadEvents(tester, api);
  await tester.pumpWidget(_app(events: events, api: api));
  await tester.pumpAndSettle();
}

class _FailingApi extends MockApiService {
  bool failing = true;

  @override
  Future<List<OrganizerTransaction>> fetchOrganizerTransactions() async {
    if (failing) throw StateError('Server peserta sedang bermasalah.');
    return super.fetchOrganizerTransactions();
  }
}

void main() {
  testWidgets('menampilkan peserta, data pembeli, dan status check-in', (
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

    expect(find.text('Andi Pratama'), findsNWidgets(2));
    expect(find.text('andi@example.com'), findsNWidgets(2));
    expect(find.text('081234567890'), findsNWidgets(2));
    expect(find.text('Sound of Tomorrow'), findsNWidgets(2));
    expect(find.text('Hadir'), findsOneWidget);
    expect(find.text('Terdaftar'), findsOneWidget);
    expect(find.text('2 peserta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('peserta dari event organizer lain tidak ditampilkan', (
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

    expect(find.text('Budi Santoso'), findsNothing);
    expect(find.text('Belum ada peserta'), findsOneWidget);
  });

  testWidgets('pencarian menyaring nama dan kode tiket', (tester) async {
    final api = MockApiService();
    await tester.runAsync(() async {
      await api.checkout(
        eventId: _soundEventId,
        buyerName: 'Andi Pratama',
        buyerEmail: 'andi@example.com',
        buyerPhone: '081234567890',
      );
      await api.checkout(
        eventId: _uiuxEventId,
        buyerName: 'Sinta Dewi',
        buyerEmail: 'sinta@example.com',
        buyerPhone: '081298765432',
      );
    });

    await _pumpScreen(tester, api: api);

    await tester.enterText(
      find.byKey(const ValueKey('participants-search')),
      'sinta',
    );
    await tester.pump();

    expect(find.text('Sinta Dewi'), findsOneWidget);
    expect(find.text('Andi Pratama'), findsNothing);
    expect(find.text('1 peserta'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('participants-search')),
      'tidak-ada',
    );
    await tester.pump();

    expect(find.text('Tidak ada peserta yang cocok'), findsOneWidget);
  });

  testWidgets('filter event membatasi daftar peserta', (tester) async {
    final api = MockApiService();
    await tester.runAsync(() async {
      await api.checkout(
        eventId: _soundEventId,
        buyerName: 'Andi Pratama',
        buyerEmail: 'andi@example.com',
        buyerPhone: '081234567890',
      );
      await api.checkout(
        eventId: _uiuxEventId,
        buyerName: 'Sinta Dewi',
        buyerEmail: 'sinta@example.com',
        buyerPhone: '081298765432',
      );
    });

    await _pumpScreen(tester, api: api);

    await tester.tap(find.byKey(const ValueKey('participants-event-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('UI/UX Design Workshop').last);
    await tester.pumpAndSettle();

    expect(find.text('Sinta Dewi'), findsOneWidget);
    expect(find.text('Andi Pratama'), findsNothing);
    expect(find.text('1 peserta'), findsOneWidget);
  });

  testWidgets('kegagalan memuat menampilkan pesan dan tombol coba lagi', (
    tester,
  ) async {
    final api = _FailingApi();
    await _pumpScreen(tester, api: api);

    expect(find.text('Gagal memuat peserta'), findsOneWidget);
    expect(find.text('Server peserta sedang bermasalah.'), findsOneWidget);

    api.failing = false;
    await tester.tap(find.byKey(const ValueKey('participants-retry')));
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat peserta'), findsNothing);
    expect(find.text('Belum ada peserta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
