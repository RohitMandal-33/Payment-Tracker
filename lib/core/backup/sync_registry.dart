import 'package:drift/drift.dart';

import '../../shared/models/enums.dart';
import '../database/app_database.dart';
import 'record_codec.dart';

/// A reference from one record to another, used to check that a backup is
/// complete before it is applied.
typedef RecordRef = (String table, String id);

/// Everything the backup and sync code needs to know about one table, so
/// that adding a table means adding one entry here rather than editing
/// several services.
abstract class SyncTableSpec {
  /// Table name in backup files and in the cloud database.
  String get name;

  TableInfo<Table, dynamic> get table;

  Future<List<Map<String, Object?>>> exportAll();

  Object decode(Map<String, dynamic> map, SyncStatus status);
  String idOf(Object row);
  DateTime updatedOf(Object row);
  List<RecordRef> refsOf(Object row);

  /// Inserts or replaces [rows], marking them with [status].
  void writeRows(Batch batch, List<Object> rows, SyncStatus status);

  /// Local rows waiting to be uploaded, as (encoded map, id, updatedAt).
  Future<List<PendingRow>> loadPending(int limit);

  /// (id, updated_at ms, pending) for every local row.
  Future<Map<String, (int, bool)>> localVersions();

  Future<int> pendingCount();
}

class PendingRow {
  const PendingRow(this.map, this.id, this.updatedAt);
  final Map<String, Object?> map;
  final String id;
  final DateTime updatedAt;
}

class _Spec<T extends Insertable<T>> implements SyncTableSpec {
  _Spec(
    this._db, {
    required this.name,
    required this.table,
    required this.encode,
    required this.decodeRow,
    required this.id,
    required this.updatedAt,
    required this.withStatus,
    this.refs = _noRefs,
  });

  static List<RecordRef> _noRefs(Object _) => const [];

  final AppDatabase _db;
  @override
  final String name;
  @override
  final TableInfo<Table, T> table;
  final Map<String, Object?> Function(T) encode;
  final T Function(Map<String, dynamic>, SyncStatus) decodeRow;
  final String Function(T) id;
  final DateTime Function(T) updatedAt;
  final T Function(T, SyncStatus) withStatus;
  final List<RecordRef> Function(T) refs;

  GeneratedColumn<String> get _idCol => table.columnsByName['id']! as GeneratedColumn<String>;
  GeneratedColumn<int> get _updatedCol =>
      table.columnsByName['updated_at']! as GeneratedColumn<int>;
  GeneratedColumn<String> get _statusCol =>
      table.columnsByName['sync_status']! as GeneratedColumn<String>;

  @override
  Future<List<Map<String, Object?>>> exportAll() async => [
    for (final r in await _db.select(table).get()) encode(r),
  ];

  @override
  Object decode(Map<String, dynamic> map, SyncStatus status) => decodeRow(map, status);

  @override
  String idOf(Object row) => id(row as T);

  @override
  DateTime updatedOf(Object row) => updatedAt(row as T);

  @override
  List<RecordRef> refsOf(Object row) => refs(row as T);

  @override
  void writeRows(Batch batch, List<Object> rows, SyncStatus status) {
    batch.insertAllOnConflictUpdate(table, [for (final r in rows) withStatus(r as T, status)]);
  }

  @override
  Future<List<PendingRow>> loadPending(int limit) async {
    final rows = await (_db.select(table)
          ..where((_) => _statusCol.equals(SyncStatus.pending.name))
          ..limit(limit))
        .get();
    return [for (final r in rows) PendingRow(encode(r), id(r), updatedAt(r))];
  }

  @override
  Future<Map<String, (int, bool)>> localVersions() async {
    final rows = await (_db.selectOnly(table)
          ..addColumns([_idCol, _updatedCol, _statusCol]))
        .get();
    return {
      for (final r in rows)
        r.read(_idCol)!: (r.read(_updatedCol)!, r.read(_statusCol) == SyncStatus.pending.name),
    };
  }

  @override
  Future<int> pendingCount() async {
    final c = countAll();
    final row = await (_db.selectOnly(table)
          ..addColumns([c])
          ..where(_statusCol.equals(SyncStatus.pending.name)))
        .getSingle();
    return row.read(c) ?? 0;
  }
}

/// The cheque photo lives only on this phone, so a copy arriving from a
/// backup or the cloud must not erase the local path.
class _ChequeSpec extends _Spec<Cheque> {
  _ChequeSpec(super._db)
    : super(
        name: SyncTables.cheques,
        table: _db.cheques,
        encode: RecordCodec.cheque,
        decodeRow: RecordCodec.chequeFrom,
        id: (r) => r.id,
        updatedAt: (r) => r.updatedAt,
        withStatus: (r, s) => r.copyWith(syncStatus: s),
        refs: (r) => [(SyncTables.incomingPayments, r.incomingPaymentId)],
      );

  /// Copies the local photo path onto incoming cheques.
  Future<List<Object>> keepLocalImagePaths(List<Object> incoming) async {
    if (incoming.isEmpty) return incoming;
    final ids = [for (final r in incoming) (r as Cheque).id];
    final existing = await (_db.select(_db.cheques)..where((c) => c.id.isIn(ids))).get();
    final paths = {for (final c in existing) c.id: c.imagePath};
    return [
      for (final r in incoming)
        (r as Cheque).copyWith(imagePath: Value(paths[r.id] ?? r.imagePath)),
    ];
  }
}

/// The ordered list of synchronised tables for [db].
class SyncRegistry {
  SyncRegistry(AppDatabase db) : specs = _build(db);

