import 'package:business_payment_register/core/database/default_data.dart';
import 'package:business_payment_register/core/utils/app_exception.dart';
import 'package:business_payment_register/core/utils/date_ranges.dart';
import 'package:business_payment_register/features/sales/domain/sales_models.dart';
import 'package:business_payment_register/shared/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_db.dart';

Matcher throwsCode(AppErrorCode code) =>
    throwsA(isA<AppException>().having((e) => e.code, 'code', code));

int rs(int rupees) => rupees * 100;

void main() {
  late TestRepos r;
  late String abc; // customer
  late DateTime day;

  setUp(() async {
    r = TestRepos.create(now: DateTime(2026, 12, 12, 10));
    day = r.clock.now();
    abc = await r.customers.addCustomer(const CustomerInput(name: 'ABC Trading', phone: '9811111111'));
  });
  tearDown(() => r.db.close());

  /// The example from the specification: Paddy 2,000 KG @ 35 + Maize 1,000 KG @ 30.
  Future<String> specSale() => r.sales.addSale(
    SaleInput(
      customerId: abc,
      date: day,
      lines: [
        SaleLineInput(
          productId: DefaultProducts.paddyId,
          quantityMilli: Qty.parse('2000')!,
          unit: 'KG',
          ratePerUnit: rs(35),
        ),
        SaleLineInput(
          productId: DefaultProducts.maizeId,
          quantityMilli: Qty.parse('1000')!,
          unit: 'KG',
          ratePerUnit: rs(30),
        ),
      ],
    ),
  );

  Future<String> chequePayment(
    String sale,
    int rupees, {
    String number = '1001',
    String bank = 'Nabil Bank',
    List<AllocationInput>? allocations,
    bool credit = false,
  }) => r.sales.addIncomingPayment(
    IncomingPaymentInput(
      customerId: abc,
      method: IncomingMethod.cheque,
      amount: rs(rupees),
      date: day,
      allocations: allocations ?? [AllocationInput(saleId: sale, amount: rs(rupees))],
      keepRemainderAsCredit: credit,
      cheque: ChequeInput(number: number, bank: bank, chequeDate: DateTime(2026, 12, 20)),
    ),
  );

  group('quantity and money arithmetic', () {
    test('parses, formats and multiplies exactly', () {
      expect(Qty.parse('2,000'), 2000000);
      expect(Qty.parse('2.5'), 2500);
      expect(Qty.parse('२५०'), 250000);
      expect(Qty.parse('0'), isNull);
      expect(Qty.parse('1.2345'), isNull);
      expect(Qty.parse('abc'), isNull);
      expect(Qty.format(2000000), '2,000');
      expect(Qty.format(2500), '2.5');
      expect(Qty.lineTotal(2000000, rs(35)), rs(70000));
      // 0.333 units at NPR 10 = 3.33 -> 333 paisa, rounded once.
      expect(Qty.lineTotal(333, rs(10)), 333);
      expect(Qty.lineTotal(1, 1), isNull, reason: 'rounds to zero paisa');
    });
  });

  group('sales', () {
    test('a multi-product sale totals correctly and keeps its own rates', () async {
      final id = await specSale();
      var ledger = await r.sales.loadLedger();
      final sale = ledger.sale(id)!;
      expect(sale.sale.totalAmount, rs(100000));
      expect(sale.items.map((i) => i.lineTotal), [rs(70000), rs(30000)]);
      expect(sale.items.first.productNameSnapshot, 'Paddy');
      expect(sale.money.outstanding, rs(100000));
      expect(sale.money.confirmed, 0);

      // Renaming the product and changing its default unit must not touch history.
      await r.products.updateProduct(DefaultProducts.paddyId, name: 'Dhaan', unit: 'Quintal');
      ledger = await r.sales.loadLedger();
      expect(ledger.sale(id)!.items.first.productNameSnapshot, 'Paddy');
      expect(ledger.sale(id)!.items.first.unit, 'KG');
      expect(ledger.sale(id)!.items.first.ratePerUnit, rs(35));
    });

    test('saving the same sale twice stores it once', () async {
      final input = SaleInput(
        customerId: abc,
        date: day,
        lines: [
          SaleLineInput(productId: DefaultProducts.riceId, quantityMilli: 1000, unit: 'Sack', ratePerUnit: rs(500)),
        ],
      );
      await r.sales.addSale(input, id: '11111111-1111-4111-8111-111111111111');
      await r.sales.addSale(input, id: '11111111-1111-4111-8111-111111111111');
      expect((await r.sales.loadLedger()).sales, hasLength(1));
    });

    test('invalid sales are refused', () async {
      expect(
        () => r.sales.addSale(SaleInput(customerId: abc, date: day, lines: const [])),
        throwsCode(AppErrorCode.linesRequired),
      );
      expect(
        () => r.sales.addSale(
          SaleInput(
            customerId: abc,
            date: day,
            lines: const [
              SaleLineInput(productId: DefaultProducts.riceId, quantityMilli: 0, unit: 'KG', ratePerUnit: 100),
            ],
          ),
        ),
        throwsCode(AppErrorCode.invalidQuantity),
      );
      expect(
        () => r.sales.addSale(
          SaleInput(
            customerId: 'nobody',
            date: day,
            lines: const [
              SaleLineInput(productId: DefaultProducts.riceId, quantityMilli: 1000, unit: 'KG', ratePerUnit: 100),
            ],
          ),
        ),
        throwsCode(AppErrorCode.customerNotFound),
      );
    });

    test('editing recalculates, keeps the old lines out of totals and writes an audit trail', () async {
      final id = await specSale();
      await r.sales.updateSale(
        id,
        SaleInput(
          customerId: abc,
          date: day,
          lines: [
            SaleLineInput(
              productId: DefaultProducts.paddyId,
              quantityMilli: 1000000,
              unit: 'KG',
              ratePerUnit: rs(40),
            ),
          ],
        ),
      );
      final ledger = await r.sales.loadLedger();
      expect(ledger.sale(id)!.sale.totalAmount, rs(40000));
      expect(ledger.sale(id)!.items, hasLength(1));
      final logs = await r.db.select(r.db.auditLogs).get();
      expect(logs.where((l) => l.recordId == id).map((l) => l.action), containsAll(['created', 'updated']));
      final old = logs.firstWhere((l) => l.action == 'updated').previousValue!;
      expect(old, contains('7000000'), reason: 'the previous line total (NPR 70,000 in paisa) is preserved');
      // The replaced lines are kept (voided) rather than overwritten.
      expect(await r.db.select(r.db.saleItems).get(), hasLength(3));
    });

    test('a sale with payments cannot be deleted, and cannot be edited below what was paid', () async {
      final id = await specSale();
      await r.sales.addIncomingPayment(
        IncomingPaymentInput(
          customerId: abc,
          method: IncomingMethod.cash,
          amount: rs(60000),
          date: day,
          allocations: [AllocationInput(saleId: id, amount: rs(60000))],
        ),
      );
      expect(() => r.sales.deleteSale(id), throwsCode(AppErrorCode.saleHasPayments));
      expect(
        () => r.sales.updateSale(
          id,
          SaleInput(
            customerId: abc,
            date: day,
            lines: [
              SaleLineInput(productId: DefaultProducts.riceId, quantityMilli: 1000, unit: 'KG', ratePerUnit: rs(100)),
            ],
          ),
        ),
        throwsCode(AppErrorCode.saleTotalBelowPayments),
      );
    });

    test('deleting a sale hides it and restoring brings it back', () async {
      final id = await specSale();
      await r.sales.deleteSale(id);
      expect((await r.sales.loadLedger()).sales, isEmpty);
      expect(await r.sales.watchDeletedSales().first, hasLength(1));
      await r.sales.restoreSale(id);
      final ledger = await r.sales.loadLedger();
      expect(ledger.sale(id)!.items, hasLength(2));
      expect(ledger.sale(id)!.sale.totalAmount, rs(100000));
    });
  });

  group('payments and cheques', () {
    test('instalments follow the specification example exactly', () async {
      final sale = await specSale();
      final first = await chequePayment(sale, 40000, number: '1001');
      final second = await chequePayment(sale, 30000, number: '1002');

      // Initially nothing is confirmed.
      var ledger = await r.sales.loadLedger();
      var money = ledger.sale(sale)!.money;
      var customer = ledger.customerSummary(ledger.customers[abc]!);
      expect(money.confirmed, 0);
      expect(customer.pendingCheques, rs(70000));
      expect(money.outstanding, rs(100000));
      expect(customer.outstanding, rs(100000));

      // First cheque clears.
      final c1 = ledger.chequeOf(first)!.cheque;
      await r.sales.confirmCheque(c1.id, clearanceDate: day, confirmedAmount: rs(40000));
      ledger = await r.sales.loadLedger();
      money = ledger.sale(sale)!.money;
      customer = ledger.customerSummary(ledger.customers[abc]!);
      expect(money.confirmed, rs(40000));
      expect(customer.pendingCheques, rs(30000));
      expect(money.outstanding, rs(60000));

      // Second cheque clears.
      final c2 = ledger.chequeOf(second)!.cheque;
      await r.sales.confirmCheque(c2.id, clearanceDate: day, confirmedAmount: rs(30000));
      ledger = await r.sales.loadLedger();
      money = ledger.sale(sale)!.money;
      customer = ledger.customerSummary(ledger.customers[abc]!);
      expect(money.confirmed, rs(70000));
      expect(customer.pendingCheques, 0);
      expect(money.outstanding, rs(30000));
    });

    test('a cheque is never cleared by its date, only by the owner', () async {
      final sale = await specSale();
      final id = await r.sales.addIncomingPayment(
        IncomingPaymentInput(
          customerId: abc,
          method: IncomingMethod.cheque,
          amount: rs(10000),
          date: DateTime(2026, 1, 1),
          allocations: [AllocationInput(saleId: sale, amount: rs(10000))],
          cheque: ChequeInput(number: '7', bank: 'NIC Asia', chequeDate: DateTime(2026, 1, 5)),
        ),
      );
      final ledger = await r.sales.loadLedger();
      final c = ledger.chequeOf(id)!;
      expect(c.cheque.status, ChequeStatus.received);
      expect(c.record.state, PaymentState.pending);
      expect(ledger.confirmedIncoming(null), 0);
      expect(c.cheque.receivedDate, DateTime(2026, 1, 1));
      expect(c.cheque.chequeDate, DateTime(2026, 1, 5), reason: 'dates are stored separately');
    });

    test('cash and bank transfer count immediately; pending cheques never do', () async {
      final sale = await specSale();
      await r.sales.addIncomingPayment(
        IncomingPaymentInput(
          customerId: abc,
          method: IncomingMethod.bankTransfer,
          amount: rs(20000),
          date: day,
          allocations: [AllocationInput(saleId: sale, amount: rs(20000))],
        ),
      );
      await chequePayment(sale, 50000);
      final ledger = await r.sales.loadLedger();
      expect(ledger.confirmedIncoming(null), rs(20000));
      expect(ledger.totalPendingCheques, rs(50000));
      expect(ledger.sale(sale)!.money.outstanding, rs(80000));
      final summary = ledger.incomingSummary(DateRange.day(day));
      expect(summary.salesRecorded, rs(100000));
      expect(summary.confirmedIncoming, rs(20000));
      expect(summary.pendingCheques, rs(50000));
      expect(summary.outstanding, rs(80000));
    });

    test('a bounced cheque restores the outstanding amount and can be re-presented', () async {
      final sale = await specSale();
      final id = await chequePayment(sale, 40000);
      var ledger = await r.sales.loadLedger();
      final chequeId = ledger.chequeOf(id)!.cheque.id;
      await r.sales.changeChequeStatus(chequeId, ChequeStatus.deposited, date: day);
      await r.sales.confirmCheque(chequeId, clearanceDate: day, confirmedAmount: rs(40000));
      ledger = await r.sales.loadLedger();
      expect(ledger.sale(sale)!.money.outstanding, rs(60000));

      await r.sales.changeChequeStatus(chequeId, ChequeStatus.bounced);
      ledger = await r.sales.loadLedger();
      expect(ledger.sale(sale)!.money.outstanding, rs(100000));
      expect(ledger.sale(sale)!.money.pending, 0);
      expect(ledger.totalPendingCheques, 0);
      expect(ledger.confirmedIncoming(null), 0);
      expect(ledger.chequeOf(id)!.cheque.clearanceDate, isNull);

      // The same cheque may be recorded again after it bounced.
      final again = await chequePayment(sale, 40000);
      expect(again, isNot(id));
    });

    test('a bank paying less than the cheque reduces what it settles', () async {
      final sale = await specSale();
      final id = await chequePayment(sale, 40000);
      final ledger = await r.sales.loadLedger();
      await r.sales.confirmCheque(
        ledger.chequeOf(id)!.cheque.id,
        clearanceDate: day,
        confirmedAmount: rs(35000),
      );
      final after = await r.sales.loadLedger();
      expect(after.sale(sale)!.money.confirmed, rs(35000));
      expect(after.confirmedIncoming(null), rs(35000));
      expect(
        () => r.sales.confirmCheque(
          after.chequeOf(id)!.cheque.id,
          clearanceDate: day,
          confirmedAmount: rs(50000),
        ),
        throwsCode(AppErrorCode.invalidConfirmedAmount),
      );
    });

    test('one cheque can settle several sales', () async {
      final a = await specSale();
      final b = await r.sales.addSale(
        SaleInput(
          customerId: abc,
          date: day,
          lines: [
            SaleLineInput(productId: DefaultProducts.juteId, quantityMilli: 500000, unit: 'KG', ratePerUnit: rs(20)),
          ],
        ),
      );
      final id = await chequePayment(
        a,
        105000,
        allocations: [
          AllocationInput(saleId: a, amount: rs(100000)),
          AllocationInput(saleId: b, amount: rs(5000)),
        ],
      );
      var ledger = await r.sales.loadLedger();
      await r.sales.confirmCheque(ledger.chequeOf(id)!.cheque.id, clearanceDate: day, confirmedAmount: rs(105000));
      ledger = await r.sales.loadLedger();
      expect(ledger.sale(a)!.money.outstanding, 0);
      expect(ledger.sale(b)!.money.confirmed, rs(5000));
      expect(ledger.sale(b)!.money.outstanding, rs(5000));
    });

    test('a cheque needs only a bank, not a number', () async {
      final sale = await specSale();
      await chequePayment(sale, 40000, number: '');
      await chequePayment(sale, 30000, number: '', bank: 'Nabil Bank');
      final cheques = (await r.sales.loadLedger()).cheques();
      expect(cheques, hasLength(2));
      expect(cheques.map((c) => hasChequeNumber(c.cheque.chequeNumber)), everyElement(isFalse));
      expect(() => chequePayment(sale, 1000, number: '', bank: ' '), throwsCode(AppErrorCode.chequeDetailsRequired));
    });

    test('over-allocation and duplicates are prevented; credit must be explicit', () async {
      final sale = await specSale();
      await chequePayment(sale, 90000, number: '55');
      // Only 10,000 of the sale is still open.
      expect(() => chequePayment(sale, 20000, number: '56'), throwsCode(AppErrorCode.overAllocation));
      // The same cheque number at the same bank is a duplicate.
      expect(() => chequePayment(sale, 5000, number: '55'), throwsCode(AppErrorCode.duplicateCheque));
      expect(() => chequePayment(sale, 5000, number: ' 55 ', bank: 'nabil bank'), throwsCode(AppErrorCode.duplicateCheque));
      // Paying more than the allocation needs an explicit credit choice.
      expect(
        () => chequePayment(sale, 15000, number: '57', allocations: [AllocationInput(saleId: sale, amount: rs(10000))]),
        throwsCode(AppErrorCode.unallocatedAmount),
      );
      final id = await chequePayment(
        sale,
        15000,
        number: '57',
        allocations: [AllocationInput(saleId: sale, amount: rs(10000))],
        credit: true,
      );
      var ledger = await r.sales.loadLedger();
      expect(ledger.totalCredit, 0, reason: 'credit exists only once the cheque clears');
      await r.sales.confirmCheque(ledger.chequeOf(id)!.cheque.id, clearanceDate: day, confirmedAmount: rs(15000));
      ledger = await r.sales.loadLedger();
      expect(ledger.totalCredit, rs(5000));
      expect(ledger.customerSummary(ledger.customers[abc]!).credit, rs(5000));
    });

    test('payment details are required for a cheque, and a payment must belong to the customer', () async {
      final sale = await specSale();
      expect(
        () => r.sales.addIncomingPayment(
          IncomingPaymentInput(
            customerId: abc,
            method: IncomingMethod.cheque,
            amount: rs(100),
            date: day,
            allocations: [AllocationInput(saleId: sale, amount: rs(100))],
          ),
        ),
        throwsCode(AppErrorCode.chequeDetailsRequired),
      );
      final other = await r.customers.addCustomer(const CustomerInput(name: 'XYZ'));
      expect(
        () => r.sales.addIncomingPayment(
          IncomingPaymentInput(
            customerId: other,
            method: IncomingMethod.cash,
            amount: rs(100),
            date: day,
            allocations: [AllocationInput(saleId: sale, amount: rs(100))],
          ),
        ),
        throwsCode(AppErrorCode.saleNotFound),
      );
    });

    test('status changes and confirmations are audited', () async {
      final sale = await specSale();
      final id = await chequePayment(sale, 1000);
      final ledger = await r.sales.loadLedger();
      final chequeId = ledger.chequeOf(id)!.cheque.id;
      await r.sales.changeChequeStatus(chequeId, ChequeStatus.deposited, date: day);
      await r.sales.confirmCheque(chequeId, clearanceDate: day, confirmedAmount: rs(1000), remarks: 'ok');
      final logs = await r.db.select(r.db.auditLogs).get();
      expect(
        logs.where((l) => l.recordId == chequeId).map((l) => l.action),
        containsAll(['status_changed', 'payment_confirmed']),
      );
      expect(
        () => r.sales.changeChequeStatus(chequeId, ChequeStatus.cleared),
        throwsCode(AppErrorCode.invalidChequeChange),
        reason: 'clearing is only possible through Confirm Payment',
      );
    });

    test('voiding a payment removes it from totals and restoring brings it back', () async {
      final sale = await specSale();
      final id = await r.sales.addIncomingPayment(
        IncomingPaymentInput(
          customerId: abc,
          method: IncomingMethod.cash,
          amount: rs(25000),
          date: day,
          allocations: [AllocationInput(saleId: sale, amount: rs(25000))],
        ),
      );
      await r.sales.deletePayment(id);
      var ledger = await r.sales.loadLedger();
      expect(ledger.sale(sale)!.money.outstanding, rs(100000));
      expect(await r.sales.watchDeletedPayments().first, hasLength(1));
      await r.sales.restorePayment(id);
      ledger = await r.sales.loadLedger();
      expect(ledger.sale(sale)!.money.confirmed, rs(25000));
    });

    test('changing what a payment settles uses the customer credit', () async {
      final sale = await specSale();
      final id = await r.sales.addIncomingPayment(
        IncomingPaymentInput(
          customerId: abc,
          method: IncomingMethod.cash,
          amount: rs(10000),
          date: day,
          keepRemainderAsCredit: true,
        ),
      );
      var ledger = await r.sales.loadLedger();
      expect(ledger.totalCredit, rs(10000));
      expect(ledger.sale(sale)!.money.confirmed, 0);
      await r.sales.replaceAllocations(id, [AllocationInput(saleId: sale, amount: rs(10000))]);
      ledger = await r.sales.loadLedger();
      expect(ledger.totalCredit, 0);
      expect(ledger.sale(sale)!.money.confirmed, rs(10000));
    });
  });

  group('goods sold with a payment', () {
    const saleId = '22222222-2222-4222-8222-222222222222';
    SaleInput paddy(String quantity, int rupeesPerKg) => SaleInput(
      customerId: abc,
      date: day,
      lines: [
        SaleLineInput(
          productId: DefaultProducts.paddyId,
          quantityMilli: Qty.parse(quantity)!,
          unit: 'KG',
          ratePerUnit: rs(rupeesPerKg),
        ),
      ],
    );
    IncomingPaymentInput cheque(int rupees, {String bank = 'Nepal Bank', int? allocate, bool credit = false}) =>
        IncomingPaymentInput(
          customerId: abc,
          method: IncomingMethod.cheque,
          amount: rs(rupees),
          date: day,
          allocations: [AllocationInput(saleId: saleId, amount: rs(allocate ?? rupees))],
          keepRemainderAsCredit: credit,
          cheque: ChequeInput(bank: bank, chequeDate: DateTime(2026, 12, 20)),
        );

    test('are saved as a sale with its quantity, settled by the payment', () async {
      await r.sales.addSaleWithPayment(paddy('2,500', 40), cheque(100000), saleId: saleId);
      final ledger = await r.sales.loadLedger();
      final sale = ledger.sale(saleId)!;
      expect(sale.sale.customerId, abc);
      expect(sale.sale.totalAmount, rs(100000));
      expect(sale.items.single.productNameSnapshot, 'Paddy');
      expect(sale.items.single.quantityMilli, 2500000);
      expect(sale.items.single.unit, 'KG');
      expect(sale.items.single.ratePerUnit, rs(40));
      // A received cheque is linked to the sale but is not money yet.
      expect(sale.money.pending, rs(100000));
      expect(sale.money.confirmed, 0);
      final payment = ledger.payments.single;
      expect(payment.payment.customerId, abc);
      expect(payment.allocated, rs(100000));
      expect(payment.allocations.map((a) => (a.saleId, a.allocatedAmount)), [(saleId, rs(100000))]);
    });

    test('a part payment leaves the rest of the goods to receive', () async {
      await r.sales.addSaleWithPayment(paddy('2,500', 40), cheque(60000), saleId: saleId);
      final ledger = await r.sales.loadLedger();
      final id = ledger.payments.single.payment.id;
      await r.sales.confirmCheque(ledger.chequeOf(id)!.cheque.id, clearanceDate: day, confirmedAmount: rs(60000));
      final money = (await r.sales.loadLedger()).sale(saleId)!.money;
      expect(money.confirmed, rs(60000));
      expect(money.outstanding, rs(40000));
    });

    test('if the payment is refused, the goods are not saved either', () async {
      // A cheque needs a bank.
      await expectLater(
        r.sales.addSaleWithPayment(paddy('100', 40), cheque(4000, bank: ' '), saleId: saleId),
        throwsCode(AppErrorCode.chequeDetailsRequired),
      );
      // Paying more to the goods than they are worth.
      await expectLater(
        r.sales.addSaleWithPayment(paddy('100', 40), cheque(5000), saleId: saleId),
        throwsCode(AppErrorCode.overAllocation),
      );
      final ledger = await r.sales.loadLedger();
      expect(ledger.sales, isEmpty);
      expect(ledger.payments, isEmpty);

      // The same goods and payment, put right, save normally.
      await r.sales.addSaleWithPayment(paddy('100', 40), cheque(5000, allocate: 4000, credit: true), saleId: saleId);
      final saved = await r.sales.loadLedger();
      expect(saved.sales, hasLength(1));
      expect(saved.payments.single.allocated, rs(4000));
    });

    test('the sale and the payment must be for the same customer', () async {
      final other = await r.customers.addCustomer(const CustomerInput(name: 'XYZ'));
      final sale = SaleInput(customerId: other, date: day, lines: paddy('1', 40).lines);
      await expectLater(
        r.sales.addSaleWithPayment(sale, cheque(40), saleId: saleId),
        throwsCode(AppErrorCode.customerNotFound),
      );
      expect((await r.sales.loadLedger()).sales, isEmpty);
    });
  });

  group('customers and products', () {
    test('a customer with records can only be archived', () async {
      await specSale();
      expect(() => r.customers.deleteCustomer(abc), throwsCode(AppErrorCode.customerHasRecords));
      await r.customers.setArchived(abc, true);
      expect(
        () => r.sales.addSale(
          SaleInput(
            customerId: abc,
            date: day,
            lines: const [
              SaleLineInput(productId: DefaultProducts.riceId, quantityMilli: 1000, unit: 'KG', ratePerUnit: 100),
            ],
          ),
        ),
        throwsCode(AppErrorCode.customerArchived),
      );
      final empty = await r.customers.addCustomer(const CustomerInput(name: 'Empty Co'));
      await r.customers.deleteCustomer(empty);
      expect((await r.sales.loadLedger()).liveCustomers.map((c) => c.id), isNot(contains(empty)));
    });

    test('product names are unique, units are never converted, defaults exist', () async {
      final products = await r.products.getProducts();
      expect(products.map((p) => p.name), unorderedEquals(['Paddy', 'Maize', 'Jute', 'Wheat', 'Rice']));
      expect(() => r.products.addProduct('paddy'), throwsCode(AppErrorCode.duplicateName));
      final mustard = await r.products.addProduct('Mustard', unit: 'Bori');
      expect(await r.products.knownUnits(), ['KG', 'Quintal', 'Metric Ton', 'Sack', 'Bori']);
      await r.products.setArchived(mustard, true);
      expect((await r.products.getProducts()).last.isArchived, isTrue);

      // Same product sold in two units is reported separately.
      await r.sales.addSale(
        SaleInput(
          customerId: abc,
          date: day,
          lines: [
            SaleLineInput(productId: DefaultProducts.riceId, quantityMilli: 100000, unit: 'KG', ratePerUnit: rs(60)),
            SaleLineInput(productId: DefaultProducts.riceId, quantityMilli: 2000, unit: 'Quintal', ratePerUnit: rs(5000)),
          ],
        ),
      );
      final report = (await r.sales.loadLedger()).productReport(DefaultProducts.riceId, null)!;
      expect(report.byUnit.map((p) => p.unit).toSet(), {'KG', 'Quintal'});
      expect(report.byUnit.firstWhere((p) => p.unit == 'KG').averageRate, rs(60));
      expect(report.transactions, 1);
    });
  });

  group('reports', () {
    test('period report groups by product, customer and day', () async {
      await specSale();
      final other = await r.customers.addCustomer(const CustomerInput(name: 'XYZ Mills'));
      await r.sales.addSale(
        SaleInput(
          customerId: other,
          date: day.add(const Duration(days: 1)),
          lines: [
            SaleLineInput(productId: DefaultProducts.paddyId, quantityMilli: 1000000, unit: 'KG', ratePerUnit: rs(37)),
          ],
        ),
      );
      final ledger = await r.sales.loadLedger();
      final report = ledger.salesReport(DateRange.month(day));
      expect(report.saleCount, 2);
      expect(report.totalAmount, rs(137000));
      final paddy = report.products.firstWhere((p) => p.name == 'Paddy');
      expect(paddy.quantityMilli, 3000000);
      expect(paddy.amount, rs(107000));
      expect(paddy.averageRate, 3567, reason: '107000 / 3000 = 35.67');
      expect(report.customers.first.customer.name, 'ABC Trading');
      expect(report.days, hasLength(2));
      expect(ledger.salesReport(DateRange.day(day)).saleCount, 1);
    });

    test('sales never leak into person payments or expenses', () async {
      await specSale();
      final report = await r.reports.loadReport(DateRange.day(day));
      expect(report.outgoing, 0);
      expect(report.payments.count, 0);
    });
  });
}
