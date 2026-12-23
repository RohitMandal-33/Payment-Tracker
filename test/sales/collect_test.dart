import 'package:business_payment_register/app/localization/generated/app_localizations_en.dart';
import 'package:business_payment_register/core/database/default_data.dart';
import 'package:business_payment_register/core/exports/export_builders.dart';
import 'package:business_payment_register/core/exports/export_document.dart';
import 'package:business_payment_register/core/notifications/reminder_content.dart';
import 'package:business_payment_register/core/notifications/reminder_service.dart';
import 'package:business_payment_register/core/utils/contact_launcher.dart';
import 'package:business_payment_register/core/utils/date_ranges.dart';
import 'package:business_payment_register/features/reports/domain/report_models.dart';
import 'package:business_payment_register/features/sales/data/reminders_repository.dart';
import 'package:business_payment_register/features/sales/domain/sales_models.dart';
import 'package:business_payment_register/shared/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_db.dart';

int rs(int rupees) => rupees * 100;

void main() {
  final l = AppLocalizationsEn();
  late TestRepos r;
  late RemindersRepository reminders;
  late String customer;
  late String sale;
  late String chequeId;
  final day = DateTime(2026, 12, 12, 10);

  setUpAll(() async => initializeDateFormatting());

  setUp(() async {
    r = TestRepos.create(now: day);
    reminders = RemindersRepository(r.db, clock: r.clock);
    customer = await r.customers.addCustomer(const CustomerInput(name: 'ABC Trading'));
    sale = await r.sales.addSale(
      SaleInput(
        customerId: customer,
        date: day,
        lines: [
          SaleLineInput(productId: DefaultProducts.paddyId, quantityMilli: 1000000, unit: 'KG', ratePerUnit: rs(35)),
        ],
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
    await r.sales.addIncomingPayment(
      IncomingPaymentInput(
        customerId: customer,
        method: IncomingMethod.cheque,
        amount: rs(30000),
        date: day,
        allocations: [AllocationInput(saleId: sale, amount: rs(30000))],
        cheque: ChequeInput(number: '1', bank: 'Nabil Bank', chequeDate: DateTime(2026, 12, 20)),
      ),
    );
    chequeId = (await r.sales.loadLedger()).upcomingCheques().single.cheque.id;
  });
  tearDown(() => r.db.close());

  test('the first usable phone number is found', () {
    expect(ContactLauncher.firstNumber('980-000 0001, 041-520000'), '9800000001');
    expect(ContactLauncher.firstNumber('+977 9800000001'), '+9779800000001');
    expect(ContactLauncher.firstNumber('९८०००००००१'), '9800000001');
    expect(ContactLauncher.firstNumber('ask Hari / 9800000002'), '9800000002');
    expect(ContactLauncher.firstNumber('none'), isNull);
    expect(ContactLauncher.firstNumber(null), isNull);
  });

  test('money in by day counts confirmed money only, on the day it cleared', () async {
    final range = DateRange(DateTime(2026, 12), DateTime(2027));
    var ledger = await r.sales.loadLedger();
    expect(ledger.confirmedIncomingByDay(range), {DateTime(2026, 12, 12): rs(5000)});

    await r.sales.confirmCheque(chequeId, clearanceDate: DateTime(2026, 12, 21, 9), confirmedAmount: rs(30000));
    ledger = await r.sales.loadLedger();
    final byDay = ledger.confirmedIncomingByDay(range);
    expect(byDay, {DateTime(2026, 12, 12): rs(5000), DateTime(2026, 12, 21): rs(30000)});
    // The same figure the rest of the app shows.
    expect(byDay.values.reduce((a, b) => a + b), ledger.incomingSummary(range).confirmedIncoming);
  });

  test('reminders say what is due, and stop once it is settled', () async {
    await reminders.set(customer, ReminderKind.customer, DateTime(2026, 12, 15));
    await reminders.set(chequeId, ReminderKind.cheque, DateTime(2026, 12, 20));
    final stored = await reminders.getAll();
    String money(int paisa) => 'NPR ${paisa ~/ 100}';

    var due = buildDueReminders(stored, await r.sales.loadLedger(), l, money);
    expect(due, hasLength(2));
    final forCustomer = due.firstWhere((d) => d.recordId == customer);
    expect(forCustomer.title, contains('ABC Trading'));
    expect(forCustomer.body, contains('NPR 30000'));
    expect(forCustomer.route, '/customer/$customer');
    final forCheque = due.firstWhere((d) => d.recordId == chequeId);
    expect(forCheque.body, allOf(contains('NPR 30000'), contains('Nabil Bank')));

    // Hidden amounts stay off the lock screen.
    final hidden = buildDueReminders(stored, await r.sales.loadLedger(), l, null);
    expect(hidden.every((d) => !d.body.contains('30000')), isTrue);

    await r.sales.confirmCheque(chequeId, clearanceDate: DateTime(2026, 12, 14), confirmedAmount: rs(30000));
    due = buildDueReminders(stored, await r.sales.loadLedger(), l, money);
    expect(due, isEmpty);
  });

  test('a due reminder never shares an ID with a daily summary', () {
    expect(ReminderService.idForRecord(customer), greaterThan(99991231));
    expect(ReminderService.idForRecord(customer), lessThan(1 << 31));
    expect(ReminderService.idForRecord(customer), ReminderService.idForRecord(customer));
  });

  test('a receipt lists the goods, what was paid and the balance', () async {
    final ledger = await r.sales.loadLedger();
    final doc = ExportBuilders(l).saleReceipt(ledger.sale(sale)!, ledger.payments);
    int amount(String label) => (doc.summary.firstWhere((s) => s.$1 == label).$2 as MoneyCell).paisa;
    expect(amount(l.grandTotal), rs(35000));
    expect(amount(l.paidSoFar), rs(5000));
    expect(amount(l.pendingCheques), rs(30000));
    expect(amount(l.balanceDue), rs(30000));
    expect(doc.tables.first.rows, hasLength(1));
    expect(doc.tables.last.rows, hasLength(2));
  });

  test('the period report file has money in, money out and the net', () async {
    final range = DateRange(DateTime(2026, 12), DateTime(2027));
    final ledger = await r.sales.loadLedger();
    final doc = ExportBuilders(l).periodReport(
      await r.reports.loadReport(range),
      ReportPeriod.month,
      incomingByDay: ledger.confirmedIncomingByDay(range),
    );
    expect((doc.summary.first.$2 as MoneyCell).paisa, rs(5000));
    for (final t in doc.tables) {
      for (final row in t.rows) {
        expect(row, hasLength(t.headers.length), reason: t.title);
      }
    }
  });
}
