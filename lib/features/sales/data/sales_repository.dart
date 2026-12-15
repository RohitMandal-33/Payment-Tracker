import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/app_exception.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/money.dart';
import '../../../shared/models/enums.dart';
import '../domain/ledger.dart';
import '../domain/sales_models.dart';
import 'audit_writer.dart';

/// Sales, incoming payments, allocations and cheques.
///
/// Every method that changes money runs in one transaction, checks the rules
/// against a fresh [LedgerSnapshot], and writes an audit entry. Nothing is
/// ever hard-deleted.
class SalesRepository {
  SalesRepository(this._db, {Clock clock = const Clock(), IdGenerator ids = const IdGenerator()})
    : _clock = clock,
      _ids = ids {
    _audit = AuditWriter(_db, _clock, _ids);
  }

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  late final AuditWriter _audit;

  /// The whole ledger, refreshed after every change.
  Stream<LedgerSnapshot> watchLedger() =>
      _db.watchTables(LedgerSnapshot.tablesOf(_db), () => LedgerSnapshot.load(_db));

  Future<LedgerSnapshot> loadLedger() => LedgerSnapshot.load(_db);

  /// The change history of one record (sale, payment or cheque), newest first.
  Stream<List<AuditLog>> watchAudit(String recordId) => _db.watchTables(
    [_db.auditLogs],
    () => (_db.select(_db.auditLogs)
          ..where((a) => a.recordId.equals(recordId))
          ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]))
        .get(),
  );

  // =====================================================================
  // Sales
  // =====================================================================

  /// Records a sale. Passing the same [id] twice stores it once.
  Future<String> addSale(SaleInput input, {String? id}) async {
    final saleId = id ?? _ids.newId();
    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.sales)..where((s) => s.id.equals(saleId))).getSingleOrNull();
      if (existing != null) return;
      final snapshot = await LedgerSnapshot.load(_db);
      final customer = snapshot.customers[input.customerId];
      if (customer == null || customer.deletedAt != null) {
        throw const AppException(AppErrorCode.customerNotFound);
      }
      if (customer.isArchived) throw const AppException(AppErrorCode.customerArchived);
      final lines = _priceLines(input, snapshot);
      final total = lines.fold<int>(0, (s, l) => s + l.lineTotal);
      if (total > Money.maxPaisa) throw const AppException(AppErrorCode.invalidAmount);

      final now = _clock.now();
      await _db.into(_db.sales).insert(
        SalesCompanion.insert(
          id: saleId,
          customerId: input.customerId,
          saleDate: input.date,
          totalAmount: total,
          remarks: Value(cleanOptional(input.remarks)),
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
        ),
      );
      await _insertItems(saleId, lines, now);
      await _audit.log(saleId, 'sale', 'created', next: _saleJson(input.customerId, input.date, total, lines));
    });
    return saleId;
  }

  /// Edits a sale. Old lines are kept (voided) and new ones written, so the
  /// original rates are never lost; the audit trail holds the before/after.
  Future<void> updateSale(String id, SaleInput input) async {
    await _db.transaction(() async {
      final snapshot = await LedgerSnapshot.load(_db);
      final current = snapshot.sale(id);
      if (current == null) throw const AppException(AppErrorCode.saleNotFound);
      final customer = snapshot.customers[input.customerId];
      if (customer == null || customer.deletedAt != null) {
        throw const AppException(AppErrorCode.customerNotFound);
      }
      if (input.customerId != current.sale.customerId) {
        if (snapshot.saleHasActiveAllocations(id)) {
          throw const AppException(AppErrorCode.customerLocked);
        }
        if (customer.isArchived) throw const AppException(AppErrorCode.customerArchived);
      }
      final lines = _priceLines(input, snapshot);
      final total = lines.fold<int>(0, (s, l) => s + l.lineTotal);
      if (total > Money.maxPaisa) throw const AppException(AppErrorCode.invalidAmount);
      if (total < snapshot.allocatedToSale(id)) {
        throw const AppException(AppErrorCode.saleTotalBelowPayments);
      }

      final now = _clock.now();
      final before = _saleJson(
        current.sale.customerId,
        current.sale.saleDate,
        current.sale.totalAmount,
        [
          for (final i in current.items)
            _PricedLine(i.productId, i.productNameSnapshot, i.quantityMilli, i.unit, i.ratePerUnit, i.lineTotal),
        ],
      );
      await (_db.update(_db.saleItems)..where((i) => i.saleId.equals(id) & i.deletedAt.isNull())).write(
        SaleItemsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      await _insertItems(id, lines, now);
      await (_db.update(_db.sales)..where((s) => s.id.equals(id))).write(
        SalesCompanion(
          customerId: Value(input.customerId),
          saleDate: Value(input.date),
          totalAmount: Value(total),
          remarks: Value(cleanOptional(input.remarks)),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      await _audit.log(id, 'sale', 'updated',
          previous: before, next: _saleJson(input.customerId, input.date, total, lines));
    });
  }

  /// Deleting is refused while payments are recorded against the sale.
  Future<void> deleteSale(String id) async {
    await _db.transaction(() async {
      final snapshot = await LedgerSnapshot.load(_db);
      final current = snapshot.sale(id);
      if (current == null) throw const AppException(AppErrorCode.saleNotFound);
      if (snapshot.saleHasActiveAllocations(id)) {
        throw const AppException(AppErrorCode.saleHasPayments);
      }
      final now = _clock.now();
      await (_db.update(_db.saleItems)..where((i) => i.saleId.equals(id) & i.deletedAt.isNull())).write(
        SaleItemsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      await (_db.update(_db.sales)..where((s) => s.id.equals(id))).write(
        SalesCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      await _audit.log(id, 'sale', 'deleted', previous: {'total': current.sale.totalAmount});
    });
  }

  /// Brings back a deleted sale with the lines it had when it was deleted.
  Future<void> restoreSale(String id) async {
    await _db.transaction(() async {
      final sale = await (_db.select(_db.sales)..where((s) => s.id.equals(id))).getSingleOrNull();
      final deletedAt = sale?.deletedAt;
      if (sale == null || deletedAt == null) throw const AppException(AppErrorCode.saleNotFound);
      final customer = await (_db.select(_db.customers)..where((c) => c.id.equals(sale.customerId)))
          .getSingleOrNull();
      if (customer == null || customer.deletedAt != null) {
        throw const AppException(AppErrorCode.customerNotFound);
      }
      final now = _clock.now();
      await (_db.update(_db.saleItems)
            ..where((i) => i.saleId.equals(id) & i.deletedAt.equals(deletedAt.millisecondsSinceEpoch)))
          .write(
        SaleItemsCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      await (_db.update(_db.sales)..where((s) => s.id.equals(id))).write(
        SalesCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      await _audit.log(id, 'sale', 'restored', next: {'total': sale.totalAmount});
    });
  }

  Stream<List<(Sale, Customer)>> watchDeletedSales() => _db.watchTables(
    [_db.sales, _db.customers],
    () async {
      final rows = await (_db.select(_db.sales).join([
        innerJoin(_db.customers, _db.customers.id.equalsExp(_db.sales.customerId)),
      ])
            ..where(_db.sales.deletedAt.isNotNull())
            ..orderBy([OrderingTerm.desc(_db.sales.deletedAt)]))
          .get();
      return [for (final r in rows) (r.readTable(_db.sales), r.readTable(_db.customers))];
    },
  );

  List<_PricedLine> _priceLines(SaleInput input, LedgerSnapshot snapshot) {
    if (input.lines.isEmpty) throw const AppException(AppErrorCode.linesRequired);
    final out = <_PricedLine>[];
    for (final l in input.lines) {
      final product = snapshot.products[l.productId];
      if (product == null) throw const AppException(AppErrorCode.productNotFound);
      final unit = l.unit.trim();
      if (unit.isEmpty) throw const AppException(AppErrorCode.invalidQuantity);
      if (l.quantityMilli <= 0 || l.quantityMilli > Qty.maxMilli) {
        throw const AppException(AppErrorCode.invalidQuantity);
      }
      if (l.ratePerUnit <= 0 || l.ratePerUnit > Money.maxPaisa) {
        throw const AppException(AppErrorCode.invalidAmount);
      }
      final lineTotal = Qty.lineTotal(l.quantityMilli, l.ratePerUnit);
      if (lineTotal == null) throw const AppException(AppErrorCode.invalidAmount);
      final name = (l.productName ?? product.name).trim();
      out.add(
        _PricedLine(
          l.productId,
          name.isEmpty ? product.name : name,
          l.quantityMilli,
          unit.length > 40 ? unit.substring(0, 40) : unit,
          l.ratePerUnit,
          lineTotal,
        ),
      );
    }
    return out;
  }

  Future<void> _insertItems(String saleId, List<_PricedLine> lines, DateTime now) async {
    for (final l in lines) {
      await _db.into(_db.saleItems).insert(
        SaleItemsCompanion.insert(
          id: _ids.newId(),
          saleId: saleId,
          productId: l.productId,
          productNameSnapshot: l.name,
          quantityMilli: l.quantityMilli,
          unit: l.unit,
          ratePerUnit: l.rate,
          lineTotal: l.lineTotal,
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
        ),
      );
    }
  }

  Map<String, Object?> _saleJson(String customerId, DateTime date, int total, List<_PricedLine> lines) => {
    'customerId': customerId,
    'date': date.toUtc().toIso8601String(),
    'total': total,
    'items': [
      for (final l in lines)
        {
          'product': l.name,
          'quantityMilli': l.quantityMilli,
          'unit': l.unit,
          'rate': l.rate,
          'lineTotal': l.lineTotal,
        },
    ],
  };

  // =====================================================================
  // Incoming payments
  // =====================================================================

  /// Records money received from a customer and what it settles. Cheques
  /// start as "received" and are not counted as money until confirmed.
  Future<String> addIncomingPayment(IncomingPaymentInput input, {String? id}) async {
    final paymentId = id ?? _ids.newId();
    await _db.transaction(() async {
      final existing = await (_db.select(_db.incomingPayments)..where((p) => p.id.equals(paymentId)))
          .getSingleOrNull();
      if (existing != null) return;
      final snapshot = await LedgerSnapshot.load(_db);
      final customer = snapshot.customers[input.customerId];
      if (customer == null || customer.deletedAt != null) {
        throw const AppException(AppErrorCode.customerNotFound);
      }
      if (input.amount <= 0 || input.amount > Money.maxPaisa) {
        throw const AppException(AppErrorCode.invalidAmount);
      }
      final isCheque = input.method == IncomingMethod.cheque;
      final chequeInput = input.cheque;
      if (isCheque) {
        if (chequeInput == null || chequeInput.bank.trim().isEmpty) {
          throw const AppException(AppErrorCode.chequeDetailsRequired);
        }
        _requireUniqueCheque(snapshot, chequeInput.number, chequeInput.bank, exceptPaymentId: null);
      }
      final allocations = _checkAllocations(
        snapshot,
        customerId: input.customerId,
        paymentAmount: input.amount,
        requested: input.allocations,
        keepRemainderAsCredit: input.keepRemainderAsCredit,
        ignorePaymentId: null,
      );

      final now = _clock.now();
      await _db.into(_db.incomingPayments).insert(
        IncomingPaymentsCompanion.insert(
          id: paymentId,
          customerId: input.customerId,
          method: input.method,
          amount: input.amount,
          paymentDate: input.date,
          remarks: Value(cleanOptional(input.remarks)),
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
        ),
      );
      String? chequeId;
      if (isCheque) {
        chequeId = _ids.newId();
        final c = chequeInput!;
        await _db.into(_db.cheques).insert(
          ChequesCompanion.insert(
            id: chequeId,
            incomingPaymentId: paymentId,
            chequeNumber: c.number.trim().isEmpty ? noChequeNumber : _limit(c.number.trim(), 40),
            bankName: _limit(c.bank.trim(), 80),
            chequeAmount: input.amount,
            receivedDate: input.date,
            chequeDate: c.chequeDate,
            depositDate: Value(c.depositDate),
            status: c.depositDate == null ? ChequeStatus.received : ChequeStatus.deposited,
            remarks: Value(cleanOptional(c.remarks)),
            imagePath: Value(cleanOptional(c.imagePath)),
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
          ),
        );
      }
      await _insertAllocations(paymentId, allocations, now);
      await _audit.log(
        paymentId,
        'incoming_payment',
        'created',
        next: {
          'customerId': input.customerId,
          'method': input.method.name,
          'amount': input.amount,
          'allocations': [for (final a in allocations) {'saleId': a.saleId, 'amount': a.amount}],
          'cheque': ?(chequeId == null ? null : '${chequeInput!.bank.trim()} ${hasChequeNumber(chequeInput.number) ? chequeInput.number.trim() : ''}'.trim()),
        },
      );
    });
    return paymentId;
  }

  /// Records the goods sold and the payment received for them together:
  /// both are saved, or neither is. [payment] settles the new sale by
  /// allocating to [saleId], which the caller chooses up front.
  Future<void> addSaleWithPayment(
    SaleInput sale,
    IncomingPaymentInput payment, {
    required String saleId,
    String? paymentId,
  }) async {
    if (sale.customerId != payment.customerId) throw const AppException(AppErrorCode.customerNotFound);
    await _db.transaction(() async {
      await addSale(sale, id: saleId);
      await addIncomingPayment(payment, id: paymentId);
    });
  }

  /// Changes which sales an existing payment settles.
  Future<void> replaceAllocations(
    String paymentId,
    List<AllocationInput> requested, {
    bool keepRemainderAsCredit = false,
  }) async {
    await _db.transaction(() async {
      final snapshot = await LedgerSnapshot.load(_db);
      final record = snapshot.payment(paymentId);
      if (record == null) throw const AppException(AppErrorCode.recordNotFound);
      final allocations = _checkAllocations(
        snapshot,
        customerId: record.payment.customerId,
        paymentAmount: record.amount,
        requested: requested,
        keepRemainderAsCredit: keepRemainderAsCredit,
        ignorePaymentId: paymentId,
      );
      final now = _clock.now();
      await (_db.update(_db.paymentAllocations)
            ..where((a) => a.incomingPaymentId.equals(paymentId) & a.deletedAt.isNull()))
          .write(
        PaymentAllocationsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      await _insertAllocations(paymentId, allocations, now);
      await _touchPayment(paymentId, now);
      await _audit.log(
        paymentId,
        'incoming_payment',
        'allocation_changed',
        previous: [for (final a in record.allocations) {'saleId': a.saleId, 'amount': a.allocatedAmount}],
        next: [for (final a in allocations) {'saleId': a.saleId, 'amount': a.amount}],
      );
    });
  }

  /// Voids a payment (and its cheque and allocations). Kept for restoring.
  Future<void> deletePayment(String id) async {
    await _db.transaction(() async {
      final snapshot = await LedgerSnapshot.load(_db);
      final record = snapshot.payment(id);
      if (record == null) throw const AppException(AppErrorCode.recordNotFound);
      final now = _clock.now();
      final voidIt = _deleted(now);
      await (_db.update(_db.paymentAllocations)
            ..where((a) => a.incomingPaymentId.equals(id) & a.deletedAt.isNull()))
          .write(voidIt.allocations);
      await (_db.update(_db.cheques)..where((c) => c.incomingPaymentId.equals(id) & c.deletedAt.isNull()))
          .write(voidIt.cheques);
      await (_db.update(_db.incomingPayments)..where((p) => p.id.equals(id))).write(voidIt.payments);
      await _audit.log(
        id,
        'incoming_payment',
        'deleted',
        previous: {'amount': record.payment.amount, 'method': record.payment.method.name},
      );
    });
  }

  Future<void> restorePayment(String id) async {
    await _db.transaction(() async {
      final payment = await (_db.select(_db.incomingPayments)..where((p) => p.id.equals(id)))
          .getSingleOrNull();
      final deletedAt = payment?.deletedAt;
      if (payment == null || deletedAt == null) throw const AppException(AppErrorCode.recordNotFound);
      final stamp = deletedAt.millisecondsSinceEpoch;
      final customer = await (_db.select(_db.customers)..where((c) => c.id.equals(payment.customerId)))
          .getSingleOrNull();
      if (customer == null || customer.deletedAt != null) {
        throw const AppException(AppErrorCode.customerNotFound);
      }
      final snapshot = await LedgerSnapshot.load(_db);
      final voided = await (_db.select(_db.paymentAllocations)
            ..where((a) => a.incomingPaymentId.equals(id) & a.deletedAt.equals(stamp)))
          .get();
      final cheque = await (_db.select(_db.cheques)
            ..where((c) => c.incomingPaymentId.equals(id) & c.deletedAt.equals(stamp)))
          .getSingleOrNull();
      final countsAsMoney = cheque == null ||
          (cheque.status != ChequeStatus.bounced && cheque.status != ChequeStatus.cancelled);
      for (final a in voided) {
        final sale = snapshot.sales.where((s) => s.id == a.saleId).firstOrNull;
        if (sale == null) throw const AppException(AppErrorCode.saleNotFound);
        if (countsAsMoney && snapshot.allocatedToSale(a.saleId) + a.allocatedAmount > sale.totalAmount) {
          throw const AppException(AppErrorCode.overAllocation);
        }
      }
      final now = _clock.now();
      const restored = SyncStatus.pending;
      await (_db.update(_db.paymentAllocations)
            ..where((a) => a.incomingPaymentId.equals(id) & a.deletedAt.equals(stamp)))
          .write(PaymentAllocationsCompanion(
            deletedAt: const Value(null), updatedAt: Value(now), syncStatus: const Value(restored)));
      await (_db.update(_db.cheques)
            ..where((c) => c.incomingPaymentId.equals(id) & c.deletedAt.equals(stamp)))
          .write(ChequesCompanion(
            deletedAt: const Value(null), updatedAt: Value(now), syncStatus: const Value(restored)));
      await (_db.update(_db.incomingPayments)..where((p) => p.id.equals(id))).write(
        IncomingPaymentsCompanion(
          deletedAt: const Value(null), updatedAt: Value(now), syncStatus: const Value(restored)),
      );
      await _audit.log(id, 'incoming_payment', 'restored', next: {'amount': payment.amount});
    });
  }

  Stream<List<(IncomingPayment, Customer)>> watchDeletedPayments() => _db.watchTables(
    [_db.incomingPayments, _db.customers],
    () async {
      final rows = await (_db.select(_db.incomingPayments).join([
        innerJoin(_db.customers, _db.customers.id.equalsExp(_db.incomingPayments.customerId)),
      ])
            ..where(_db.incomingPayments.deletedAt.isNotNull())
            ..orderBy([OrderingTerm.desc(_db.incomingPayments.deletedAt)]))
          .get();
      return [
        for (final r in rows) (r.readTable(_db.incomingPayments), r.readTable(_db.customers)),
      ];
    },
  );

  // =====================================================================
  // Cheques
  // =====================================================================

  /// Edits cheque details (number, bank, dates, remarks, photo).
  Future<void> updateCheque(String chequeId, ChequeInput input) async {
    await _db.transaction(() async {
      final snapshot = await LedgerSnapshot.load(_db);
      final cheque = await _cheque(chequeId);
      if (input.bank.trim().isEmpty) {
        throw const AppException(AppErrorCode.chequeDetailsRequired);
      }
      _requireUniqueCheque(snapshot, input.number, input.bank, exceptPaymentId: cheque.incomingPaymentId);
      final now = _clock.now();
      await (_db.update(_db.cheques)..where((c) => c.id.equals(chequeId))).write(
        ChequesCompanion(
          chequeNumber: Value(input.number.trim().isEmpty ? noChequeNumber : _limit(input.number.trim(), 40)),
          bankName: Value(_limit(input.bank.trim(), 80)),
          chequeDate: Value(input.chequeDate),
          depositDate: Value(input.depositDate ?? cheque.depositDate),
          remarks: Value(cleanOptional(input.remarks)),
          imagePath: Value(cleanOptional(input.imagePath)),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      await _touchPayment(cheque.incomingPaymentId, now);
      await _audit.log(
        chequeId,
        'cheque',
        'details_changed',
        previous: {'number': cheque.chequeNumber, 'bank': cheque.bankName, 'chequeDate': cheque.chequeDate.toUtc().toIso8601String()},
        next: {'number': input.number.trim(), 'bank': input.bank.trim(), 'chequeDate': input.chequeDate.toUtc().toIso8601String()},
      );
    });
  }

  /// Sets a status other than "cleared" (use [confirmCheque] for that).
  Future<void> changeChequeStatus(
    String chequeId,
    ChequeStatus status, {
    DateTime? date,
    String? remarks,
  }) async {
    if (status == ChequeStatus.cleared) {
      throw const AppException(AppErrorCode.invalidChequeChange);
    }
    await _db.transaction(() async {
      final snapshot = await LedgerSnapshot.load(_db);
      final cheque = await _cheque(chequeId);
      final becomesMoneyAgain = _isVoid(cheque.status) && !_isVoid(status);
      if (becomesMoneyAgain) _requireCapacity(snapshot, cheque.incomingPaymentId);
      final now = _clock.now();
      await (_db.update(_db.cheques)..where((c) => c.id.equals(chequeId))).write(
        ChequesCompanion(
          status: Value(status),
          depositDate: switch (status) {
            ChequeStatus.deposited => Value(date ?? cheque.depositDate ?? now),
            ChequeStatus.received => const Value(null),
            _ => const Value.absent(),
          },
          // A cheque that is no longer cleared has no clearance to show.
          clearanceDate: const Value(null),
          confirmedAmount: const Value(null),
          remarks: remarks == null ? const Value.absent() : Value(cleanOptional(remarks)),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      await _touchPayment(cheque.incomingPaymentId, now);
      await _audit.log(
        chequeId,
        'cheque',
        'status_changed',
        previous: {'status': cheque.status.name, 'confirmedAmount': cheque.confirmedAmount},
        next: {'status': status.name, 'remarks': ?remarks},
      );
    });
  }

  /// "Confirm Payment": the bank paid [confirmedAmount] on [clearanceDate].
  /// Only now does the cheque count as received money.
  Future<void> confirmCheque(
    String chequeId, {
    required DateTime clearanceDate,
    required int confirmedAmount,
    String? remarks,
  }) async {
    await _db.transaction(() async {
      final snapshot = await LedgerSnapshot.load(_db);
      final cheque = await _cheque(chequeId);
      if (confirmedAmount <= 0 || confirmedAmount > cheque.chequeAmount) {
        throw const AppException(AppErrorCode.invalidConfirmedAmount);
      }
      final record = snapshot.payment(cheque.incomingPaymentId);
      if (record == null) throw const AppException(AppErrorCode.recordNotFound);
      final now = _clock.now();

      // If the bank paid less than the cheque, the sales it settled get less:
      // the most recently added allocations are reduced first.
      var excess = record.allocated - confirmedAmount;
      final reduced = <Map<String, Object?>>[];
      if (excess > 0) {
        for (final a in record.allocations.reversed) {
          if (excess <= 0) break;
          final cut = excess < a.allocatedAmount ? excess : a.allocatedAmount;
          excess -= cut;
          final left = a.allocatedAmount - cut;
          reduced.add({'saleId': a.saleId, 'from': a.allocatedAmount, 'to': left});
          await (_db.update(_db.paymentAllocations)..where((x) => x.id.equals(a.id))).write(
            PaymentAllocationsCompanion(
              allocatedAmount: left > 0 ? Value(left) : const Value.absent(),
              deletedAt: left > 0 ? const Value.absent() : Value(now),
              updatedAt: Value(now),
              syncStatus: const Value(SyncStatus.pending),
            ),
          );
        }
      }
      if (_isVoid(cheque.status)) {
        // Re-check against the reduced allocations.
        final fresh = await LedgerSnapshot.load(_db);
        _requireCapacity(fresh, cheque.incomingPaymentId);
      }
      await (_db.update(_db.cheques)..where((c) => c.id.equals(chequeId))).write(
        ChequesCompanion(
          status: const Value(ChequeStatus.cleared),
          clearanceDate: Value(clearanceDate),
          confirmedAmount: Value(confirmedAmount),
          remarks: remarks == null ? const Value.absent() : Value(cleanOptional(remarks)),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      await _touchPayment(cheque.incomingPaymentId, now);
      await _audit.log(
        chequeId,
        'cheque',
        'payment_confirmed',
        previous: {'status': cheque.status.name},
        next: {
          'status': ChequeStatus.cleared.name,
          'clearanceDate': clearanceDate.toUtc().toIso8601String(),
          'confirmedAmount': confirmedAmount,
          if (reduced.isNotEmpty) 'allocationsReduced': reduced,
        },
      );
    });
  }

  Future<Cheque> _cheque(String chequeId) async {
    final c = await (_db.select(_db.cheques)
          ..where((c) => c.id.equals(chequeId) & c.deletedAt.isNull()))
        .getSingleOrNull();
    if (c == null) throw const AppException(AppErrorCode.recordNotFound);
    return c;
  }

  static bool _isVoid(ChequeStatus s) => s == ChequeStatus.bounced || s == ChequeStatus.cancelled;

  /// A payment coming back to life must not push any sale over its total.
  void _requireCapacity(LedgerSnapshot snapshot, String paymentId) {
    final record = snapshot.payment(paymentId);
    if (record == null) return;
    for (final a in record.allocations) {
      final sale = snapshot.sales.where((s) => s.id == a.saleId).firstOrNull;
      if (sale == null) throw const AppException(AppErrorCode.saleNotFound);
      final others = snapshot.allocatedToSale(a.saleId, ignorePaymentId: paymentId);
      if (others + a.allocatedAmount > sale.totalAmount) {
        throw const AppException(AppErrorCode.overAllocation);
      }
    }
  }

  void _requireUniqueCheque(
    LedgerSnapshot snapshot,
    String number,
    String bank, {
    required String? exceptPaymentId,
  }) {
    // Cheques are saved without a number now, so only older ones that have
    // one can be compared.
    if (!hasChequeNumber(number)) return;
    final n = number.trim().toLowerCase();
    final b = bank.trim().toLowerCase();
    for (final p in snapshot.payments) {
      final c = p.cheque;
      if (c == null || p.payment.id == exceptPaymentId) continue;
      if (_isVoid(c.status)) continue;
      if (c.chequeNumber.trim().toLowerCase() == n && c.bankName.trim().toLowerCase() == b) {
        throw const AppException(AppErrorCode.duplicateCheque);
      }
    }
  }

  // =====================================================================
  // Shared
  // =====================================================================

  /// Validates and merges [requested]; returns the allocations to store.
  List<AllocationInput> _checkAllocations(
    LedgerSnapshot snapshot, {
    required String customerId,
    required int paymentAmount,
    required List<AllocationInput> requested,
    required bool keepRemainderAsCredit,
    required String? ignorePaymentId,
  }) {
    final merged = <String, int>{};
    for (final a in requested) {
      if (a.amount <= 0) throw const AppException(AppErrorCode.invalidAmount);
      merged[a.saleId] = (merged[a.saleId] ?? 0) + a.amount;
    }
    var sum = 0;
    for (final e in merged.entries) {
      final sale = snapshot.sales.where((s) => s.id == e.key).firstOrNull;
      if (sale == null || sale.customerId != customerId) {
        throw const AppException(AppErrorCode.saleNotFound);
      }
      final room = sale.totalAmount - snapshot.allocatedToSale(e.key, ignorePaymentId: ignorePaymentId);
      if (e.value > room) throw const AppException(AppErrorCode.overAllocation);
      sum += e.value;
    }
    if (sum > paymentAmount) throw const AppException(AppErrorCode.overAllocation);
    if (sum < paymentAmount && !keepRemainderAsCredit) {
      throw const AppException(AppErrorCode.unallocatedAmount);
    }
    return [for (final e in merged.entries) AllocationInput(saleId: e.key, amount: e.value)];
  }

  Future<void> _insertAllocations(String paymentId, List<AllocationInput> list, DateTime now) async {
    for (final a in list) {
      await _db.into(_db.paymentAllocations).insert(
        PaymentAllocationsCompanion.insert(
          id: _ids.newId(),
          incomingPaymentId: paymentId,
          saleId: a.saleId,
          allocatedAmount: a.amount,
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
        ),
      );
    }
  }

  Future<void> _touchPayment(String paymentId, DateTime now) =>
      (_db.update(_db.incomingPayments)..where((p) => p.id.equals(paymentId))).write(
        IncomingPaymentsCompanion(updatedAt: Value(now), syncStatus: const Value(SyncStatus.pending)),
      );

  ({
    PaymentAllocationsCompanion allocations,
    ChequesCompanion cheques,
    IncomingPaymentsCompanion payments,
  })
  _deleted(DateTime now) => (
    allocations: PaymentAllocationsCompanion(
      deletedAt: Value(now), updatedAt: Value(now), syncStatus: const Value(SyncStatus.pending)),
    cheques: ChequesCompanion(
      deletedAt: Value(now), updatedAt: Value(now), syncStatus: const Value(SyncStatus.pending)),
    payments: IncomingPaymentsCompanion(
      deletedAt: Value(now), updatedAt: Value(now), syncStatus: const Value(SyncStatus.pending)),
  );

  static String _limit(String s, int max) => s.length > max ? s.substring(0, max) : s;
}

class _PricedLine {
  const _PricedLine(this.productId, this.name, this.quantityMilli, this.unit, this.rate, this.lineTotal);

  final String productId;
  final String name;
  final int quantityMilli;
  final String unit;
  final int rate;
  final int lineTotal;
}
