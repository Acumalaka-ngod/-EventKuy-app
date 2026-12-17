import 'package:flutter_test/flutter_test.dart';

import 'package:eventkuy/providers/event_provider.dart';
import 'package:eventkuy/services/mock_api_service.dart';

void main() {
  test('allEvents mengabaikan filter pencarian dan kategori', () async {
    final provider = EventProvider(api: MockApiService());
    await provider.loadEvents();

    provider.setQuery('photography');
    provider.setCategory('Workshop');

    expect(provider.events, hasLength(1));
    expect(provider.events.single.title, 'Photography Workshop');
    expect(provider.allEvents, hasLength(7));
  });

  test(
    'resetFilters mengosongkan query dan mengembalikan kategori Semua',
    () async {
      final provider = EventProvider(api: MockApiService());
      await provider.loadEvents();

      provider.setQuery('sound');
      provider.setCategory('Konser');
      provider.resetFilters();

      expect(provider.query, isEmpty);
      expect(provider.category, 'Semua');
      expect(provider.events, hasLength(7));
    },
  );
}
