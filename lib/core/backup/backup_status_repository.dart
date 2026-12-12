import 'package:drift/drift.dart';

import '../../shared/models/enums.dart';
import '../database/app_database.dart';

/// Read-only view of backup state, available even when cloud backup is not
/// configured.
class BackupStatusRepository {
  BackupStatusRepository(this._db);

  final AppDatabase _db;

  List<(TableInfo<Table, dynamic>, GeneratedColumnWithTypeConverter<SyncStatus, String>)>
  statusColumns() => [
    (_db.people, _db.people.syncStatus),
    (_db.expenseCategories, _db.expenseCategories.syncStatus),
    (_db.payments, _db.payments.syncStatus),
    (_db.businessExpenses, _db.businessExpenses.syncStatus),
  ];

  /// Number of local records not yet copied to the cloud.
  Future<int> pendingCount() async {
    var total = 0;
    for (final (table, status) in statusColumns()) {
      final c = countAll();
      final row = await (_db.selectOnly(table)
            ..addColumns([c])
            ..where(status.equalsValue(SyncStatus.pending)))
          .getSingle();
      total += row.read(c) ?? 0;
    }
    return total;
  }

  Stream<int> watchPendingCount() => _db.watchTables(
    [_db.people, _db.expenseCategories, _db.payments, _db.businessExpenses],
    pendingCount,
  );

  Stream<SyncMetadataData> watchMeta() =>
      (_db.select(_db.syncMetadata)..where((m) => m.id.equals(1))).watchSingle();
}
