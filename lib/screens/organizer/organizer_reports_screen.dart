import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../models/event.dart';
import '../../models/organizer_transaction.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../services/api_service.dart';
import '../../services/supabase_api.dart';

/// Ringkasan penjualan dan check-in untuk semua event milik organizer.
class OrganizerReportsScreen extends StatefulWidget {
  const OrganizerReportsScreen({super.key, this.api});

  /// Diisi pada test supaya tidak menyentuh Supabase.
  final EventKuyApi? api;

  @override
  State<OrganizerReportsScreen> createState() => _OrganizerReportsScreenState();
}

class _OrganizerReportsScreenState extends State<OrganizerReportsScreen> {
  late final EventKuyApi _api = widget.api ?? SupabaseApi();

  List<OrganizerTransaction> _transactions = const [];
  List<Event> _events = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;

    final user = context.read<AuthProvider>().user;
    final allEvents = context.read<EventProvider>().allEvents;
    final owned = user == null
        ? <Event>[]
        : allEvents.where((event) => event.organizerId == user.id).toList();

    if (owned.isEmpty) {
      setState(() {
        _transactions = const [];
        _events = const [];
        _loading = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final transactions = await _api.fetchOrganizerTransactions();
      if (!mounted) return;

      final ownedIds = owned.map((event) => event.id).toSet();
      final sold = transactions
          .where(
            (transaction) =>
                ownedIds.contains(transaction.eventId) && transaction.isSold,
          )
          .toList(growable: false);

      setState(() {
        _transactions = sold;
        _events = owned;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = friendlyError(error);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.canvas,
      appBar: AppBar(
        title: const Text('Laporan'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: _buildBody(),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _transactions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _transactions.isEmpty) {
      return _ErrorState(message: _error!, onRetry: _load);
    }
    if (_transactions.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          key: const ValueKey('reports-empty'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 100, 24, 32),
          children: const [
            _EmptyState(
              title: 'Belum ada penjualan',
              message:
                  'Laporan tiket terjual, check-in, dan pendapatan akan '
                  'muncul setelah ada tiket yang dibeli.',
            ),
          ],
        ),
      );
    }

    final sold = _transactions.length;
    final checkedIn = _transactions.where((t) => t.isCheckedIn).length;
    final rate = sold == 0 ? 0.0 : checkedIn / sold * 100;
    final revenue = _transactions.fold<double>(
      0,
      (sum, transaction) => sum + transaction.ticketRevenue,
    );
    final totalPaid = _transactions.fold<double>(
      0,
      (sum, transaction) => sum + transaction.total,
    );
    final summaries = _buildEventSummaries();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        key: const ValueKey('reports-list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const Text(
            'Ringkasan',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _MetricCard(
                    width: cardWidth,
                    valueKey: const ValueKey('report-sold'),
                    label: 'Tiket Terjual',
                    value: '$sold',
                    icon: Icons.confirmation_number_rounded,
                    color: AppTheme.accentAmber,
                  ),
                  _MetricCard(
                    width: cardWidth,
                    valueKey: const ValueKey('report-checkin'),
                    label: 'Check-in',
                    value: '$checkedIn',
                    icon: Icons.how_to_reg_rounded,
                    color: AppTheme.accentEmerald,
                  ),
                  _MetricCard(
                    width: cardWidth,
                    valueKey: const ValueKey('report-rate'),
                    label: 'Tingkat Check-in',
                    value: _formatPercent(rate),
                    icon: Icons.percent_rounded,
                    color: AppTheme.primary,
                  ),
                  _MetricCard(
                    width: cardWidth,
                    valueKey: const ValueKey('report-revenue'),
                    label: 'Pendapatan Tiket',
                    value: formatRp(revenue.round()),
                    icon: Icons.savings_rounded,
                    color: AppTheme.accentEmerald,
                  ),
                  _MetricCard(
                    width: constraints.maxWidth,
                    valueKey: const ValueKey('report-total'),
                    label: 'Total Dibayar Pembeli',
                    value: formatRp(totalPaid.round()),
                    icon: Icons.payments_rounded,
                    color: AppTheme.primary,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          const Text(
            'Pendapatan tiket = subtotal − diskon, belum termasuk biaya admin. '
            'Total dibayar pembeli sudah termasuk biaya admin.',
            style: TextStyle(
              fontSize: 10.5,
              height: 1.5,
              color: AppTheme.textFaint,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Rincian per Event',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 10),
          ...summaries.map(
            (summary) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _EventReportCard(summary: summary),
            ),
          ),
        ],
      ),
    );
  }

  List<_EventSummary> _buildEventSummaries() {
    final byId = <String, _EventSummary>{};
    for (final transaction in _transactions) {
      final summary = byId.putIfAbsent(
        transaction.eventId,
        () => _EventSummary(
          eventId: transaction.eventId,
          title: _eventTitle(transaction),
        ),
      );
      summary.sold += 1;
      if (transaction.isCheckedIn) summary.checkedIn += 1;
      summary.revenue += transaction.ticketRevenue;
    }

    final list = byId.values.toList()
      ..sort((a, b) => b.revenue.compareTo(a.revenue));
    return list;
  }

  String _eventTitle(OrganizerTransaction transaction) {
    if (transaction.eventTitle.trim().isNotEmpty) {
      return transaction.eventTitle.trim();
    }
    for (final event in _events) {
      if (event.id == transaction.eventId) return event.title;
    }
    return 'Event tanpa judul';
  }
}

class _EventSummary {
  _EventSummary({required this.eventId, required this.title});

  final String eventId;
  final String title;
  int sold = 0;
  int checkedIn = 0;
  double revenue = 0;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.width,
    required this.valueKey,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final double width;
  final Key valueKey;
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                key: valueKey,
                maxLines: 1,
                style: const TextStyle(
                  fontFamily: AppTheme.headingFont,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventReportCard extends StatelessWidget {
  const _EventReportCard({required this.summary});

  final _EventSummary summary;

  @override
  Widget build(BuildContext context) {
    final rate = summary.sold == 0 ? 0.0 : summary.checkedIn / summary.sold;

    return Container(
      key: ValueKey('report-event-${summary.eventId}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  summary.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                formatRp(summary.revenue.round()),
                style: const TextStyle(
                  fontFamily: AppTheme.headingFont,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${summary.sold} terjual · ${summary.checkedIn} check-in',
            style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: rate.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: AppTheme.surfaceMuted,
              color: AppTheme.accentEmerald,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Tingkat check-in ${_formatPercent(rate * 100)}',
            style: const TextStyle(fontSize: 10.5, color: AppTheme.textFaint),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 42, color: AppTheme.red),
            const SizedBox(height: 12),
            const Text(
              'Gagal memuat laporan',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                height: 1.5,
                color: AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const ValueKey('reports-retry'),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.bar_chart_rounded, size: 46, color: AppTheme.textGrey),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            height: 1.5,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }
}

String _formatPercent(double value) {
  if (value.isNaN || value.isInfinite) return '0%';
  final decimals = value == value.roundToDouble() ? 0 : 1;
  return '${value.toStringAsFixed(decimals)}%';
}
