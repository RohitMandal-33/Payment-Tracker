import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../shared/models/enums.dart';
import '../format/numerals.dart';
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
    Customers,
    Products,
    Sales,
    SaleItems,
    IncomingPayments,
    PaymentAllocations,
    Cheques,
    AuditLogs,
    Reminders,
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
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedDefaultCategories();
      await seedDefaultProducts();
    },
    onUpgrade: (m, from, to) async {
      // Each schema change is its own step so every older version can
      // upgrade without losing data.
      if (from < 2) {
        // Sales, customers and cheque tracking.
        await m.createTable(customers);
        await m.createTable(products);
        await m.createTable(sales);
        await m.createTable(saleItems);
        await m.createTable(incomingPayments);
        await m.createTable(paymentAllocations);
        await m.createTable(cheques);
        await m.createTable(auditLogs);
        await seedDefaultProducts();
      }
      if (from < 3) {
        // Goods, quantity and rate on person payments.
        await m.addColumn(payments, payments.goodsName);
        await m.addColumn(payments, payments.goodsQuantityMilli);
        await m.addColumn(payments, payments.goodsUnit);
        await m.addColumn(payments, payments.goodsRate);
      }
      if (from < 4) {
        // Display settings: digits, primary calendar and sun mode.
        await m.addColumn(appSettings, appSettings.numeralSystem);
        await m.addColumn(appSettings, appSettings.calendarSystem);
        await m.addColumn(appSettings, appSettings.sunMode);
      }
      if (from < 5) {
        // Hidden amounts, and reminders on customers and cheques.
        await m.addColumn(appSettings, appSettings.hideAmounts);
        await m.createTable(reminders);
      }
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

  /// Inserts the built-in products if they are missing.
  Future<void> seedDefaultProducts() async {
    final seed = DefaultProducts.seedTime;
    await batch((b) {
      b.insertAll(
        products,
        [
          for (final p in DefaultProducts.all)
            ProductsCompanion.insert(
              id: p.id,
              name: p.englishName,
              defaultUnit: const Value('KG'),
              systemKey: Value(p.systemKey),
              createdAt: seed,
              updatedAt: seed,
              // Untouched defaults exist on every phone; edits mark them pending.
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
