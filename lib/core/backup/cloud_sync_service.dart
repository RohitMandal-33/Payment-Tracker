import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../shared/models/enums.dart';
import '../database/app_database.dart';
import '../utils/clock.dart';
import 'backup_status_repository.dart';
import 'record_codec.dart';
import 'record_merger.dart';
import 'remote_store.dart';

/// Short, stable error codes stored with the last sync attempt.
enum SyncErrorCode { offline, signedOut, server, integrity, unknown }

class SyncException implements Exception {
  const SyncException(this.code, [this.detail]);
  final SyncErrorCode code;
  final String? detail;

  String encode() => detail == null ? code.name : '${code.name}:$detail';

  static SyncException? decode(String? stored) {
    if (stored == null || stored.isEmpty) return null;
    final i = stored.indexOf(':');
    final name = i < 0 ? stored : stored.substring(0, i);
    final code = SyncErrorCode.values.firstWhere(
      (c) => c.name == name,
      orElse: () => SyncErrorCode.unknown,
    );
    return SyncException(code, i < 0 ? null : stored.substring(i + 1));
  }

  static SyncException from(Object error) {
    if (error is SyncException) return error;
    if (error is SocketException || error is TimeoutException || error is http.ClientException) {
      return const SyncException(SyncErrorCode.offline);
    }
    if (error is AuthException) return SyncException(SyncErrorCode.signedOut, error.message);
    if (error is PostgrestException) return SyncException(SyncErrorCode.server, error.message);
    if (error is MergeIntegrityException || error is BackupFormatException) {
      return SyncException(SyncErrorCode.integrity, error.toString());
    }
    return SyncException(SyncErrorCode.unknown, error.toString());
  }

  @override
  String toString() => 'SyncException(${encode()})';
}

class SyncReport {
  const SyncReport({required this.pulled, required this.pushed});
  final MergeResult pulled;
  final int pushed;
}

/// Two-way backup between the local database and the cloud.
///
/// 1. Pull rows changed on the server since the last pull and merge them
///    with "newest wins". Every row is validated first; one bad row aborts
///    the whole pull so nothing partial is applied.
/// 2. Push local rows marked pending. The server refuses to replace a newer
///    row with an older one.
///
/// Local rows are never deleted, whatever happens on the network.
class CloudSyncService {
  CloudSyncService(this._db, this._remote, {Clock clock = const Clock()}) : _clock = clock;

  final AppDatabase _db;
  final RemoteStore _remote;
  final Clock _clock;
  late final BackupStatusRepository _status = BackupStatusRepository(_db);

  static const pageSize = 500;

  /// Each pull re-reads this many sequence numbers before the last one seen.
  /// Two phones writing at once can commit slightly out of order; re-reading
  /// is harmless (merging is idempotent) but a missed row would be silent.
  static const pullOverlap = 100;

  Future<SyncReport> sync({bool fullRestore = false}) async {
    final uid = _remote.userId;
    if (uid == null) throw const SyncException(SyncErrorCode.signedOut);
    await _writeMeta(SyncMetadataCompanion(lastAttemptAt: Value(_clock.now())));
    try {
      final meta = await _meta();
      var cursors = _decodeCursors(meta.pullCursors);
      if (meta.cloudUserId != uid) {
        // Different (or first) account: upload everything to it.
        cursors = {};
        await _markEverythingPending();
        await _writeMeta(SyncMetadataCompanion(cloudUserId: Value(uid)));
      }
      if (fullRestore) cursors = {};

      final pulled = await _pull(cursors);
      final pushed = await _push(uid);
      final remaining = await pendingCount();
      await _writeMeta(
        SyncMetadataCompanion(
          lastError: const Value(null),
          lastSuccessfulBackupAt: remaining == 0 ? Value(_clock.now()) : const Value.absent(),
        ),
      );
      return SyncReport(pulled: pulled, pushed: pushed);
    } catch (error) {
      final e = SyncException.from(error);
      await _writeMeta(SyncMetadataCompanion(lastError: Value(e.encode())));
      throw e;
    }
  }

  /// Number of local records not yet in the cloud.
  Future<int> pendingCount() => _status.pendingCount();

  Stream<SyncMetadataData> watchMeta() => _status.watchMeta();

