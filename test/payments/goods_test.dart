import 'package:business_payment_register/core/backup/cloud_sync_service.dart';
import 'package:business_payment_register/core/backup/local_backup_service.dart';
import 'package:business_payment_register/core/backup/record_codec.dart';
import 'package:business_payment_register/core/utils/app_exception.dart';
import 'package:business_payment_register/features/payments/domain/payment_models.dart';
import 'package:business_payment_register/features/people/domain/person_models.dart';
import 'package:business_payment_register/shared/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_remote_store.dart';
import '../helpers/test_db.dart';

void main() {
  late TestRepos r;
  late String client;

  setUp(() async {
    r = TestRepos.create();
    client = await r.people.addPerson(const PersonInput(name: 'Hari Farmer', category: PersonCategory.client));
  });
  tearDown(() => r.db.close());

  Future<String> pay({
    required int rupees,
    PaymentType type = PaymentType.normal,
    GoodsInput? goods,
  }) => r.payments.addPayment(
    PaymentInput(
      personId: client,
      amount: rupees * 100,
      type: type,
      purpose: 'Paddy',
      date: r.clock.now(),
      goods: goods,
    ),
  );

  const paddy = GoodsInput(name: 'Paddy', quantityMilli: 2000000, unit: 'KG', ratePaisa: 3500);

  test('an advance keeps the promised quantity and the agreed rate', () async {
    final id = await pay(rupees: 20000, type: PaymentType.advance, goods: paddy);
    final p = (await r.payments.getPayment(id))!.payment;
    expect(p.hasGoods, isTrue);
    expect(p.goodsName, 'Paddy');
    expect(p.goodsQuantityMilli, 2000000);
    expect(p.goodsUnit, 'KG');
    expect(p.goodsRate, 3500);
    // 2,000 KG at NPR 35 is NPR 70,000; the advance is part of it.
    expect(p.goodsValue, 7000000);
    expect(p.amount, 2000000);
  });

  test('a normal payment can record what was bought', () async {
    final id = await pay(rupees: 70000, goods: paddy);
    final p = (await r.payments.getPayment(id))!.payment;
    expect(p.goodsValue, p.amount);
  });

  test('goods are optional and payments without them are unchanged', () async {
    final id = await pay(rupees: 500);
    final p = (await r.payments.getPayment(id))!.payment;
    expect(p.hasGoods, isFalse);
    expect(p.goodsValue, isNull);
  });

  test('units are kept as typed, never converted', () async {
    final id = await pay(
      rupees: 1000,
      goods: const GoodsInput(quantityMilli: 15500, unit: 'Quintal', ratePaisa: 450000),
    );
    final p = (await r.payments.getPayment(id))!.payment;
    expect((p.goodsUnit, p.goodsQuantityMilli, p.goodsRate), ('Quintal', 15500, 450000));
    expect(p.goodsName, isNull);
  });

  test('a zero quantity or rate is refused', () async {
    expect(
      () => pay(rupees: 100, goods: const GoodsInput(quantityMilli: 0, unit: 'KG', ratePaisa: 3500)),
      throwsA(isA<AppException>().having((e) => e.code, 'code', AppErrorCode.invalidQuantity)),
    );
    expect(
      () => pay(rupees: 100, goods: const GoodsInput(quantityMilli: 1000, unit: 'KG', ratePaisa: 0)),
      throwsA(isA<AppException>().having((e) => e.code, 'code', AppErrorCode.invalidAmount)),
    );
    expect(await r.payments.getPayments(const PaymentFilter()), isEmpty);
  });

  test('goods can be added, changed and removed when editing', () async {
    final id = await pay(rupees: 20000, type: PaymentType.advance);
    PaymentInput input(GoodsInput? goods) => PaymentInput(
      personId: client,
      amount: 2000000,
      type: PaymentType.advance,
      purpose: 'Paddy',
      date: r.clock.now(),
      goods: goods,
    );
    await r.payments.updatePayment(id, input(paddy));
    expect((await r.payments.getPayment(id))!.payment.goodsRate, 3500);
    await r.payments.updatePayment(
      id,
      input(const GoodsInput(name: 'Paddy', quantityMilli: 3000000, unit: 'KG', ratePaisa: 4000)),
    );
    expect((await r.payments.getPayment(id))!.payment.goodsValue, 12000000);
    await r.payments.updatePayment(id, input(null));
    expect((await r.payments.getPayment(id))!.payment.hasGoods, isFalse);
  });

  test('goods survive a local backup, restore and cloud sync', () async {
    await pay(rupees: 20000, type: PaymentType.advance, goods: paddy);
    await pay(rupees: 100);

    final other = TestRepos.create();
    addTearDown(other.db.close);
    final service = LocalBackupService(r.db, clock: r.clock);
    final doc = await service.export();
    final target = LocalBackupService(other.db, clock: other.clock);
    await target.restore(target.parse(doc.json));
    final restored = await other.payments.getPayments(const PaymentFilter());
    expect(restored.where((p) => p.payment.hasGoods), hasLength(1));
    expect(restored.firstWhere((p) => p.payment.hasGoods).payment.goodsRate, 3500);

    final third = TestRepos.create();
    addTearDown(third.db.close);
    final remote = FakeRemoteStore(userId: 'user-1');
    await CloudSyncService(r.db, remote, clock: r.clock).sync();
    // Payments without goods send no goods columns, so a cloud project that
    // has not run migration 0003 still accepts them.
    final sent = remote.tables[SyncTables.payments]!.values.toList();
    expect(sent.where((row) => row.containsKey('goods_rate')), hasLength(1));
    await CloudSyncService(third.db, remote, clock: third.clock).sync(fullRestore: true);
    final fromCloud = await third.payments.getPayments(const PaymentFilter());
    expect(fromCloud.firstWhere((p) => p.payment.hasGoods).payment.goodsQuantityMilli, 2000000);
  });
}
