import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/app_exception.dart';
import '../../../core/utils/clock.dart';
import '../../../shared/models/enums.dart';
import '../domain/expense_models.dart';

class ExpenseCategoriesRepository {
  ExpenseCategoriesRepository(
    this._db, {
    Clock clock = const Clock(),
    IdGenerator ids = const IdGenerator(),
  }) : _clock = clock,
       _ids = ids;

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;

  $ExpenseCategoriesTable get _categories => _db.expenseCategories;
  $BusinessExpensesTable get _expenses => _db.businessExpenses;

  static const _count = CustomExpression<int>('COUNT(business_expenses.id)');
  static const _last = CustomExpression<int>('MAX(business_expenses.created_at)');

  /// Categories with usage. Hidden (archived) categories are included only
  /// when [includeArchived] is true.
  Stream<List<CategoryWithUsage>> watchCategories({bool includeArchived = false}) {
    final query = _db.select(_categories).join([
      leftOuterJoin(
        _expenses,
        _expenses.categoryId.equalsExp(_categories.id) & _expenses.deletedAt.isNull(),
        useColumns: false,
      ),
    ])..addColumns([_count, _last]);
    Expression<bool> where = _categories.deletedAt.isNull();
    if (!includeArchived) where = where & _categories.isArchived.equals(false);
    query
      ..where(where)
      ..groupBy([_categories.id])
      ..orderBy([
        OrderingTerm.asc(_categories.sortOrder),
        OrderingTerm.asc(_categories.name.collate(Collate.noCase)),
      ]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          CategoryWithUsage(
            category: r.readTable(_categories),
            expenseCount: r.read(_count) ?? 0,
            lastUsedAt: switch (r.read(_last)) {
              final int ms => DateTime.fromMillisecondsSinceEpoch(ms),
              null => null,
            },
          ),
      ],
    );
  }

  Future<ExpenseCategory?> getCategory(String id) =>
      (_db.select(_categories)..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<String> addCategory(String name, String iconKey) async {
    final clean = _validName(name);
    final now = _clock.now();
    final id = _ids.newId();
    await _db.into(_categories).insert(
      ExpenseCategoriesCompanion.insert(
        id: id,
        name: clean,
        iconKey: Value(iconKey),
        sortOrder: const Value(50),
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
      ),
    );
    return id;
  }

  /// Renaming a built-in category turns it into a custom name.
  Future<void> updateCategory(String id, {required String name, required String iconKey}) async {
    final current = await getCategory(id);
    if (current == null) throw const AppException(AppErrorCode.categoryNotFound);
    final clean = _validName(name);
    final renamed = clean != current.name;
    await (_db.update(_categories)..where((c) => c.id.equals(id))).write(
      ExpenseCategoriesCompanion(
        name: Value(clean),
        iconKey: Value(iconKey),
        systemKey: renamed ? const Value(null) : const Value.absent(),
        updatedAt: Value(_clock.now()),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  Future<void> setArchived(String id, bool archived) async {
    await (_db.update(_categories)..where((c) => c.id.equals(id))).write(
      ExpenseCategoriesCompanion(
        isArchived: Value(archived),
        updatedAt: Value(_clock.now()),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  /// Deletes a category that has never been used. A category with expenses
  /// cannot be deleted (it would orphan history); hide it instead.
  Future<void> deleteCategory(String id) async {
    await _db.transaction(() async {
      final count = _expenses.id.count();
      final row = await (_db.selectOnly(_expenses)
            ..addColumns([count])
            ..where(_expenses.categoryId.equals(id)))
          .getSingle();
      if ((row.read(count) ?? 0) > 0) {
        throw const AppException(AppErrorCode.categoryInUse);
      }
      final now = _clock.now();
      await (_db.update(_categories)..where((c) => c.id.equals(id))).write(
        ExpenseCategoriesCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
    });
  }

  String _validName(String name) {
    final t = name.trim();
    if (t.isEmpty) throw const AppException(AppErrorCode.nameRequired);
    return t.length > 60 ? t.substring(0, 60) : t;
  }
}
