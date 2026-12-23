import 'package:drift/drift.dart';

import '../../../core/utils/ref_code.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/app_exception.dart';
import '../../../core/utils/clock.dart';
import '../../../shared/models/enums.dart';
import '../../sales/domain/sales_models.dart' show Qty;
import '../domain/payment_models.dart';

class PaymentsRepository {
  PaymentsRepository(this._db, {Clock clock = const Clock(), IdGenerator ids = const IdGenerator()})
    : _clock = clock,
      _ids = ids;

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;

  $PaymentsTable get _payments => _db.payments;
  $PeopleTable get _people => _db.people;

  JoinedSelectStatement<HasResultSet, dynamic> _query(
    PaymentFilter filter, {
    bool deleted = false,
    int? limit,
  }) {
    final query = _db.select(_payments).join([
      innerJoin(_people, _people.id.equalsExp(_payments.personId)),
    ]);
    Expression<bool> where =
        deleted ? _payments.deletedAt.isNotNull() : _payments.deletedAt.isNull();
    final range = filter.range;
    if (range != null) {
      where = where &
          _payments.paymentDate.isBiggerOrEqualValue(range.start.millisecondsSinceEpoch) &
          _payments.paymentDate.isSmallerThanValue(range.end.millisecondsSinceEpoch);
    }
    if (filter.personId != null) where = where & _payments.personId.equals(filter.personId!);
    if (filter.category != null) where = where & _people.category.equalsValue(filter.category);
    if (filter.type != null) where = where & _payments.paymentType.equalsValue(filter.type);
    final search = filter.search.trim();
    if (search.isNotEmpty) {
      final pattern = '%$search%';
      final ref = refSearchPrefix(search);
      where = where &
          (_people.name.like(pattern) |
              _payments.purpose.like(pattern) |
              _payments.remarks.like(pattern) |
              (ref == null ? const Constant(false) : _payments.id.like('$ref%')));
    }
    query
      ..where(where)
      ..orderBy([
        deleted ? OrderingTerm.desc(_payments.deletedAt) : OrderingTerm.desc(_payments.paymentDate),
        OrderingTerm.desc(_payments.createdAt),
      ]);
    if (limit != null) query.limit(limit);
    return query;
  }

  PaymentWithPerson _map(TypedResult r) =>
      PaymentWithPerson(r.readTable(_payments), r.readTable(_people));

  Stream<List<PaymentWithPerson>> watchPayments(PaymentFilter filter, {int? limit}) =>
      _query(filter, limit: limit).watch().map((rows) => rows.map(_map).toList());

  Future<List<PaymentWithPerson>> getPayments(PaymentFilter filter) async =>
      (await _query(filter).get()).map(_map).toList();

  Stream<List<PaymentWithPerson>> watchDeletedPayments() =>
      _query(const PaymentFilter(), deleted: true).watch().map((rows) => rows.map(_map).toList());

  Stream<PaymentWithPerson?> watchPayment(String id) {
    final query = _db.select(_payments).join([
      innerJoin(_people, _people.id.equalsExp(_payments.personId)),
    ])..where(_payments.id.equals(id));
    return query.watchSingleOrNull().map((r) => r == null ? null : _map(r));
  }

