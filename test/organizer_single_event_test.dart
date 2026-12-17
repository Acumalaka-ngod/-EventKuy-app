import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:eventkuy/core/errors.dart';
import 'package:eventkuy/core/organizer_rules.dart';
import 'package:eventkuy/core/theme.dart';
import 'package:eventkuy/models/event.dart';
import 'package:eventkuy/models/event_draft.dart';
import 'package:eventkuy/models/user.dart';
import 'package:eventkuy/providers/auth_provider.dart';
import 'package:eventkuy/providers/event_provider.dart';
import 'package:eventkuy/providers/ticket_provider.dart';
import 'package:eventkuy/screens/organizer/organizer_dashboard_screen.dart';
import 'package:eventkuy/screens/organizer/organizer_event_editor_screen.dart';
import 'package:eventkuy/services/api_service.dart';
import 'package:eventkuy/services/mock_api_service.dart';

const _organizer = AppUser(
  id: 'a14d6633-bdd9-4af6-a012-cda59d8cc9fa',
  name: 'Organizer Demo',
  email: 'eventkuy.organizer@gmail.com',
  role: 'organizer',
);

const _newOrganizer = AppUser(
  id: 'org-baru',
  name: 'Organizer Baru',
  email: 'baru@example.com',
  role: 'organizer',
);

const _organizerId = 'a14d6633-bdd9-4af6-a012-cda59d8cc9fa';
const _soundEventId = '11111111-1111-4111-8111-000000000001';

EventDraft _draft({String title = 'Konser Kampus'}) {
  return EventDraft(
    title: title,
    description: 'Konser musik mahasiswa dengan bintang tamu lokal.',
    date: DateTime(2026, 11, 20),
    location: 'Auditorium Kampus, Bandung',
    price: 75000,
    quota: 500,
    category: 'Konser',
    timeRange: '18:00 - 22:00',
  );
}

Matcher _throwsStateErrorWith(String message) {
  return throwsA(
    isA<StateError>().having((error) => error.message, 'message', message),
  );
}

class _CountingCreateApi extends MockApiService {
  _CountingCreateApi({super.organizerId});

  int createCalls = 0;

  @override
  Future<Event> createEvent(EventDraft draft) {
    createCalls += 1;
    return super.createEvent(draft);
  }
}

Future<EventProvider> _loadedProvider(MockApiService api) async {
  final provider = EventProvider(api: api);
  await provider.loadEvents();
  return provider;
}

Future<void> _pumpDashboard(
  WidgetTester tester, {
  required EventKuyApi api,
  required AppUser user,
  required EventProvider events,
}) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(initialUser: user),
        ),
        ChangeNotifierProvider<EventProvider>.value(value: events),
        ChangeNotifierProvider<TicketProvider>(
          create: (_) => TicketProvider(api: api, pollInterval: null),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: OrganizerDashboardScreen(api: api),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpEditor(
  WidgetTester tester, {
  required MockApiService api,
  required EventProvider events,
  Event? event,
}) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(initialUser: _organizer),
        ),
        ChangeNotifierProvider<EventProvider>.value(value: events),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: OrganizerEventEditorScreen(event: event),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _fillCreateForm(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const ValueKey('event-editor-title')),
    'Konser Kampus',
  );
  await tester.enterText(
    find.byKey(const ValueKey('event-editor-description')),
    'Konser musik mahasiswa dengan bintang tamu lokal.',
  );
  await tester.enterText(
    find.byKey(const ValueKey('event-editor-location')),
    'Auditorium Kampus, Bandung',
  );
  await tester.enterText(
    find.byKey(const ValueKey('event-editor-price')),
    '75000',
  );
  await tester.enterText(
    find.byKey(const ValueKey('event-editor-quota')),
    '500',
  );
}

