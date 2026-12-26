import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/presentation/session_controller.dart';
import '../../receptions/data/reception_repository.dart';
import '../../stock/presentation/stock_page.dart';
import '../data/outbox_repository.dart';
import '../domain/outbox_entry.dart';
import 'outbox_controller.dart';

({Color background, Color text, IconData icon}) _look(OutboxStatus status) => switch (status) {
  OutboxStatus.pending => (
    background: const Color(0xFFFEF9C3),
    text: const Color(0xFF854D0E),
    icon: Icons.schedule,
  ),
  OutboxStatus.sent => (
    background: const Color(0xFFECFDF5),
    text: const Color(0xFF065F46),
    icon: Icons.cloud_done_outlined,
  ),
  OutboxStatus.rejected => (
    background: const Color(0xFFFFE4E6),
    text: const Color(0xFF9F1239),
    icon: Icons.error_outline,
  ),
};

/// What was recorded on this phone and whether the POS already has it.
class OutboxPage extends ConsumerWidget {
  const OutboxPage({super.key});

  Future<void> _send(WidgetRef ref) => ref.read(outboxSenderProvider.notifier).flush();

  Future<void> _retry(WidgetRef ref, OutboxEntry entry) async {
    await ref.read(outboxRepositoryProvider).retry(entry.uuid);
    if (ref.context.mounted) await _send(ref);
  }

  Future<void> _correct(WidgetRef ref, OutboxEntry entry) async {
    final user = ref.read(sessionProvider).user;
    if (user == null) return;
    final reopened = await ref.read(receptionRepositoryProvider).reopen(user.id, entry);
    if (reopened && ref.context.mounted) {
      await ref.context.push<void>(AppRoutes.reception(entry.uuid));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(outboxProvider).value ?? const [];
    final sender = ref.watch(outboxSenderProvider);
    if (entries.isEmpty) {
      return const EmptyState(
        icon: Icons.cloud_done_outlined,
        title: 'Nada pendiente',
        text: 'Lo que registres aparecerá aquí hasta que llegue al POS, aunque no haya internet.',
      );
    }
    List<OutboxEntry> withStatus(OutboxStatus status) => [
      for (final entry in entries)
        if (entry.status == status) entry,
    ];
    final pending = withStatus(OutboxStatus.pending);
    final rejected = withStatus(OutboxStatus.rejected);
    final sent = withStatus(OutboxStatus.sent);

    return RefreshIndicator(
      onRefresh: () => _send(ref),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        // The scanner button stands over the bar.
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
        children: [
          const Text(
            'Pendientes',
            style: TextStyle(fontFamily: headingFont, fontSize: 24, fontWeight: FontWeight.w800),
          ),
          if (pending.isEmpty && rejected.isEmpty)
            const Text(
              'Todo llegó al POS.',
              style: TextStyle(fontSize: 14, color: AppColors.mutedForeground),
            ),
          if (rejected.isNotEmpty) ...[
            const _Heading('Por revisar'),
            for (final entry in rejected)
              _EntryCard(
                entry: entry,
                actions: [
                  TextButton(onPressed: () => _retry(ref, entry), child: const Text('Reintentar')),
                  TextButton(onPressed: () => _correct(ref, entry), child: const Text('Corregir')),
                ],
              ),
          ],
          if (pending.isNotEmpty) ...[
            const _Heading('Por enviar'),
            _SendStatus(sender: sender, onSend: () => _send(ref)),
            for (final entry in pending) _EntryCard(entry: entry),
          ],
          if (sent.isNotEmpty) ...[
            const _Heading('Enviados en los últimos días'),
            for (final entry in sent) _EntryCard(entry: entry),
          ],
        ],
      ),
    );
  }
}

/// Why it isn't there yet, and a way to not wait for the next attempt.
class _SendStatus extends StatelessWidget {
  const _SendStatus({required this.sender, required this.onSend});

  final OutboxSenderState sender;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final text = switch (sender) {
      OutboxSenderState(sending: true) => 'Enviando…',
      OutboxSenderState(error: ApiException(kind: ApiErrorKind.offline)) =>
        'Sin conexión con el POS. Se enviará solo cuando vuelva.',
      OutboxSenderState(:final error?) => error.message,
      _ => 'Se envía solo en unos segundos.',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 0, 0, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: AppColors.mutedForeground),
            ),
          ),
          TextButton(onPressed: sender.sending ? null : onSend, child: const Text('Enviar ahora')),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, this.actions = const []});

  final OutboxEntry entry;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final products = entry.products;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: () => _showEntry(context, entry),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  '${entry.kind.label} · ${entry.title}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                _StatusChip(entry.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${products == 1 ? '1 producto' : '$products productos'} · ${entry.units} und'
              ' · ${syncedAtText(entry.createdAt, DateTime.now())}',
              style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground),
            ),
            if (entry.reason case final reason?) ...[
              const SizedBox(height: 8),
              Text(reason, style: const TextStyle(fontSize: 14, color: AppColors.danger)),
            ],
            if (actions.isNotEmpty)
              Wrap(alignment: WrapAlignment.end, spacing: 4, children: actions),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);

  final OutboxStatus status;

  @override
  Widget build(BuildContext context) {
    final look = _look(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: look.background, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(look.icon, size: 15, color: look.text),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: look.text),
          ),
        ],
      ),
    );
  }
}

Future<void> _showEntry(BuildContext context, OutboxEntry entry) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  backgroundColor: Colors.white,
  builder: (context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${entry.kind.label} · ${entry.title}',
          style: const TextStyle(
            fontFamily: headingFont,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          [
            'Registrada ${syncedAtText(entry.createdAt, DateTime.now())}',
            if (entry.sentAt case final at?) 'enviada ${syncedAtText(at, DateTime.now())}',
          ].join(' · '),
          style: const TextStyle(fontSize: 14, color: AppColors.mutedForeground),
        ),
        const SizedBox(height: 10),
        for (final line in entry.lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(line.name, style: const TextStyle(fontSize: 15)),
                      if (line.detail.isNotEmpty)
                        Text(
                          line.detail,
                          style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${line.units} und',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
      ],
    ),
  ),
);

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 20, 2, 8),
    child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
  );
}
