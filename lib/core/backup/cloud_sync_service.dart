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
import 'sync_registry.dart';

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
  CloudSyncService(this._db, this._remote, {Clock clock = const Clock()})
    : _clock = clock,
      _registry = SyncRegistry(_db);

  final AppDatabase _db;
  final RemoteStore _remote;
  final Clock _clock;
  final SyncRegistry _registry;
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

      final missing = <String>{};
      final pulled = await _pull(cursors, missing);
      final pushed = await _push(uid, missing);
      if (missing.isNotEmpty) {
        // Everything else was backed up; the owner must add the new tables
        // to the cloud project (supabase/migrations/0002_*.sql).
        throw SyncException(SyncErrorCode.server, 'cloud tables missing: ${missing.join(', ')}');
      }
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

  /// The cloud project does not have this table yet (migration not run).
  static bool _isMissingTable(Object e) =>
      e is PostgrestException && (e.code == 'PGRST205' || e.code == '42P01');

  /// Says which table and step a server refusal came from, in the server's
  /// own words, so the owner can see exactly what went wrong.
  static Object _tagged(Object e, String table, String step) {
    if (e is! PostgrestException) return e;
    final extra = ['${e.details ?? ''}', e.hint ?? ''].where((t) => t.isNotEmpty).join(' - ');
    final code = (e.code ?? '').isEmpty ? '' : '[${e.code}] ';
    return SyncException(
      SyncErrorCode.server,
      '$table ($step): $code${e.message}${extra.isEmpty ? '' : ' - $extra'}',
    );
  }

  Future<MergeResult> _pull(Map<String, int> cursors, Set<String> missing) async {
    final batch = MergeBatch();
    final next = Map<String, int>.of(cursors);
    for (final spec in _registry.specs) {
      final table = spec.name;
      var high = cursors[table] ?? 0;
      var cursor = high > pullOverlap ? high - pullOverlap : 0;
      try {
        while (true) {
          final rows = await _remote.fetchAfter(table, cursor, pageSize);
          for (final m in rows) {
            batch.rows(table).add(spec.decode(m, SyncStatus.synced));
            final seq = m['server_seq'];
            if (seq is int && seq > cursor) cursor = seq;
            if (seq is int && seq > high) high = seq;
          }
          if (rows.length < pageSize) break;
        }
      } catch (e) {
        if (!_isMissingTable(e)) throw _tagged(e, table, 'download');
        missing.add(table);
        batch.rows(table).clear();
        continue;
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

  Future<int> _push(String uid, Set<String> missing) async {
    var pushed = 0;
    for (final spec in _registry.specs) {
      if (missing.contains(spec.name)) continue;
      try {
        pushed += await _pushTable(spec, uid);
      } catch (e) {
        if (!_isMissingTable(e)) throw _tagged(e, spec.name, 'upload');
        missing.add(spec.name);
      }
    }
    return pushed;
  }

  Future<int> _pushTable(SyncTableSpec spec, String uid) async {
    var pushed = 0;
    final attempted = <String>{};
    while (true) {
      final rows = (await spec.loadPending(pageSize)).where((r) => !attempted.contains(r.id)).toList();
      if (rows.isEmpty) break;
      await _remote.upsert(spec.name, [
        for (final r in rows) {...r.map, 'user_id': uid},
      ]);
      await _db.transaction(() async {
        for (final r in rows) {
          attempted.add(r.id);
          // Only mark synced if the row was not edited while uploading.
          await _db.customUpdate(
            'UPDATE ${spec.table.actualTableName} SET sync_status = ? WHERE id = ? AND updated_at = ?',
            variables: [
              Variable.withString(SyncStatus.synced.name),
              Variable.withString(r.id),
              Variable.withInt(r.updatedAt.millisecondsSinceEpoch),
            ],
            updates: {spec.table},
          );
        }
      });
      pushed += rows.length;
    }
    return pushed;
  }

  Future<void> _markEverythingPending() async {
    await _db.transaction(() async {
      for (final spec in _registry.specs) {
        await _db.customUpdate(
          'UPDATE ${spec.table.actualTableName} SET sync_status = ?',
          variables: [Variable.withString(SyncStatus.pending.name)],
          updates: {spec.table},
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
