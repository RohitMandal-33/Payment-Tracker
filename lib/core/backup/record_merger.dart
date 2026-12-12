import 'package:drift/drift.dart';

import '../../shared/models/enums.dart';
import '../database/app_database.dart';

/// Records to merge into the local database (from a backup file or cloud).
class MergeBatch {
  MergeBatch({
    List<Person>? people,
    List<ExpenseCategory>? categories,
    List<Payment>? payments,
    List<BusinessExpense>? expenses,
  }) : people = people ?? [],
       categories = categories ?? [],
       payments = payments ?? [],
       expenses = expenses ?? [];

  final List<Person> people;
  final List<ExpenseCategory> categories;
  final List<Payment> payments;
  final List<BusinessExpense> expenses;

  int get length => people.length + categories.length + payments.length + expenses.length;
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
  RecordMerger(this._db);

  final AppDatabase _db;

  Future<MergeResult> merge(MergeBatch batch, {required SyncStatus incomingStatus}) {
    return _db.transaction(() async {
      final result = MergeResult();

      final localPeople =
          await _versions(_db.people, _db.people.id, _db.people.updatedAt, _db.people.syncStatus);
      final localCategories = await _versions(
        _db.expenseCategories,
        _db.expenseCategories.id,
        _db.expenseCategories.updatedAt,
        _db.expenseCategories.syncStatus,
      );
      final localPayments = await _versions(
        _db.payments,
        _db.payments.id,
        _db.payments.updatedAt,
        _db.payments.syncStatus,
      );
      final localExpenses = await _versions(
        _db.businessExpenses,
        _db.businessExpenses.id,
        _db.businessExpenses.updatedAt,
        _db.businessExpenses.syncStatus,
      );

      // Integrity: every reference must resolve to an incoming or local row.
      final personIds = {...localPeople.keys, ...batch.people.map((p) => p.id)};
      for (final p in batch.payments) {
        if (!personIds.contains(p.personId)) {
          throw MergeIntegrityException('Payment ${p.id} refers to a missing person.');
        }
      }
      final categoryIds = {...localCategories.keys, ...batch.categories.map((c) => c.id)};
      for (final e in batch.expenses) {
        if (!categoryIds.contains(e.categoryId)) {
          throw MergeIntegrityException('Expense ${e.id} refers to a missing category.');
        }
      }

      final people = _pick(batch.people, localPeople, (r) => r.id, (r) => r.updatedAt, result);
      final categories =
          _pick(batch.categories, localCategories, (r) => r.id, (r) => r.updatedAt, result);
      final payments = _pick(batch.payments, localPayments, (r) => r.id, (r) => r.updatedAt, result);
      final expenses = _pick(batch.expenses, localExpenses, (r) => r.id, (r) => r.updatedAt, result);

      await _db.batch((b) {
        b.insertAllOnConflictUpdate(_db.people, [
          for (final r in people.apply) r.copyWith(syncStatus: incomingStatus),
        ]);
        b.insertAllOnConflictUpdate(_db.expenseCategories, [
          for (final r in categories.apply) r.copyWith(syncStatus: incomingStatus),
        ]);
        b.insertAllOnConflictUpdate(_db.payments, [
          for (final r in payments.apply) r.copyWith(syncStatus: incomingStatus),
        ]);
        b.insertAllOnConflictUpdate(_db.businessExpenses, [
          for (final r in expenses.apply) r.copyWith(syncStatus: incomingStatus),
        ]);
      });

      // Same version as the cloud: the local copy no longer needs uploading.
      if (incomingStatus == SyncStatus.synced) {
        await _markSynced(_db.people, _db.people.id, _db.people.updatedAt, _db.people.syncStatus,
            people.same);
        await _markSynced(_db.expenseCategories, _db.expenseCategories.id,
            _db.expenseCategories.updatedAt, _db.expenseCategories.syncStatus, categories.same);
        await _markSynced(_db.payments, _db.payments.id, _db.payments.updatedAt,
            _db.payments.syncStatus, payments.same);
        await _markSynced(_db.businessExpenses, _db.businessExpenses.id,
            _db.businessExpenses.updatedAt, _db.businessExpenses.syncStatus, expenses.same);
      }
      return result;
    });
  }

  /// id → (updated_at ms, is pending upload) for every local row.
  Future<Map<String, (int, bool)>> _versions(
    TableInfo<Table, dynamic> table,
    GeneratedColumn<String> id,
    GeneratedColumn<int> updatedAt,
    GeneratedColumn<String> status,
  ) async {
    final rows = await (_db.selectOnly(table)..addColumns([id, updatedAt, status])).get();
    return {
      for (final r in rows)
        r.read(id)!: (r.read(updatedAt)!, r.read(status) == SyncStatus.pending.name),
    };
  }

  ({List<T> apply, List<(String, int)> same}) _pick<T>(
    List<T> incoming,
    Map<String, (int, bool)> local,
    String Function(T) idOf,
    DateTime Function(T) updatedOf,
    MergeResult result,
  ) {
    final apply = <T>[];
    final same = <(String, int)>[];
    for (final row in incoming) {
      final id = idOf(row);
      final incomingVersion = updatedOf(row).millisecondsSinceEpoch;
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

  Future<void> _markSynced(
    TableInfo<Table, dynamic> table,
    GeneratedColumn<String> id,
    GeneratedColumn<int> updatedAt,
    GeneratedColumnWithTypeConverter<SyncStatus, String> status,
    List<(String, int)> rows,
  ) async {
    for (final (rowId, version) in rows) {
      await _db.customUpdate(
        'UPDATE ${table.actualTableName} SET ${status.name} = ? '
        'WHERE ${id.name} = ? AND ${updatedAt.name} = ? AND ${status.name} = ?',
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