  /// Parents before children.
  final List<SyncTableSpec> specs;

  SyncTableSpec spec(String name) => specs.firstWhere((s) => s.name == name);

  Future<int> pendingCount() async {
    var total = 0;
    for (final s in specs) {
      total += await s.pendingCount();
    }
    return total;
  }

  /// Keeps device-only fields of rows that are about to be overwritten.
  Future<List<Object>> preserveLocalFields(SyncTableSpec spec, List<Object> rows) async {
    if (spec is _ChequeSpec) return spec.keepLocalImagePaths(rows);
    return rows;
  }

  static List<SyncTableSpec> _build(AppDatabase db) {
    final byName = <String, SyncTableSpec>{
      SyncTables.people: _Spec<Person>(
        db,
        name: SyncTables.people,
        table: db.people,
        encode: RecordCodec.person,
        decodeRow: RecordCodec.personFrom,
        id: (r) => r.id,
        updatedAt: (r) => r.updatedAt,
        withStatus: (r, s) => r.copyWith(syncStatus: s),
      ),
      SyncTables.categories: _Spec<ExpenseCategory>(
        db,
        name: SyncTables.categories,
        table: db.expenseCategories,
        encode: RecordCodec.category,
        decodeRow: RecordCodec.categoryFrom,
        id: (r) => r.id,
        updatedAt: (r) => r.updatedAt,
        withStatus: (r, s) => r.copyWith(syncStatus: s),
      ),
      SyncTables.customers: _Spec<Customer>(
        db,
        name: SyncTables.customers,
        table: db.customers,
        encode: RecordCodec.customer,
        decodeRow: RecordCodec.customerFrom,
        id: (r) => r.id,
        updatedAt: (r) => r.updatedAt,
        withStatus: (r, s) => r.copyWith(syncStatus: s),
      ),
      SyncTables.products: _Spec<Product>(
        db,
        name: SyncTables.products,
        table: db.products,
        encode: RecordCodec.product,
        decodeRow: RecordCodec.productFrom,
        id: (r) => r.id,
        updatedAt: (r) => r.updatedAt,
        withStatus: (r, s) => r.copyWith(syncStatus: s),
      ),
      SyncTables.payments: _Spec<Payment>(
        db,
        name: SyncTables.payments,
        table: db.payments,
        encode: RecordCodec.payment,
        decodeRow: RecordCodec.paymentFrom,
        id: (r) => r.id,
        updatedAt: (r) => r.updatedAt,
        withStatus: (r, s) => r.copyWith(syncStatus: s),
        refs: (r) => [(SyncTables.people, r.personId)],
      ),
      SyncTables.expenses: _Spec<BusinessExpense>(
        db,
        name: SyncTables.expenses,
        table: db.businessExpenses,
        encode: RecordCodec.expense,
        decodeRow: RecordCodec.expenseFrom,
        id: (r) => r.id,
        updatedAt: (r) => r.updatedAt,
        withStatus: (r, s) => r.copyWith(syncStatus: s),
        refs: (r) => [(SyncTables.categories, r.categoryId)],
      ),
      SyncTables.sales: _Spec<Sale>(
        db,
        name: SyncTables.sales,
        table: db.sales,
        encode: RecordCodec.sale,
        decodeRow: RecordCodec.saleFrom,
        id: (r) => r.id,
        updatedAt: (r) => r.updatedAt,
        withStatus: (r, s) => r.copyWith(syncStatus: s),
        refs: (r) => [(SyncTables.customers, r.customerId)],
      ),
      SyncTables.saleItems: _Spec<SaleItem>(
        db,
        name: SyncTables.saleItems,
        table: db.saleItems,
        encode: RecordCodec.saleItem,
        decodeRow: RecordCodec.saleItemFrom,
        id: (r) => r.id,
        updatedAt: (r) => r.updatedAt,
        withStatus: (r, s) => r.copyWith(syncStatus: s),
        refs: (r) => [(SyncTables.sales, r.saleId), (SyncTables.products, r.productId)],
      ),
      SyncTables.incomingPayments: _Spec<IncomingPayment>(
        db,
        name: SyncTables.incomingPayments,
        table: db.incomingPayments,
        encode: RecordCodec.incomingPayment,
        decodeRow: RecordCodec.incomingPaymentFrom,
        id: (r) => r.id,
        updatedAt: (r) => r.updatedAt,
        withStatus: (r, s) => r.copyWith(syncStatus: s),
        refs: (r) => [(SyncTables.customers, r.customerId)],
      ),
      SyncTables.cheques: _ChequeSpec(db),
      SyncTables.allocations: _Spec<PaymentAllocation>(
        db,
        name: SyncTables.allocations,
        table: db.paymentAllocations,
        encode: RecordCodec.allocation,
        decodeRow: RecordCodec.allocationFrom,
        id: (r) => r.id,
        updatedAt: (r) => r.updatedAt,
        withStatus: (r, s) => r.copyWith(syncStatus: s),
        refs: (r) => [
          (SyncTables.incomingPayments, r.incomingPaymentId),
          (SyncTables.sales, r.saleId),
        ],
      ),
      SyncTables.auditLogs: _Spec<AuditLog>(
        db,
        name: SyncTables.auditLogs,
        table: db.auditLogs,
        encode: RecordCodec.auditLog,
        decodeRow: RecordCodec.auditLogFrom,
        id: (r) => r.id,
        updatedAt: (r) => r.updatedAt,
        withStatus: (r, s) => r.copyWith(syncStatus: s),
      ),
    };
    return [for (final n in SyncTables.ordered) byName[n]!];
  }
}