void main() {
  group('organizer_rules', () {
    test('batas satu event dan pesan bersama', () {
      expect(maxEventsPerOrganizer, 1);
      expect(
        organizerEventLimitMessage,
        'Setiap organizer hanya dapat memiliki satu event. '
        'Ubah atau hapus event yang sudah ada.',
      );
    });
  });

  group('friendlyError', () {
    test('23505 index batas organizer menjadi pesan batas', () {
      final error = PostgrestException(
        message:
            'duplicate key value violates unique constraint '
            '"events_one_per_organizer_idx"',
        code: '23505',
      );

      expect(friendlyError(error), organizerEventLimitMessage);
    });

    test('23505 constraint lain tetap memakai pesan umum', () {
      final error = PostgrestException(
        message:
            'duplicate key value violates unique constraint '
            '"tickets_user_id_event_id_key"',
        code: '23505',
      );

      expect(friendlyError(error), 'Data sudah ada.');
    });
  });

  group('MockApiService batas satu event', () {
    test('createEvent kedua untuk organizer yang sama ditolak', () async {
      final api = MockApiService(organizerId: 'org-1');
      final created = await api.createEvent(_draft());

      expect(created.organizerId, 'org-1');
      final countAfterFirst = (await api.fetchEvents()).length;

      await expectLater(
        api.createEvent(_draft(title: 'Event Kedua')),
        _throwsStateErrorWith(organizerEventLimitMessage),
      );
      expect((await api.fetchEvents()).length, countAfterFirst);
    });

    test('updateEvent tetap berjalan setelah batas tercapai', () async {
      final api = MockApiService(organizerId: 'org-1');
      final created = await api.createEvent(_draft());
      await expectLater(
        api.createEvent(_draft(title: 'Event Kedua')),
        throwsA(isA<StateError>()),
      );

      final updated = await api.updateEvent(
        created.id,
        _draft(title: 'Judul Diperbarui'),
      );

      expect(updated.title, 'Judul Diperbarui');
    });

    test(
      'deleteEvent tanpa tiket menghapus event dan membebaskan slot',
      () async {
        final api = MockApiService(organizerId: 'org-1');
        final created = await api.createEvent(_draft());

        await api.deleteEvent(created.id);
        expect(
          (await api.fetchEvents()).any((event) => event.id == created.id),
          isFalse,
        );

        final recreated = await api.createEvent(
          _draft(title: 'Event Pengganti'),
        );
        expect(recreated.title, 'Event Pengganti');
        expect(recreated.organizerId, 'org-1');
      },
    );

    test('deleteEvent event bertiket ditolak', () async {
      final api = MockApiService();
      await api.checkout(eventId: _soundEventId, qty: 1);

      await expectLater(
        api.deleteEvent(_soundEventId),
        _throwsStateErrorWith(
          'Event yang sudah memiliki tiket tidak dapat dihapus.',
        ),
      );
      expect(
        (await api.fetchEvents()).any((event) => event.id == _soundEventId),
        isTrue,
      );
    });

    test('deleteEvent event tidak ditemukan ditolak', () async {
      final api = MockApiService();

      await expectLater(
        api.deleteEvent('tidak-ada'),
        _throwsStateErrorWith('Event tidak ditemukan.'),
      );
    });
  });

  group('EventProvider batas satu event', () {
    test(
      'ownedEventCount dan canCreateEvent menghitung event milik user',
      () async {
        final provider = EventProvider(api: MockApiService());
        await provider.loadEvents();

        expect(provider.ownedEventCount(_organizerId), 2);
        expect(provider.ownedEventCount('user-tanpa-event'), 0);
        expect(provider.canCreateEvent(_organizerId), isFalse);
        expect(provider.canCreateEvent('user-tanpa-event'), isTrue);
        expect(provider.canCreateEvent(null), isFalse);
      },
    );

    test('deleteEvent memperbarui daftar lokal', () async {
      final provider = EventProvider(api: MockApiService());
      await provider.loadEvents();
      final before = provider.ownedEventCount(_organizerId);

      await provider.deleteEvent(_soundEventId);

      expect(provider.eventById(_soundEventId), isNull);
      expect(provider.ownedEventCount(_organizerId), before - 1);
    });

    test('alur lengkap: buat, tolak kedua, ubah, hapus, buat lagi', () async {
      final provider = EventProvider(
        api: MockApiService(organizerId: 'org-baru'),
      );
      await provider.loadEvents();

      final first = await provider.saveEvent(draft: _draft());
      expect(provider.ownedEventCount('org-baru'), 1);
      expect(provider.canCreateEvent('org-baru'), isFalse);

      final countBefore = provider.events.length;
      await expectLater(
        provider.saveEvent(draft: _draft(title: 'Event Kedua')),
        _throwsStateErrorWith(organizerEventLimitMessage),
      );
      expect(provider.events.length, countBefore);

      final updated = await provider.saveEvent(
        eventId: first.id,
        draft: _draft(title: 'Judul Baru'),
      );
      expect(updated.title, 'Judul Baru');
      expect(provider.eventById(first.id)?.title, 'Judul Baru');

      await provider.deleteEvent(first.id);
      expect(provider.eventById(first.id), isNull);
      expect(provider.ownedEventCount('org-baru'), 0);
      expect(provider.canCreateEvent('org-baru'), isTrue);

      final second = await provider.saveEvent(
        draft: _draft(title: 'Event Pengganti'),
      );
      expect(provider.eventById(second.id)?.title, 'Event Pengganti');
      expect(provider.ownedEventCount('org-baru'), 1);
    });
  });

  group('Widget dashboard batas satu event', () {
    testWidgets('menyembunyikan Buat Event Baru dan menampilkan batas', (
      tester,
    ) async {
      final api = MockApiService();
      final events = (await tester.runAsync(() => _loadedProvider(api)))!;

      await _pumpDashboard(tester, api: api, user: _organizer, events: events);

      expect(find.text('Sound of Tomorrow'), findsOneWidget);
      expect(find.text('Buat Event Baru'), findsNothing);
      expect(find.text('Maksimal 1 event'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'organizer tanpa event melihat tombol buat dan membuka editor',
      (tester) async {
        final api = MockApiService(organizerId: _newOrganizer.id);
        final events = (await tester.runAsync(() => _loadedProvider(api)))!;

        await _pumpDashboard(
          tester,
          api: api,
          user: _newOrganizer,
          events: events,
        );

        expect(find.text('Belum ada event yang dikelola'), findsOneWidget);
        expect(find.text('Buat Event Baru'), findsOneWidget);

        await tester.tap(find.text('Buat Event Baru'));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('event-editor-save')), findsOneWidget);
        expect(find.text('Buat Event Baru'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Widget editor batas satu event', () {
    testWidgets('mode buat ditolak saat organizer sudah punya event', (
      tester,
    ) async {
      final api = _CountingCreateApi(organizerId: _organizer.id);
      final events = (await tester.runAsync(() => _loadedProvider(api)))!;
      final before = events.events.length;

      await _pumpEditor(tester, api: api, events: events);
      await _fillCreateForm(tester);
      await tester.ensureVisible(
        find.byKey(const ValueKey('event-editor-save')),
      );
      await tester.tap(find.byKey(const ValueKey('event-editor-save')));
      await tester.pump();

      expect(find.text(organizerEventLimitMessage), findsOneWidget);
      expect(api.createCalls, 0);
      expect(events.events.length, before);
      expect(tester.takeException(), isNull);
    });

    testWidgets('event tanpa tiket bisa dihapus dari editor lewat dashboard', (
      tester,
    ) async {
      final api = MockApiService();
      final events = (await tester.runAsync(() => _loadedProvider(api)))!;

      await _pumpDashboard(tester, api: api, user: _organizer, events: events);
      await tester.tap(find.text('Sound of Tomorrow'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Event'), findsOneWidget);
      expect(find.byKey(const ValueKey('event-editor-delete')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('event-editor-delete')));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Event?'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('event-editor-delete-confirm')),
      );
      await tester.pumpAndSettle();

      expect(events.eventById(_soundEventId), isNull);
      expect(find.text('Sound of Tomorrow'), findsNothing);
      expect(find.text('Event berhasil dihapus.'), findsOneWidget);
      expect(find.text('Maksimal 1 event'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('event bertiket tetap tidak bisa dihapus', (tester) async {
      final api = MockApiService();
      await api.checkout(eventId: _soundEventId, qty: 1);
      final events = (await tester.runAsync(() => _loadedProvider(api)))!;
      final event = events.eventById(_soundEventId)!;

      await _pumpEditor(tester, api: api, events: events, event: event);
      await tester.tap(find.byKey(const ValueKey('event-editor-delete')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('event-editor-delete-confirm')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Event yang sudah memiliki tiket tidak dapat dihapus.'),
        findsOneWidget,
      );
      expect(events.eventById(_soundEventId), isNotNull);
      expect(find.text('Edit Event'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('mode buat tidak menampilkan tombol hapus', (tester) async {
      final api = MockApiService(organizerId: _newOrganizer.id);
      final events = (await tester.runAsync(() => _loadedProvider(api)))!;

      await _pumpEditor(tester, api: api, events: events);

      expect(find.byKey(const ValueKey('event-editor-delete')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
