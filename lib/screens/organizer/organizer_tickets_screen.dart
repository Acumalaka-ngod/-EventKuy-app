import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/errors.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../models/event.dart';
import '../../models/event_draft.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../widgets/event_card.dart' show venueOf;

/// Daftar event organizer dengan ringkasan tiket terjual dan kuota.
///
/// Perubahan kuota memakai [EventProvider.saveEvent] agar aturan backend
/// (kuota tidak boleh lebih kecil dari tiket terjual) tetap berlaku.
class OrganizerTicketsScreen extends StatelessWidget {
  const OrganizerTicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<EventProvider>();
    final user = auth.user;
    final owned = user == null
        ? <Event>[]
        : provider.allEvents
              .where((event) => event.organizerId == user.id)
              .toList();

    return Scaffold(
      backgroundColor: AppTheme.canvas,
      appBar: AppBar(
        title: const Text('Tiket & Kuota'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: provider.loading
                ? null
                : () => provider.loadEvents(force: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: _buildBody(context, provider, owned),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    EventProvider provider,
    List<Event> owned,
  ) {
    if (provider.loading && provider.allEvents.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null && owned.isEmpty) {
      return _ErrorState(
        message: provider.error!,
        onRetry: () => provider.loadEvents(force: true),
      );
    }
    if (owned.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => provider.loadEvents(force: true),
        child: ListView(
          key: const ValueKey('tickets-empty'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 100, 24, 32),
          children: const [_EmptyState()],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadEvents(force: true),
      child: ListView(
        key: const ValueKey('tickets-list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          if (provider.error != null) ...[
            _ErrorBanner(
              message: provider.error!,
              onRetry: () => provider.loadEvents(force: true),
            ),
            const SizedBox(height: 12),
          ],
          const Text(
            'Kuota tiket',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Isi 0 untuk tiket tanpa batas. Kuota terbatas tidak boleh lebih '
            'kecil dari jumlah tiket yang sudah terjual.',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 14),
          ...owned.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _EventQuotaCard(event: event),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventQuotaCard extends StatelessWidget {
  const _EventQuotaCard({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final unlimited = event.quota <= 0;
    final progress = unlimited
        ? null
        : (event.sold / event.quota).clamp(0.0, 1.0);

    return Container(
      key: ValueKey('quota-card-${event.id}'),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${formatTanggal(event.date)} · '
                      '${venueOf(event.location)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                formatRp(event.price),
                style: const TextStyle(
                  fontFamily: AppTheme.headingFont,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  unlimited
                      ? '${event.sold} terjual · tanpa batas'
                      : '${event.sold} terjual · ${event.quota} kuota',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted,
                  ),
                ),
              ),
              TextButton.icon(
                key: ValueKey('quota-button-${event.id}'),
                onPressed: () => _openDialog(context),
                icon: const Icon(Icons.tune_rounded, size: 17),
                label: const Text('Atur Kuota'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  foregroundColor: AppTheme.primary,
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: 2),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: AppTheme.surfaceMuted,
                color: progress >= 1 ? AppTheme.red : AppTheme.accentEmerald,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openDialog(BuildContext context) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => _QuotaDialog(event: event),
    );
    if (updated == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Kuota event diperbarui.')));
    }
  }
}

class _QuotaDialog extends StatefulWidget {
  const _QuotaDialog({required this.event});

  final Event event;

  @override
  State<_QuotaDialog> createState() => _QuotaDialogState();
}

class _QuotaDialogState extends State<_QuotaDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.event.quota.toString(),
  );
  String? _fieldError;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    final quota = int.tryParse(_controller.text.trim());
    if (quota == null) {
      setState(() => _fieldError = 'Kuota harus berupa angka.');
      return;
    }
    if (quota < 0) {
      setState(() => _fieldError = 'Kuota tidak boleh negatif.');
      return;
    }
    if (quota > 1000000) {
      setState(() => _fieldError = 'Kuota maksimal 1.000.000.');
      return;
    }

    final event =
        context.read<EventProvider>().eventById(widget.event.id) ??
        widget.event;
    if (quota > 0 && quota < event.sold) {
      setState(() {
        _fieldError =
            'Kuota tidak boleh kurang dari tiket terjual (${event.sold}).';
      });
      return;
    }

    if (quota == event.quota) {
      Navigator.pop(context, false);
      return;
    }

    setState(() {
      _saving = true;
      _fieldError = null;
      _error = null;
    });

    try {
      await context.read<EventProvider>().saveEvent(
        eventId: event.id,
        draft: EventDraft.fromEvent(event).copyWith(quota: quota),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = friendlyError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const ValueKey('quota-dialog'),
      title: const Text('Atur Kuota'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.event.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Terjual: ${widget.event.sold} tiket',
              style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const ValueKey('quota-input'),
              controller: _controller,
              enabled: !_saving,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Kuota tiket',
                hintText: '0 = tanpa batas',
                errorText: _fieldError,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 8),
            const Text(
              '0 berarti tiket tidak dibatasi. Kuota tidak bisa dikurangi di '
              'bawah jumlah tiket yang sudah terjual.',
              style: TextStyle(
                fontSize: 10.5,
                height: 1.5,
                color: AppTheme.textFaint,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.redSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(fontSize: 11.5, color: AppTheme.red),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const ValueKey('quota-save'),
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.amberSoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 11.5, color: AppTheme.textDark),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(minimumSize: const Size(0, 36)),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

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
              'Gagal memuat event',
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
              key: const ValueKey('tickets-retry'),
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
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(
          Icons.confirmation_number_outlined,
          size: 46,
          color: AppTheme.textGrey,
        ),
        const SizedBox(height: 12),
        const Text(
          'Belum ada event',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Buat event terlebih dahulu untuk mengatur harga dan kuota tiket.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            height: 1.5,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }
}
