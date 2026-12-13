import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/app_exception.dart';
import '../../../core/utils/clock.dart';
import '../../../shared/models/enums.dart';
import '../domain/sales_models.dart';

class CustomersRepository {
  CustomersRepository(this._db, {Clock clock = const Clock(), IdGenerator ids = const IdGenerator()})
    : _clock = clock,
      _ids = ids;

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;

  Future<Customer?> getCustomer(String id) =>
      (_db.select(_db.customers)..where((c) => c.id.equals(id))).getSingleOrNull();

  /// Adds a customer. Passing the same [id] twice stores it once.
  Future<String> addCustomer(CustomerInput input, {String? id}) async {
    final customerId = id ?? _ids.newId();
    final name = _name(input);
    await _db.transaction(() async {
      if (await getCustomer(customerId) != null) return;
      final now = _clock.now();
      await _db.into(_db.customers).insert(
        CustomersCompanion.insert(
          id: customerId,
          name: name,
          contactPerson: Value(cleanOptional(input.contactPerson)),
          phone: Value(cleanOptional(input.phone)),
          address: Value(cleanOptional(input.address)),
          notes: Value(cleanOptional(input.notes)),
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
        ),
      );
    });
    return customerId;
  }

  Future<void> updateCustomer(String id, CustomerInput input) async {
    final name = _name(input);
    final count = await (_db.update(_db.customers)..where((c) => c.id.equals(id))).write(
      CustomersCompanion(
        name: Value(name),
        contactPerson: Value(cleanOptional(input.contactPerson)),
        phone: Value(cleanOptional(input.phone)),
        address: Value(cleanOptional(input.address)),
        notes: Value(cleanOptional(input.notes)),
        updatedAt: Value(_clock.now()),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
    if (count == 0) throw const AppException(AppErrorCode.customerNotFound);
  }

  /// Archived customers stay in every report but cannot get new sales.
  Future<void> setArchived(String id, bool archived) async {
    final count = await (_db.update(_db.customers)..where((c) => c.id.equals(id))).write(
      CustomersCompanion(
        isArchived: Value(archived),
        updatedAt: Value(_clock.now()),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
    if (count == 0) throw const AppException(AppErrorCode.customerNotFound);
  }

  /// A customer with any sale or payment can only be archived, never deleted.
  Future<void> deleteCustomer(String id) async {
    await _db.transaction(() async {
      final hasSale = await (_db.select(_db.sales)
            ..where((s) => s.customerId.equals(id) & s.deletedAt.isNull())
            ..limit(1))
          .get();
      final hasPayment = await (_db.select(_db.incomingPayments)
            ..where((p) => p.customerId.equals(id) & p.deletedAt.isNull())
            ..limit(1))
          .get();
      if (hasSale.isNotEmpty || hasPayment.isNotEmpty) {
        throw const AppException(AppErrorCode.customerHasRecords);
      }
      final now = _clock.now();
      final count = await (_db.update(_db.customers)..where((c) => c.id.equals(id))).write(
        CustomersCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      if (count == 0) throw const AppException(AppErrorCode.customerNotFound);
    });
  }

  Future<void> restoreCustomer(String id) async {
    await (_db.update(_db.customers)..where((c) => c.id.equals(id))).write(
      CustomersCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(_clock.now()),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  Stream<List<Customer>> watchDeleted() => (_db.select(_db.customers)
        ..where((c) => c.deletedAt.isNotNull())
        ..orderBy([(c) => OrderingTerm.desc(c.deletedAt)]))
      .watch();

  String _name(CustomerInput input) {
    final name = input.name.trim();
    if (name.isEmpty) throw const AppException(AppErrorCode.nameRequired);
    return name.length > 120 ? name.substring(0, 120) : name;
  }
}
