import 'package:flutter_test/flutter_test.dart';

import 'package:eventkuy/models/organizer_transaction.dart';
import 'package:eventkuy/services/mock_api_service.dart';

const _soundEventId = '11111111-1111-4111-8111-000000000001';

void main() {
  test('checkout mock terbaca sebagai transaksi organizer lengkap', () async {
    final api = MockApiService();

    final checkout = await api.checkout(
      eventId: _soundEventId,
      qty: 2,
      buyerName: 'Andi Pratama',
      buyerEmail: 'andi.pratama@example.com',
      buyerPhone: '081234567890',
    );

    final transactions = await api.fetchOrganizerTransactions();

    expect(transactions, hasLength(2));
    expect(transactions.first.eventId, _soundEventId);
    expect(transactions.first.eventTitle, 'Sound of Tomorrow');
    expect(transactions.first.buyerName, 'Andi Pratama');
    expect(transactions.first.buyerEmail, 'andi.pratama@example.com');
    expect(transactions.first.buyerPhone, '081234567890');
    expect(transactions.first.subtotal, 750000);
    expect(transactions.first.adminFee, 2500);
    expect(transactions.first.total, 752500);
    expect(transactions.first.ticketStatus, 'paid');
    expect(transactions.first.isSold, isTrue);
    expect(transactions.first.isCheckedIn, isFalse);
    expect(
      transactions.map((t) => t.ticketCode).toSet(),
      checkout.tickets.map((t) => t.code).toSet(),
    );
  });

  test('check-in mengisi checkedInAt dan status tiket organizer', () async {
    final api = MockApiService();
    final checkout = await api.checkout(
      eventId: _soundEventId,
      buyerName: 'Andi Pratama',
      buyerEmail: 'andi.pratama@example.com',
      buyerPhone: '081234567890',
    );

    await api.checkIn(checkout.tickets.single.code);
    final transaction = (await api.fetchOrganizerTransactions()).single;

    expect(transaction.ticketStatus, 'checked_in');
    expect(transaction.isCheckedIn, isTrue);
    expect(transaction.checkedInAt, isNotNull);
  });

  test('model memakai transaction_id dan transaction_status dari RPC', () {
    final transaction = OrganizerTransaction.fromJson({
      'transaction_id': 'trx-1',
      'event_id': 'event-1',
      'event_title': 'Konser Kampus',
      'ticket_code': 'EVK-1',
      'ticket_status': 'checked_in',
      'buyer_name': 'Siti',
      'buyer_email': 'siti@example.com',
      'buyer_phone': '0812',
      'subtotal': 100000,
      'admin_fee': 2500,
      'discount': 10000,
      'total': 92500,
      'payment_method': 'GoPay',
      'transaction_status': 'paid',
      'created_at': '2026-01-01T10:00:00Z',
      'paid_at': '2026-01-01T10:01:00Z',
      'checked_in_at': '2026-01-02T09:00:00Z',
    });

    expect(transaction.id, 'trx-1');
    expect(transaction.status, 'paid');
    expect(transaction.ticketRevenue, 90000);
    expect(transaction.checkedInAt, isNotNull);
  });
}
