import 'package:drift/drift.dart';

import '../../../core/utils/ref_code.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/app_exception.dart';
import '../../../core/utils/clock.dart';
import '../../../shared/models/enums.dart';
import '../domain/expense_models.dart';

class ExpensesRepository {
  ExpensesRepository(this._db, {Clock clock = const Clock(), IdGenerator ids = const IdGenerator()})
    : _clock = clock,
      _ids = ids;

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;

  $BusinessExpensesTable get _expenses => _db.businessExpenses;
  $ExpenseCategoriesTable get _categories => _db.expenseCategories;

  JoinedSelectStatement<HasResultSet, dynamic> _query(
    ExpenseFilter filter, {
    bool deleted = false,
    int? limit,
  }) {
    final query = _db.select(_expenses).join([
      innerJoin(_categories, _categories.id.equalsExp(_expenses.categoryId)),
    ]);
    Expression<bool> where =
        deleted ? _expenses.deletedAt.isNotNull() : _expenses.deletedAt.isNull();
    final range = filter.range;
    if (range != null) {
      where = where &
          _expenses.expenseDate.isBiggerOrEqualValue(range.start.millisecondsSinceEpoch) &
          _expenses.expenseDate.isSmallerThanValue(range.end.millisecondsSinceEpoch);
    }
    if (filter.categoryId != null) where = where & _expenses.categoryId.equals(filter.categoryId!);
    if (filter.vendor != null) {
      where = where & _expenses.vendorName.lower().equals(filter.vendor!.toLowerCase());
    }
    final search = filter.search.trim();
    if (search.isNotEmpty) {
      final pattern = '%$search%';
      final ref = refSearchPrefix(search);
      where = where &
          (_expenses.description.like(pattern) |
              _expenses.remarks.like(pattern) |
              _expenses.vendorName.like(pattern) |
              (ref == null ? const Constant(false) : _expenses.id.like('$ref%')));
    }
    query
      ..where(where)
      ..orderBy([
        deleted ? OrderingTerm.desc(_expenses.deletedAt) : OrderingTerm.desc(_expenses.expenseDate),
        OrderingTerm.desc(_expenses.createdAt),
      ]);
    if (limit != null) query.limit(limit);
    return query;
  }

  ExpenseWithCategory _map(TypedResult r) =>
      ExpenseWithCategory(r.readTable(_expenses), r.readTable(_categories));

  Stream<List<ExpenseWithCategory>> watchExpenses(ExpenseFilter filter, {int? limit}) =>
      _query(filter, limit: limit).watch().map((rows) => rows.map(_map).toList());

  Future<List<ExpenseWithCategory>> getExpenses(ExpenseFilter filter) async =>
      (await _query(filter).get()).map(_map).toList();

  Stream<List<ExpenseWithCategory>> watchDeletedExpenses() =>
      _query(const ExpenseFilter(), deleted: true).watch().map((r) => r.map(_map).toList());

  Stream<ExpenseWithCategory?> watchExpense(String id) {
    final query = _db.select(_expenses).join([
      innerJoin(_categories, _categories.id.equalsExp(_expenses.categoryId)),
    ])..where(_expenses.id.equals(id));
    return query.watchSingleOrNull().map((r) => r == null ? null : _map(r));
  }

