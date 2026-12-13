import '../database/app_database.dart';
import 'sync_registry.dart';

/// Read-only view of backup state, available even when cloud backup is not
/// configured.
class BackupStatusRepository {
  BackupStatusRepository(this._db) : _registry = SyncRegistry(_db);

  final AppDatabase _db;
  final SyncRegistry _registry;

  /// Names of every table that is backed up.
  List<String> get tableNames => [for (final s in _registry.specs) s.name];

  /// Number of local records not yet copied to the cloud.
  Future<int> pendingCount() => _registry.pendingCount();

  Stream<int> watchPendingCount() => _db.watchTables(
    [for (final s in _registry.specs) s.table],
    pendingCount,
  );

  Stream<SyncMetadataData> watchMeta() =>
      (_db.select(_db.syncMetadata)..where((m) => m.id.equals(1))).watchSingle();
}
