/// Satu baris transaksi event milik organizer.
///
/// Dibentuk dari RPC `organizer_transactions()` yang menggabungkan
/// `transactions`, `events`, dan `tickets`. Data pembeli hanya boleh dibaca
/// organizer pemilik event; filter kepemilikan dilakukan di server.
class OrganizerTransaction {
  final String id;
  final String eventId;
  final String eventTitle;
  final String ticketCode;
  final String ticketStatus;
  final String buyerName;
  final String buyerEmail;
  final String buyerPhone;
  final double subtotal;
  final double adminFee;
  final double discount;
  final double total;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final DateTime? paidAt;
  final DateTime? checkedInAt;

  const OrganizerTransaction({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.ticketCode,
    required this.ticketStatus,
    required this.buyerName,
    required this.buyerEmail,
    required this.buyerPhone,
    required this.subtotal,
    required this.adminFee,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.paidAt,
    this.checkedInAt,
  });

  /// Tiket yang benar-benar terjual (bukan pending).
  bool get isSold => ticketStatus == 'paid' || ticketStatus == 'checked_in';

  bool get isCheckedIn => ticketStatus == 'checked_in';

  /// Pendapatan tiket untuk organizer: subtotal dikurangi diskon.
  /// Biaya admin tidak dihitung sebagai pendapatan organizer.
  double get ticketRevenue => (subtotal - discount).clamp(0, double.infinity);

  factory OrganizerTransaction.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(Object? value) {
      final text = value?.toString();
      if (text == null || text.isEmpty) return null;
      return DateTime.tryParse(text)?.toLocal();
    }

    return OrganizerTransaction(
      id: json['transaction_id']?.toString() ?? json['id']?.toString() ?? '',
      eventId: json['event_id']?.toString() ?? '',
      eventTitle: json['event_title'] as String? ?? '',
      ticketCode: json['ticket_code'] as String? ?? '',
      ticketStatus: json['ticket_status'] as String? ?? 'pending',
      buyerName: json['buyer_name'] as String? ?? '',
      buyerEmail: json['buyer_email'] as String? ?? '',
      buyerPhone: json['buyer_phone'] as String? ?? '',
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      adminFee: (json['admin_fee'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      paymentMethod: json['payment_method'] as String? ?? '-',
      status:
          json['transaction_status'] as String? ??
          json['status'] as String? ??
          'pending',
      createdAt: parseDate(json['created_at']) ?? DateTime.now(),
      paidAt: parseDate(json['paid_at']),
      checkedInAt: parseDate(json['checked_in_at']),
    );
  }
}
