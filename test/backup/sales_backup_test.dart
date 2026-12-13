import 'dart:convert';

import 'package:business_payment_register/core/backup/cloud_sync_service.dart';
import 'package:business_payment_register/core/backup/local_backup_service.dart';
import 'package:business_payment_register/core/backup/record_codec.dart';
import 'package:business_payment_register/core/database/default_data.dart';
import 'package:business_payment_register/features/sales/domain/ledger.dart';
import 'package:business_payment_register/features/sales/domain/sales_models.dart';
import 'package:business_payment_register/shared/models/enums.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:business_payment_register/core/database/app_database.dart';

import '../helpers/fake_remote_store.dart';
import '../helpers/test_db.dart';

int rs(int rupees) => rupees * 100;

/// Customer, two-line sale, one cleared cheque, one pending cheque, cash.
Future<({String sale, String clearedCheque, String pendingCheque})> seedSales(TestRepos r) async {
  final day = r.clock.now();
  final customer = await r.customers.addCustomer(
    const CustomerInput(name: 'ABC Trading', contactPerson: 'Hari', phone: '9800000001'),
  );
  final sale = await r.sales.addSale(
    SaleInput(
      customerId: customer,
      date: day,
      remarks: 'Season lot',
      lines: [
        SaleLineInput(productId: DefaultProducts.paddyId, quantityMilli: 2000000, unit: 'KG', ratePerUnit: rs(35)),
        SaleLineInput(productId: DefaultProducts.maizeId, quantityMilli: 1000000, unit: 'KG', ratePerUnit: rs(30)),
      ],
    ),
  );
  final first = await r.sales.addIncomingPayment(
    IncomingPaymentInput(
      customerId: customer,
      method: IncomingMethod.cheque,
      amount: rs(40000),
      date: day,
      allocations: [AllocationInput(saleId: sale, amount: rs(40000))],
      cheque: ChequeInput(number: '1001', bank: 'Nabil Bank', chequeDate: DateTime(2026, 12, 15), imagePath: '/phone/only/1001.jpg'),
    ),
  );
  final second = await r.sales.addIncomingPayment(
    IncomingPaymentInput(
      customerId: customer,
      method: IncomingMethod.cheque,
      amount: rs(30000),
      date: day,
      allocations: [AllocationInput(saleId: sale, amount: rs(30000))],
      cheque: ChequeInput(number: '1002', bank: 'Nabil Bank', chequeDate: DateTime(2026, 12, 25)),
    ),
  );
  await r.sales.addIncomingPayment(
    IncomingPaymentInput(
      customerId: customer,
      method: IncomingMethod.cash,
      amount: rs(5000),
      date: day,
      allocations: [AllocationInput(saleId: sale, amount: rs(5000))],
    ),
  );
  final ledger = await r.sales.loadLedger();
  final c1 = ledger.chequeOf(first)!.cheque;
  await r.sales.changeChequeStatus(c1.id, ChequeStatus.deposited, date: day);
  await r.sales.confirmCheque(c1.id, clearanceDate: day, confirmedAmount: rs(40000), remarks: 'Cleared');
  return (sale: sale, clearedCheque: c1.id, pendingCheque: ledger.chequeOf(second)!.cheque.id);
}

void expectSameLedger(LedgerSnapshot a, LedgerSnapshot b, String sale) {
  expect(b.sale(sale)!.sale.totalAmount, a.sale(sale)!.sale.totalAmount);
  expect(b.sale(sale)!.money.confirmed, a.sale(sale)!.money.confirmed);
  expect(b.sale(sale)!.money.pending, a.sale(sale)!.money.pending);
  expect(b.sale(sale)!.money.outstanding, a.sale(sale)!.money.outstanding);
  expect(b.sale(sale)!.items.map((i) => (i.productNameSnapshot, i.quantityMilli, i.ratePerUnit, i.lineTotal)),
      a.sale(sale)!.items.map((i) => (i.productNameSnapshot, i.quantityMilli, i.ratePerUnit, i.lineTotal)));
  expect(b.confirmedIncoming(null), a.confirmedIncoming(null));
  expect(b.totalPendingCheques, a.totalPendingCheques);
  expect(b.cheques().map((c) => (c.cheque.chequeNumber, c.cheque.status, c.cheque.chequeDate, c.cheque.clearanceDate)),
      a.cheques().map((c) => (c.cheque.chequeNumber, c.cheque.status, c.cheque.chequeDate, c.cheque.clearanceDate)));
}

