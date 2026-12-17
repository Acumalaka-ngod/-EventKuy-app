/// Model Ticket — mirror tabel `public.tickets` di Supabase.
/// status: pending | paid | checked_in
class Ticket {
  final String code;
  final String eventId;
  final String eventTitle;
  final String status;

  /// Waktu check-in tercatat di server. Null bila tiket belum dipindai.
  final DateTime? checkedInAt;

  const Ticket({
    required this.code,
    required this.eventId,
    required this.eventTitle,
    required this.status,
    this.checkedInAt,
  });

  Ticket copyWith({String? status, DateTime? checkedInAt}) {
    return Ticket(
      code: code,
      eventId: eventId,
      eventTitle: eventTitle,
      status: status ?? this.status,
      checkedInAt: checkedInAt ?? this.checkedInAt,
    );
  }

  factory Ticket.fromJson(Map<String, dynamic> json) {
    final rawCheckIn = json['checked_in_at']?.toString();
    return Ticket(
      code: json['code'] as String,
      eventId: json['event_id'].toString(),
      eventTitle: json['event_title'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      checkedInAt: rawCheckIn == null || rawCheckIn.isEmpty
          ? null
          : DateTime.tryParse(rawCheckIn)?.toLocal(),
    );
  }
}
