import 'package:drift/drift.dart';

import '../../shared/models/enums.dart';
import '../database/app_database.dart';
import 'sync_registry.dart';

/// Records to merge into the local database (from a backup file or cloud),
/// grouped by table name.
class MergeBatch {
  final Map<String, List<Object>> _rows = {};

  /// Rows of [table], in the order they were added.
  List<Object> rows(String table) => _rows.putIfAbsent(table, () => <Object>[]);

  int count(String table) => _rows[table]?.length ?? 0;

  int get length => _rows.values.fold(0, (a, b) => a + b.length);
  bool get isEmpty => length == 0;
}

class MergeResult {
  int inserted = 0;

  /// Local copies replaced by a newer incoming copy.
  int updated = 0;

  /// Incoming copies ignored because the local copy is newer.
  int keptLocal = 0;

  /// Identical on both sides.
  int unchanged = 0;

  int get applied => inserted + updated;
}

/// Thrown when incoming records reference records that do not exist.
class MergeIntegrityException implements Exception {
  const MergeIntegrityException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Merges records using "newest wins" per record (by `updated_at`).
///
/// * Newer local data is never overwritten by an older copy.
/// * Nothing local is ever deleted; deletions travel as `deleted_at` values.
/// * Everything happens in one transaction: either all of it or none.
class RecordMerger {
  RecordMerger(this._db) : _registry = SyncRegistry(_db);

  final AppDatabase _db;
  final SyncRegistry _registry;

  Future<MergeResult> merge(MergeBatch batch, {required SyncStatus incomingStatus}) {
    return _db.transaction(() async {
      final result = MergeResult();

      final local = <String, Map<String, (int, bool)>>{
        for (final spec in _registry.specs) spec.name: await spec.localVersions(),
      };

      // Integrity: every reference must resolve to an incoming or local row.
      for (final spec in _registry.specs) {
        for (final row in batch.rows(spec.name)) {
          for (final (refTable, refId) in spec.refsOf(row)) {
            final known = local[refTable]!.containsKey(refId) ||
                batch.rows(refTable).any((r) => _registry.spec(refTable).idOf(r) == refId);
            if (!known) {
              throw MergeIntegrityException(
                '${spec.name} ${spec.idOf(row)} refers to a missing record in $refTable.',
              );
            }
          }
        }
      }

      final picked = <SyncTableSpec, ({List<Object> apply, List<(String, int)> same})>{};
      for (final spec in _registry.specs) {
        picked[spec] = _pick(spec, batch.rows(spec.name), local[spec.name]!, result);
      }

      // Device-only fields (e.g. cheque photo paths) are read before writing.
      final toWrite = <SyncTableSpec, List<Object>>{};
      for (final spec in _registry.specs) {
        toWrite[spec] = await _registry.preserveLocalFields(spec, picked[spec]!.apply);
      }
      await _db.batch((b) {
        for (final spec in _registry.specs) {
          spec.writeRows(b, toWrite[spec]!, incomingStatus);
        }
      });

      // Same version as the cloud: the local copy no longer needs uploading.
      if (incomingStatus == SyncStatus.synced) {
        for (final spec in _registry.specs) {
          await _markSynced(spec.table, picked[spec]!.same);
        }
      }
      return result;
    });
  }

  ({List<Object> apply, List<(String, int)> same}) _pick(
    SyncTableSpec spec,
    List<Object> incoming,
    Map<String, (int, bool)> local,
    MergeResult result,
  ) {
    final apply = <Object>[];
    final same = <(String, int)>[];
    for (final row in incoming) {
      final id = spec.idOf(row);
      final incomingVersion = spec.updatedOf(row).millisecondsSinceEpoch;
      final localEntry = local[id];
      final localVersion = localEntry?.$1;
      if (localVersion == null) {
        apply.add(row);
        result.inserted++;
      } else if (incomingVersion > localVersion) {
        apply.add(row);
        result.updated++;
      } else if (incomingVersion == localVersion) {
        // Only rows still waiting for upload need their status changed.
        if (localEntry!.$2) same.add((id, incomingVersion));
        result.unchanged++;
      } else {
        result.keptLocal++;
      }
    }
    return (apply: apply, same: same);
  }

  Future<void> _markSynced(TableInfo<Table, dynamic> table, List<(String, int)> rows) async {
    for (final (rowId, version) in rows) {
      await _db.customUpdate(
        'UPDATE ${table.actualTableName} SET sync_status = ? '
        'WHERE id = ? AND updated_at = ? AND sync_status = ?',
        variables: [
          Variable.withString(SyncStatus.synced.name),
          Variable.withString(rowId),
          Variable.withInt(version),
          Variable.withString(SyncStatus.pending.name),
        ],
        updates: {table},
      );
    }
  }
}