void main() {
  test('sales, payments, cheques and audit logs survive a local backup and restore', () async {
    final a = TestRepos.create();
    final b = TestRepos.create();
    addTearDown(a.db.close);
    addTearDown(b.db.close);
    final ids = await seedSales(a);

    final doc = await LocalBackupService(a.db, clock: a.clock).export();
    expect(doc.counts[SyncTables.sales], 1);
    expect(doc.counts[SyncTables.saleItems], 2);
    expect(doc.counts[SyncTables.incomingPayments], 3);
    expect(doc.counts[SyncTables.cheques], 2);
    expect(doc.counts[SyncTables.allocations], 3);
    expect(doc.counts[SyncTables.customers], 1);
    expect(doc.counts[SyncTables.auditLogs], greaterThan(5));
    expect(doc.json, isNot(contains('/phone/only')), reason: 'cheque photo paths never leave the phone');

    final service = LocalBackupService(b.db, clock: b.clock);
    await service.restore(service.parse(doc.json));
    expectSameLedger(await a.sales.loadLedger(), await b.sales.loadLedger(), ids.sale);
    // Restoring again changes nothing.
    final again = await service.restore(service.parse(doc.json));
    expect(again.applied, 0);
  });

  test('a backup from before the sales module still restores', () async {
    final a = TestRepos.create();
    addTearDown(a.db.close);
    final service = LocalBackupService(a.db, clock: a.clock);
    final doc = await service.export();
    final map = jsonDecode(doc.json) as Map<String, dynamic>;
    final data = map['data'] as Map<String, dynamic>;
    for (final t in [
      SyncTables.customers, SyncTables.products, SyncTables.sales, SyncTables.saleItems,
      SyncTables.incomingPayments, SyncTables.allocations, SyncTables.cheques, SyncTables.auditLogs,
    ]) {
      data.remove(t);
      (map['counts'] as Map<String, dynamic>).remove(t);
    }
    map['checksum'] = LocalBackupService.checksumOf(data);
    map['schema_version'] = 1;
    final preview = service.parse(jsonEncode(map));
    expect(preview.batch.count(SyncTables.sales), 0);
    await service.restore(preview); // must not throw
  });

  test('a backup whose cheque points at a missing payment is rejected, nothing is changed', () async {
    final a = TestRepos.create();
    final b = TestRepos.create();
    addTearDown(a.db.close);
    addTearDown(b.db.close);
    await seedSales(a);
    final service = LocalBackupService(a.db, clock: a.clock);
    final map = jsonDecode((await service.export()).json) as Map<String, dynamic>;
    final data = map['data'] as Map<String, dynamic>;
    data.remove(SyncTables.incomingPayments);
    (map['counts'] as Map<String, dynamic>).remove(SyncTables.incomingPayments);
    map['checksum'] = LocalBackupService.checksumOf(data);
    final other = LocalBackupService(b.db, clock: b.clock);
    await expectLater(() async => other.restore(other.parse(jsonEncode(map))), throwsA(anything));
    expect((await b.sales.loadLedger()).sales, isEmpty);
  });

  test('cloud sync backs up the sales module and restores it on a new phone', () async {
    final a = TestRepos.create();
    final b = TestRepos.create();
    addTearDown(a.db.close);
    addTearDown(b.db.close);
    final ids = await seedSales(a);
    final remote = FakeRemoteStore(userId: 'user-1');

    await CloudSyncService(a.db, remote, clock: a.clock).sync();
    expect(await CloudSyncService(a.db, remote, clock: a.clock).pendingCount(), 0);
    expect(remote.tables[SyncTables.cheques], hasLength(2));
    expect(remote.tables[SyncTables.sales], hasLength(1));
    expect(remote.tables.values.expand((t) => t.values).every((r) => r['user_id'] == 'user-1'), isTrue);

    await CloudSyncService(b.db, remote, clock: b.clock).sync(fullRestore: true);
    expectSameLedger(await a.sales.loadLedger(), await b.sales.loadLedger(), ids.sale);
  });

  test('a cheque status change on one phone reaches the other, and the newest change wins', () async {
    final a = TestRepos.create();
    final b = TestRepos.create();
    addTearDown(a.db.close);
    addTearDown(b.db.close);
    final ids = await seedSales(a);
    final remote = FakeRemoteStore(userId: 'user-1');
    final syncA = CloudSyncService(a.db, remote, clock: a.clock);
    final syncB = CloudSyncService(b.db, remote, clock: b.clock);
    await syncA.sync();
    await syncB.sync();

    // B's owner marks the pending cheque bounced, later than anything on A.
    b.clock.advance(const Duration(hours: 2));
    await b.sales.changeChequeStatus(ids.pendingCheque, ChequeStatus.bounced);
    await syncB.sync();
    await syncA.sync();
    var ledger = await a.sales.loadLedger();
    expect(ledger.chequeOf(ledger.payments.firstWhere((p) => p.cheque?.id == ids.pendingCheque).payment.id)!.cheque.status,
        ChequeStatus.bounced);
    expect(ledger.totalPendingCheques, 0);

    // A's older, stale edit must not overwrite it.
    a.clock.current = a.clock.current.subtract(const Duration(days: 1));
    final stale = await (a.db.select(a.db.cheques)..where((c) => c.id.equals(ids.pendingCheque))).getSingle();
    await (a.db.update(a.db.cheques)..where((c) => c.id.equals(ids.pendingCheque))).write(
      ChequesCompanion(status: const Value(ChequeStatus.deposited), updatedAt: Value(stale.updatedAt.subtract(const Duration(days: 3))), syncStatus: const Value(SyncStatus.pending)),
    );
    await syncA.sync();
    ledger = await b.sales.loadLedger();
    await syncB.sync();
    ledger = await b.sales.loadLedger();
    expect(ledger.payments.firstWhere((p) => p.cheque?.id == ids.pendingCheque).cheque!.status, ChequeStatus.bounced);
  });

  test('the cheque photo path on this phone survives a newer copy arriving from the cloud', () async {
    final a = TestRepos.create();
    final b = TestRepos.create();
    addTearDown(a.db.close);
    addTearDown(b.db.close);
    final ids = await seedSales(a);
    final remote = FakeRemoteStore(userId: 'user-1');
    final syncA = CloudSyncService(a.db, remote, clock: a.clock);
    await syncA.sync();
    await CloudSyncService(b.db, remote, clock: b.clock).sync();

    // A has a photo; B changes the cheque; the update arrives on A.
    b.clock.advance(const Duration(hours: 1));
    await b.sales.changeChequeStatus(ids.clearedCheque, ChequeStatus.bounced);
    await CloudSyncService(b.db, remote, clock: b.clock).sync();
    await syncA.sync();
    final cheque = await (a.db.select(a.db.cheques)..where((c) => c.id.equals(ids.clearedCheque))).getSingle();
    expect(cheque.status, ChequeStatus.bounced);
    expect(cheque.imagePath, '/phone/only/1001.jpg');
  });

  test('if the cloud project lacks the new tables, other data is still backed up and the owner is told', () async {
    final a = TestRepos.create();
    addTearDown(a.db.close);
    await seedSales(a);
    final remote = _MissingTablesRemote(userId: 'user-1');
    final service = CloudSyncService(a.db, remote, clock: a.clock);
    await expectLater(
      service.sync(),
      throwsA(isA<SyncException>().having((e) => e.detail, 'detail', contains('cloud tables missing'))),
    );
    expect(remote.tables[SyncTables.categories], isNotNull, reason: 'old tables were still backed up');
    // Rows for the missing tables stay pending locally; nothing is lost.
    expect(await service.pendingCount(), greaterThan(0));
    expect((await a.sales.loadLedger()).sales, hasLength(1));
  });
}

/// Behaves like a Supabase project where migration 0002 was never run.
class _MissingTablesRemote extends FakeRemoteStore {
  _MissingTablesRemote({super.userId});

  static const _missing = {
    'customers', 'products', 'sales', 'sale_items', 'incoming_payments',
    'cheques', 'payment_allocations', 'audit_logs',
  };

  @override
  Future<void> upsert(String table, List<Map<String, Object?>> rows) {
    if (_missing.contains(table)) throw _missingTable();
    return super.upsert(table, rows);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAfter(String table, int cursor, int limit) {
    if (_missing.contains(table)) throw _missingTable();
    return super.fetchAfter(table, cursor, limit);
  }

  static Object _missingTable() => PostgrestException(message: 'relation does not exist', code: 'PGRST205');
}
