import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../models/event.dart';
import '../../models/organizer_transaction.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../services/api_service.dart';
import '../../services/supabase_api.dart';

/// Daftar peserta event milik organizer yang sedang login.
///
/// Sumber data adalah RPC `organizer_transactions()`; transaksi disaring lagi
/// ke event milik organizer agar data mock/legacy tidak bocor antar-akun.
class OrganizerParticipantsScreen extends StatefulWidget {
  const OrganizerParticipantsScreen({super.key, this.api});

  /// Diisi pada test supaya tidak menyentuh Supabase.
  final EventKuyApi? api;

  @override
  State<OrganizerParticipantsScreen> createState() =>
      _OrganizerParticipantsScreenState();
}

class _OrganizerParticipantsScreenState
    extends State<OrganizerParticipantsScreen> {
  late final EventKuyApi _api = widget.api ?? SupabaseApi();

  List<OrganizerTransaction> _participants = const [];
  List<Event> _events = const [];
  bool _loading = true;
  String? _error;
  String _query = '';
  String _eventFilter = 'all';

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
        _participants = const [];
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
      final participants =
          transactions
              .where(
                (transaction) =>
                    ownedIds.contains(transaction.eventId) &&
                    transaction.isSold,
              )
              .toList()
            ..sort((a, b) {
              final aDate = a.paidAt ?? a.createdAt;
              final bDate = b.paidAt ?? b.createdAt;
              return bDate.compareTo(aDate);
            });

      setState(() {
        _participants = participants;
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

  List<OrganizerTransaction> get _filtered {
    final query = _query.trim().toLowerCase();
    return _participants
        .where((transaction) {
          if (_eventFilter != 'all' && transaction.eventId != _eventFilter) {
            return false;
          }
          if (query.isEmpty) return true;
          return transaction.buyerName.toLowerCase().contains(query) ||
              transaction.buyerEmail.toLowerCase().contains(query) ||
              transaction.buyerPhone.toLowerCase().contains(query) ||
              transaction.ticketCode.toLowerCase().contains(query) ||
              transaction.eventTitle.toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.canvas,
      appBar: AppBar(
        title: const Text('Peserta'),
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
    if (_loading && _participants.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _participants.isEmpty) {
      return _ErrorState(message: _error!, onRetry: _load);
    }
    if (_participants.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          key: const ValueKey('participants-empty'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 100, 24, 32),
          children: const [
            _EmptyState(
              title: 'Belum ada peserta',
              message: 'Tiket yang sudah dibeli akan muncul di sini.',
            ),
          ],
        ),
      );
    }

    final filtered = _filtered;
    return Column(
      children: [
        _buildFilters(filtered.length),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: filtered.isEmpty
                ? ListView(
                    key: const ValueKey('participants-filtered-empty'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
                    children: const [
                      _EmptyState(
                        title: 'Tidak ada peserta yang cocok',
                        message: 'Ubah kata kunci atau filter event.',
                      ),
                    ],
                  )
                : ListView.separated(
                    key: const ValueKey('participants-list'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) =>
                        _ParticipantCard(transaction: filtered[index]),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Column(
        children: [
          TextField(
            key: const ValueKey('participants-search'),
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Cari nama, email, atau kode tiket',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppTheme.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppTheme.border),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: const ValueKey('participants-event-filter'),
                  initialValue: _eventFilter,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Event',
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppTheme.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppTheme.border),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: 'all',
                      child: Text('Semua event'),
                    ),
                    ..._events.map(
                      (event) => DropdownMenuItem(
                        value: event.id,
                        child: Text(
                          event.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _eventFilter = value);
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$count peserta',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ParticipantCard extends StatelessWidget {
  const _ParticipantCard({required this.transaction});

  final OrganizerTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final name = transaction.buyerName.trim().isEmpty
        ? 'Pembeli tanpa nama'
        : transaction.buyerName.trim();
    final initial = name.characters.first.toUpperCase();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppTheme.violetSoft,
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  transaction.buyerEmail.isEmpty
                      ? 'Email tidak tercatat'
                      : transaction.buyerEmail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.textMuted,
                  ),
                ),
                if (transaction.buyerPhone.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    transaction.buyerPhone,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _MetaChip(
                      icon: Icons.event_rounded,
                      label: transaction.eventTitle,
                    ),
                    _MetaChip(
                      icon: Icons.confirmation_number_rounded,
                      label: transaction.ticketCode,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  transaction.isCheckedIn && transaction.checkedInAt != null
                      ? 'Check-in ${_formatDateTime(transaction.checkedInAt!)}'
                      : 'Belum check-in',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: transaction.isCheckedIn
                        ? AppTheme.green
                        : AppTheme.textFaint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _StatusChip(checkedIn: transaction.isCheckedIn),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.surfaceMuted,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.textFaint),
          const SizedBox(width: 4),
          Flexible(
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
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.checkedIn});

  final bool checkedIn;

  @override
  Widget build(BuildContext context) {
    final color = checkedIn ? AppTheme.green : AppTheme.amber;
    final background = checkedIn ? AppTheme.greenSoft : AppTheme.amberSoft;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        checkedIn ? 'Hadir' : 'Terdaftar',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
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
              'Gagal memuat peserta',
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
              key: const ValueKey('participants-retry'),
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
        const Icon(Icons.groups_rounded, size: 46, color: AppTheme.textGrey),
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

String _formatDateTime(DateTime date) {
  try {
    return DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(date);
  } catch (_) {
    return DateFormat('d MMM yyyy, HH:mm').format(date);
  }
}