  Future<PaymentWithPerson?> getPayment(String id) async {
    final query = _db.select(_payments).join([
      innerJoin(_people, _people.id.equalsExp(_payments.personId)),
    ])..where(_payments.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _map(row);
  }

  /// Records a payment. Passing the same [id] twice (e.g. a double tap on
  /// Save) stores it only once.
  Future<String> addPayment(PaymentInput input, {String? id}) async {
    final paymentId = id ?? _ids.newId();
    final clean = _validate(input);
    await _db.transaction(() async {
      final existing = await (_db.select(_payments)..where((p) => p.id.equals(paymentId)))
          .getSingleOrNull();
      if (existing != null) return;
      await _requireActivePerson(input.personId);
      final now = _clock.now();
      await _db.into(_payments).insert(
        PaymentsCompanion.insert(
          id: paymentId,
          personId: input.personId,
          amount: input.amount,
          paymentType: input.type,
          purpose: clean.purpose,
          remarks: Value(clean.remarks),
          goodsName: Value(clean.goods?.name),
          goodsQuantityMilli: Value(clean.goods?.quantityMilli),
          goodsUnit: Value(clean.goods?.unit),
          goodsRate: Value(clean.goods?.ratePaisa),
          paymentDate: input.date,
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
        ),
      );
    });
    return paymentId;
  }

  Future<void> updatePayment(String id, PaymentInput input) async {
    final clean = _validate(input);
    await _db.transaction(() async {
      await _requireActivePerson(input.personId);
      final count = await (_db.update(_payments)..where((p) => p.id.equals(id))).write(
        PaymentsCompanion(
          personId: Value(input.personId),
          amount: Value(input.amount),
          paymentType: Value(input.type),
          purpose: Value(clean.purpose),
          remarks: Value(clean.remarks),
          goodsName: Value(clean.goods?.name),
          goodsQuantityMilli: Value(clean.goods?.quantityMilli),
          goodsUnit: Value(clean.goods?.unit),
          goodsRate: Value(clean.goods?.ratePaisa),
          paymentDate: Value(input.date),
          updatedAt: Value(_clock.now()),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      if (count == 0) throw const AppException(AppErrorCode.recordNotFound);
    });
  }

  /// Voids a payment: it disappears from lists and totals but is kept so it
  /// can be restored and so the deletion reaches the backup.
  Future<void> deletePayment(String id) async {
    final now = _clock.now();
    await (_db.update(_payments)..where((p) => p.id.equals(id))).write(
      PaymentsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  Future<void> restorePayment(String id) async {
    await _db.transaction(() async {
      final row = await getPayment(id);
      if (row == null) throw const AppException(AppErrorCode.recordNotFound);
      if (row.person.deletedAt != null) {
        throw const AppException(AppErrorCode.personDeleted);
      }
      await (_db.update(_payments)..where((p) => p.id.equals(id))).write(
        PaymentsCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(_clock.now()),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
    });
  }

  /// A payment with the same person, amount and type recorded in the last
  /// [within], if any. Used to warn about accidental double entry.
  Future<Payment?> findRecentDuplicate(
    PaymentInput input, {
    Duration within = const Duration(minutes: 3),
    String? excludeId,
  }) {
    final since = _clock.now().subtract(within).millisecondsSinceEpoch;
    final query = _db.select(_payments)
      ..where(
        (p) =>
            p.personId.equals(input.personId) &
            p.amount.equals(input.amount) &
            p.paymentType.equalsValue(input.type) &
            p.deletedAt.isNull() &
            p.createdAt.isBiggerOrEqualValue(since) &
            (excludeId == null ? const Constant(true) : p.id.equals(excludeId).not()),
      )
      ..limit(1);
    return query.getSingleOrNull();
  }

  /// Most recently used purposes, newest first.
  Future<List<String>> recentPurposes({int limit = 6}) async {
    final last = _payments.createdAt.max();
    final query = _db.selectOnly(_payments)
      ..addColumns([_payments.purpose, last])
      ..where(_payments.deletedAt.isNull())
      ..groupBy([_payments.purpose])
      ..orderBy([OrderingTerm.desc(last)])
      ..limit(limit);
    final rows = await query.get();
    return [for (final r in rows) r.read(_payments.purpose)!];
  }

  Future<void> _requireActivePerson(String personId) async {
    final person = await (_db.select(_people)..where((p) => p.id.equals(personId)))
        .getSingleOrNull();
    if (person == null) throw const AppException(AppErrorCode.personNotFound);
    if (person.deletedAt != null) throw const AppException(AppErrorCode.personDeleted);
  }

  ({String purpose, String? remarks, GoodsInput? goods}) _validate(PaymentInput input) {
    if (input.amount <= 0) throw const AppException(AppErrorCode.invalidAmount);
    final g = input.goods;
    GoodsInput? goods;
    if (g != null) {
      if (g.quantityMilli <= 0 || g.quantityMilli > Qty.maxMilli) {
        throw const AppException(AppErrorCode.invalidQuantity);
      }
      if (g.ratePaisa <= 0 || g.value == null) {
        throw const AppException(AppErrorCode.invalidAmount);
      }
      final unit = g.unit.trim();
      if (unit.isEmpty) throw const AppException(AppErrorCode.invalidQuantity);
      final name = cleanOptional(g.name);
      goods = GoodsInput(
        name: name == null || name.length <= 80 ? name : name.substring(0, 80),
        quantityMilli: g.quantityMilli,
        unit: unit.length > 40 ? unit.substring(0, 40) : unit,
        ratePaisa: g.ratePaisa,
      );
    }
    final purpose = input.purpose.trim();
    if (purpose.isEmpty) throw const AppException(AppErrorCode.purposeRequired);
    return (
      purpose: purpose.length > 200 ? purpose.substring(0, 200) : purpose,
      remarks: cleanOptional(input.remarks),
      goods: goods,
    );
  }
}