  Future<MergeResult> _pull(Map<String, int> cursors) async {
    final batch = MergeBatch();
    final next = Map<String, int>.of(cursors);
    for (final table in SyncTables.ordered) {
      var high = cursors[table] ?? 0;
      var cursor = high > pullOverlap ? high - pullOverlap : 0;
      while (true) {
        final rows = await _remote.fetchAfter(table, cursor, pageSize);
        for (final m in rows) {
          const s = SyncStatus.synced;
          switch (table) {
            case SyncTables.people:
              batch.people.add(RecordCodec.personFrom(m, s));
            case SyncTables.categories:
              batch.categories.add(RecordCodec.categoryFrom(m, s));
            case SyncTables.payments:
              batch.payments.add(RecordCodec.paymentFrom(m, s));
            case SyncTables.expenses:
              batch.expenses.add(RecordCodec.expenseFrom(m, s));
          }
          final seq = m['server_seq'];
          if (seq is int && seq > cursor) cursor = seq;
          if (seq is int && seq > high) high = seq;
        }
        if (rows.length < pageSize) break;
      }
      next[table] = high;
    }
    final result = batch.isEmpty
        ? MergeResult()
        : await RecordMerger(_db).merge(batch, incomingStatus: SyncStatus.synced);
    // Only advance the cursors once the merge has been committed.
    await _writeMeta(SyncMetadataCompanion(pullCursors: Value(jsonEncode(next))));
    return result;
  }

  Future<int> _push(String uid) async {
    var pushed = 0;
    pushed += await _pushTable(
      SyncTables.people,
      () => (_db.select(_db.people)
            ..where((t) => t.syncStatus.equalsValue(SyncStatus.pending))
            ..limit(pageSize))
          .get(),
      RecordCodec.person,
      (r) => (r.id, r.updatedAt),
      _db.people,
      uid,
    );
    pushed += await _pushTable(
      SyncTables.categories,
      () => (_db.select(_db.expenseCategories)
            ..where((t) => t.syncStatus.equalsValue(SyncStatus.pending))
            ..limit(pageSize))
          .get(),
      RecordCodec.category,
      (r) => (r.id, r.updatedAt),
      _db.expenseCategories,
      uid,
    );
    pushed += await _pushTable(
      SyncTables.payments,
      () => (_db.select(_db.payments)
            ..where((t) => t.syncStatus.equalsValue(SyncStatus.pending))
            ..limit(pageSize))
          .get(),
      RecordCodec.payment,
      (r) => (r.id, r.updatedAt),
      _db.payments,
      uid,
    );
    pushed += await _pushTable(
      SyncTables.expenses,
      () => (_db.select(_db.businessExpenses)
            ..where((t) => t.syncStatus.equalsValue(SyncStatus.pending))
            ..limit(pageSize))
          .get(),
      RecordCodec.expense,
      (r) => (r.id, r.updatedAt),
      _db.businessExpenses,
      uid,
    );
    return pushed;
  }

  Future<int> _pushTable<T>(
    String remoteTable,
    Future<List<T>> Function() loadPending,
    Map<String, Object?> Function(T) encode,
    (String, DateTime) Function(T) versionOf,
    TableInfo<Table, dynamic> table,
    String uid,
  ) async {
    var pushed = 0;
    final attempted = <String>{};
    while (true) {
      final rows = (await loadPending()).where((r) => !attempted.contains(versionOf(r).$1)).toList();
      if (rows.isEmpty) break;
      await _remote.upsert(remoteTable, [
        for (final r in rows) {...encode(r), 'user_id': uid},
      ]);
      await _db.transaction(() async {
        for (final r in rows) {
          final (id, updatedAt) = versionOf(r);
          attempted.add(id);
          // Only mark synced if the row was not edited while uploading.
          await _db.customUpdate(
            'UPDATE ${table.actualTableName} SET sync_status = ? WHERE id = ? AND updated_at = ?',
            variables: [
              Variable.withString(SyncStatus.synced.name),
              Variable.withString(id),
              Variable.withInt(updatedAt.millisecondsSinceEpoch),
            ],
            updates: {table},
          );
        }
      });
      pushed += rows.length;
    }
    return pushed;
  }

  Future<void> _markEverythingPending() async {
    await _db.transaction(() async {
      for (final (table, _) in _status.statusColumns()) {
        await _db.customUpdate(
          'UPDATE ${table.actualTableName} SET sync_status = ?',
          variables: [Variable.withString(SyncStatus.pending.name)],
          updates: {table},
        );
      }
    });
  }

  Future<SyncMetadataData> _meta() =>
      (_db.select(_db.syncMetadata)..where((m) => m.id.equals(1))).getSingle();

  Future<void> _writeMeta(SyncMetadataCompanion c) =>
      (_db.update(_db.syncMetadata)..where((m) => m.id.equals(1))).write(c);

  Map<String, int> _decodeCursors(String json) {
    try {
      final m = jsonDecode(json);
      if (m is Map<String, dynamic>) {
        return {for (final e in m.entries) if (e.value is int) e.key: e.value as int};
      }
    } on FormatException {
      // fall through
    }
    return {};
  }
}
