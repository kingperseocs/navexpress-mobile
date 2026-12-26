import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../auth/presentation/session_controller.dart';
import '../../outbox/data/outbox_repository.dart';
import '../../outbox/domain/outbox_entry.dart';
import '../domain/reception.dart';

final receptionRepositoryProvider = Provider<ReceptionRepository>(
  (ref) => ReceptionRepository(ref.watch(databaseProvider), ref.watch(outboxRepositoryProvider)),
);

/// The deliveries the signed-in person is counting, the latest first.
final receptionDraftsProvider = StreamProvider<List<ReceptionDraft>>((ref) {
  final userId = ref.watch(sessionProvider.select((s) => s.user?.id));
  return userId == null
      ? Stream.value(const [])
      : ref.watch(receptionRepositoryProvider).watch(userId);
});

/// Deliveries being counted. Every change is saved at once, so closing the
/// app, or a flat battery, loses nothing.
class ReceptionRepository {
  ReceptionRepository(this._db, this._outbox);

  final AppDatabase _db;
  final OutboxRepository _outbox;

  Stream<List<ReceptionDraft>> watch(int userId) =>
      (_db.select(_db.receptionDraftRows)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
          .map(_draft)
          .watch();

  Future<String> start(int userId, int supplierId) async {
    final id = const Uuid().v4();
    await _insert(
      userId,
      ReceptionDraft(id: id, supplierId: supplierId, startedAt: DateTime.now()),
    );
    return id;
  }

  /// Reads and writes in one transaction: quick scans don't step on each other.
  Future<void> update(String id, ReceptionDraft Function(ReceptionDraft) change) =>
      _db.transaction(() async {
        final draft = await _find(id);
        if (draft == null) return;
        final changed = change(draft);
        await (_db.update(_db.receptionDraftRows)..where((t) => t.id.equals(id))).write(
          ReceptionDraftRowsCompanion(
            note: Value(changed.note),
            lines: Value(_encode(changed.lines)),
          ),
        );
      });

  Future<void> discard(String id) =>
      (_db.delete(_db.receptionDraftRows)..where((t) => t.id.equals(id))).go();

  /// The count becomes something to send. Saving twice changes nothing.
  Future<void> finish(int userId, OutboxEntry entry) => _db.transaction(() async {
    if (await _find(entry.uuid) == null) return;
    await _outbox.add(userId, entry);
    await discard(entry.uuid);
  });

  /// One the POS refused goes back to being counted, to correct it.
  Future<bool> reopen(int userId, OutboxEntry entry) => _db.transaction(() async {
    if (!await _outbox.takeRejected(entry.uuid)) return false;
    final reception = entry.body['reception'] as Map<String, dynamic>;
    await _insert(
      userId,
      ReceptionDraft(
        id: entry.uuid,
        supplierId: reception['supplierId'] as int,
        startedAt: entry.createdAt,
        note: reception['note'] as String,
        lines: _lines(reception['lines'] as List<dynamic>),
      ),
    );
    return true;
  });

  Future<void> _insert(int userId, ReceptionDraft draft) => _db
      .into(_db.receptionDraftRows)
      .insert(
        ReceptionDraftRowsCompanion.insert(
          id: draft.id,
          userId: userId,
          supplierId: draft.supplierId,
          note: Value(draft.note),
          lines: _encode(draft.lines),
          startedAt: draft.startedAt,
        ),
      );

  Future<ReceptionDraft?> _find(String id) => (_db.select(
    _db.receptionDraftRows,
  )..where((t) => t.id.equals(id))).map(_draft).getSingleOrNull();

  static ReceptionDraft _draft(ReceptionDraftRow row) => ReceptionDraft(
    id: row.id,
    supplierId: row.supplierId,
    startedAt: row.startedAt,
    note: row.note,
    lines: _lines(jsonDecode(row.lines) as List<dynamic>),
  );

  static List<ReceptionLine> _lines(List<dynamic> json) => [
    for (final line in json) ReceptionLine.fromJson(line as Map<String, dynamic>),
  ];

  static String _encode(List<ReceptionLine> lines) =>
      jsonEncode([for (final line in lines) line.toJson()]);
}
