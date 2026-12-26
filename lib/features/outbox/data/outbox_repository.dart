import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../domain/outbox_entry.dart';

final outboxRepositoryProvider = Provider<OutboxRepository>(
  (ref) => OutboxRepository(ref.watch(databaseProvider)),
);

/// What was recorded on this phone. Each person only sees and sends theirs.
class OutboxRepository {
  OutboxRepository(this._db);

  static const _keepSent = Duration(days: 7);

  final AppDatabase _db;

  /// The latest first.
  Stream<List<OutboxEntry>> watch(int userId) =>
      (_db.select(_db.outboxRows)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.desc(t.seq)]))
          .map(_entry)
          .watch();

  Future<void> add(int userId, OutboxEntry entry) => _db
      .into(_db.outboxRows)
      .insert(
        OutboxRowsCompanion.insert(
          uuid: entry.uuid,
          userId: userId,
          kind: entry.kind.name,
          title: entry.title,
          body: jsonEncode(entry.body),
          lines: OutboxLine.listToJson(entry.lines),
          createdAt: entry.createdAt,
          status: entry.status.name,
        ),
      );

  /// The oldest one still to send.
  Future<OutboxEntry?> nextPending(int userId) =>
      (_db.select(_db.outboxRows)
            ..where((t) => t.userId.equals(userId) & t.status.equals(OutboxStatus.pending.name))
            ..orderBy([(t) => OrderingTerm.asc(t.seq)])
            ..limit(1))
          .map(_entry)
          .getSingleOrNull();

  Future<void> markSent(String uuid, DateTime at) =>
      _update(uuid, OutboxRowsCompanion(status: Value(OutboxStatus.sent.name), sentAt: Value(at)));

  Future<void> markRejected(String uuid, String reason) => _update(
    uuid,
    OutboxRowsCompanion(status: Value(OutboxStatus.rejected.name), reason: Value(reason)),
  );

  Future<void> retry(String uuid) => _update(
    uuid,
    OutboxRowsCompanion(status: Value(OutboxStatus.pending.name), reason: const Value(null)),
  );

  /// Takes out a refused one to correct it; false if it no longer is.
  Future<bool> takeRejected(String uuid) async =>
      await (_db.delete(
        _db.outboxRows,
      )..where((t) => t.uuid.equals(uuid) & t.status.equals(OutboxStatus.rejected.name))).go() >
      0;

  /// Forgets what the POS has had for days.
  Future<void> prune(DateTime now) =>
      (_db.delete(_db.outboxRows)..where(
            (t) =>
                t.status.equals(OutboxStatus.sent.name) &
                t.settled.equals(true) &
                t.sentAt.isSmallerThanValue(now.subtract(_keepSent)),
          ))
          .go();

  Future<void> _update(String uuid, OutboxRowsCompanion values) =>
      (_db.update(_db.outboxRows)..where((t) => t.uuid.equals(uuid))).write(values);

  static OutboxEntry _entry(OutboxRow row) => OutboxEntry(
    uuid: row.uuid,
    kind: OutboxKind.values.byName(row.kind),
    title: row.title,
    body: jsonDecode(row.body) as Map<String, dynamic>,
    lines: OutboxLine.listFromJson(row.lines),
    createdAt: row.createdAt,
    status: OutboxStatus.values.byName(row.status),
    reason: row.reason,
    sentAt: row.sentAt,
  );
}
