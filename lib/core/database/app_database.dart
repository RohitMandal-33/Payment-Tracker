import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../shared/models/enums.dart';
import 'converters.dart';
import 'default_data.dart';
import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    People,
    Payments,
    ExpenseCategories,
    BusinessExpenses,
    AppSettings,
    SyncMetadata,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database file used by the app.
  factory AppDatabase.open() =>
      AppDatabase(driftDatabase(name: 'business_register'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedDefaultCategories();
    },
    onUpgrade: (m, from, to) async {
      // Add each future schema change as its own step so that every older
      // version can upgrade without losing data. Example:
      // if (from < 2) {
      //   await m.addColumn(payments, payments.someNewColumn);
      // }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await ensureSingletonRows();
    },
  );

  /// Inserts the built-in expense categories if they are missing.
  Future<void> seedDefaultCategories() async {
    final seed = DefaultExpenseCategories.seedTime;
    await batch((b) {
      b.insertAll(
        expenseCategories,
        [
          for (final c in DefaultExpenseCategories.all)
            ExpenseCategoriesCompanion.insert(
              id: c.id,
              name: c.englishName,
              systemKey: Value(c.systemKey),
              iconKey: Value(c.iconKey),
              sortOrder: Value(c.sortOrder),
              createdAt: seed,
              updatedAt: seed,
              // Untouched defaults exist on every phone, so they never need
              // uploading. Any edit marks them pending.
              syncStatus: SyncStatus.synced,
            ),
        ],
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  Future<void> ensureSingletonRows() async {
    await into(appSettings).insert(
      AppSettingsCompanion.insert(id: const Value(1)),
      mode: InsertMode.insertOrIgnore,
    );
    await into(syncMetadata).insert(
      SyncMetadataCompanion.insert(id: const Value(1)),
      mode: InsertMode.insertOrIgnore,
    );
  }

  /// Emits `load()` now and again after every committed write to [tables].
  /// Bursts of writes are coalesced so only one reload runs at a time.
  Stream<T> watchTables<T>(
    Iterable<ResultSetImplementation<dynamic, dynamic>> tables,
    Future<T> Function() load,
  ) {
    late final StreamController<T> controller;
    StreamSubscription<Set<TableUpdate>>? subscription;
    var loading = false;
    var dirty = false;

    Future<void> run() async {
      if (loading) {
        dirty = true;
        return;
      }
      loading = true;
      do {
        dirty = false;
        try {
          final value = await load();
          if (!controller.isClosed) controller.add(value);
        } catch (error, stack) {
          if (!controller.isClosed) controller.addError(error, stack);
        }
      } while (dirty && !controller.isClosed);
      loading = false;
    }

    controller = StreamController<T>(
      onListen: () {
        subscription = tableUpdates(
          TableUpdateQuery.onAllTables(tables),
        ).listen((_) => run());
        run();
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }
}