  Future<ExpenseWithCategory?> getExpense(String id) async {
    final query = _db.select(_expenses).join([
      innerJoin(_categories, _categories.id.equalsExp(_expenses.categoryId)),
    ])..where(_expenses.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _map(row);
  }

  /// Records an expense. The same [id] is only ever stored once.
  Future<String> addExpense(ExpenseInput input, {String? id}) async {
    final expenseId = id ?? _ids.newId();
    final clean = _validate(input);
    await _db.transaction(() async {
      final existing = await (_db.select(_expenses)..where((e) => e.id.equals(expenseId)))
          .getSingleOrNull();
      if (existing != null) return;
      await _requireCategory(input.categoryId);
      final now = _clock.now();
      await _db.into(_expenses).insert(
        BusinessExpensesCompanion.insert(
          id: expenseId,
          categoryId: input.categoryId,
          amount: input.amount,
          description: clean.description,
          remarks: Value(clean.remarks),
          vendorName: Value(clean.vendor),
          expenseDate: input.date,
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
        ),
      );
    });
    return expenseId;
  }

  Future<void> updateExpense(String id, ExpenseInput input) async {
    final clean = _validate(input);
    await _db.transaction(() async {
      await _requireCategory(input.categoryId);
      final count = await (_db.update(_expenses)..where((e) => e.id.equals(id))).write(
        BusinessExpensesCompanion(
          categoryId: Value(input.categoryId),
          amount: Value(input.amount),
          description: Value(clean.description),
          remarks: Value(clean.remarks),
          vendorName: Value(clean.vendor),
          expenseDate: Value(input.date),
          updatedAt: Value(_clock.now()),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      if (count == 0) throw const AppException(AppErrorCode.recordNotFound);
    });
  }

  Future<void> deleteExpense(String id) async {
    final now = _clock.now();
    await (_db.update(_expenses)..where((e) => e.id.equals(id))).write(
      BusinessExpensesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  Future<void> restoreExpense(String id) async {
    await (_db.update(_expenses)..where((e) => e.id.equals(id))).write(
      BusinessExpensesCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(_clock.now()),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  Future<BusinessExpense?> findRecentDuplicate(
    ExpenseInput input, {
    Duration within = const Duration(minutes: 3),
    String? excludeId,
  }) {
    final since = _clock.now().subtract(within).millisecondsSinceEpoch;
    final query = _db.select(_expenses)
      ..where(
        (e) =>
            e.categoryId.equals(input.categoryId) &
            e.amount.equals(input.amount) &
            e.deletedAt.isNull() &
            e.createdAt.isBiggerOrEqualValue(since) &
            (excludeId == null ? const Constant(true) : e.id.equals(excludeId).not()),
      )
      ..limit(1);
    return query.getSingleOrNull();
  }

  /// Distinct vendor names, most recently used first.
  Future<List<String>> recentVendors({int limit = 30}) async {
    final last = _expenses.createdAt.max();
    final query = _db.selectOnly(_expenses)
      ..addColumns([_expenses.vendorName, last])
      ..where(_expenses.vendorName.isNotNull() & _expenses.deletedAt.isNull())
      ..groupBy([_expenses.vendorName])
      ..orderBy([OrderingTerm.desc(last)])
      ..limit(limit);
    return [for (final r in await query.get()) r.read(_expenses.vendorName)!];
  }

  /// Recent descriptions for one category, newest first.
  Future<List<String>> recentDescriptions(String categoryId, {int limit = 5}) async {
    final last = _expenses.createdAt.max();
    final query = _db.selectOnly(_expenses)
      ..addColumns([_expenses.description, last])
      ..where(_expenses.categoryId.equals(categoryId) & _expenses.deletedAt.isNull())
      ..groupBy([_expenses.description])
      ..orderBy([OrderingTerm.desc(last)])
      ..limit(limit);
    return [for (final r in await query.get()) r.read(_expenses.description)!];
  }

  Future<void> _requireCategory(String id) async {
    final c = await (_db.select(_categories)..where((c) => c.id.equals(id))).getSingleOrNull();
    if (c == null || c.deletedAt != null) {
      throw const AppException(AppErrorCode.categoryNotFound);
    }
  }

  ({String description, String? remarks, String? vendor}) _validate(ExpenseInput input) {
    if (input.amount <= 0) throw const AppException(AppErrorCode.invalidAmount);
    final d = input.description.trim();
    if (d.isEmpty) throw const AppException(AppErrorCode.descriptionRequired);
    return (
      description: d.length > 200 ? d.substring(0, 200) : d,
      remarks: cleanOptional(input.remarks),
      vendor: cleanOptional(input.vendorName),
    );
  }
}
