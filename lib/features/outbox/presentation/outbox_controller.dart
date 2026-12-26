import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../auth/presentation/session_controller.dart';
import '../../stock/presentation/catalog_controller.dart';
import '../data/outbox_repository.dart';
import '../domain/outbox_entry.dart';

/// What the signed-in person recorded, the latest first.
final outboxProvider = StreamProvider<List<OutboxEntry>>((ref) {
  final userId = ref.watch(sessionProvider.select((s) => s.user?.id));
  return userId == null
      ? Stream.value(const [])
      : ref.watch(outboxRepositoryProvider).watch(userId);
});

/// How many need the POS or the person: still to send, or refused.
final outboxCountProvider = Provider<int>(
  (ref) => (ref.watch(outboxProvider).value ?? const [])
      .where((entry) => entry.status != OutboxStatus.sent)
      .length,
);

final outboxSenderProvider = NotifierProvider<OutboxSender, OutboxSenderState>(OutboxSender.new);

class OutboxSenderState {
  const OutboxSenderState({this.sending = false, this.error});

  final bool sending;

  /// Why the last attempt stopped; null after one that worked.
  final ApiException? error;
}

/// Sends what was recorded to the POS, one by one and in order.
class OutboxSender extends Notifier<OutboxSenderState> {
  Future<void>? _running;

  @override
  OutboxSenderState build() => const OutboxSenderState();

  /// Never throws: what couldn't be sent stays for the next time. Calls made
  /// while one is running share it.
  Future<void> flush() => _running ??= _flush().whenComplete(() => _running = null);

  Future<void> _flush() async {
    final session = ref.read(sessionProvider).session;
    if (session == null) return;
    final repository = ref.read(outboxRepositoryProvider);
    final dio = ref.read(dioProvider);
    ApiException? failure;
    var sent = false;

    await repository.prune(DateTime.now());
    // Someone else may sign in meanwhile: theirs go with their own session.
    bool isCurrent() => ref.mounted && ref.read(sessionProvider).session?.token == session.token;
    while (isCurrent() && failure == null) {
      final entry = await repository.nextPending(session.user.id);
      if (entry == null || !isCurrent()) break;
      if (!state.sending) state = OutboxSenderState(sending: true, error: state.error);
      try {
        await apiCall(
          () => dio.post<Map<String, dynamic>>(
            entry.kind.path,
            data: entry.body,
            options: Options(headers: {'Authorization': 'Bearer ${session.token}'}),
          ),
        );
        await repository.markSent(entry.uuid, DateTime.now());
        sent = true;
      } on ApiException catch (error) {
        // Only what the POS says is wrong with the data needs the person;
        // anything else may work later as it is.
        if (error.code == 'invalid_request') {
          await repository.markRejected(entry.uuid, error.message);
        } else {
          failure = error;
        }
      }
    }
    if (!ref.mounted) return;
    state = OutboxSenderState(error: failure);
    if (sent) unawaited(ref.read(catalogSyncProvider.notifier).syncAfterChange());
    if (failure?.kind == ApiErrorKind.unauthorized) {
      await ref.read(sessionProvider.notifier).expire(session.token, failure!.message);
    }
  }
}
