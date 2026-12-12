import 'package:business_payment_register/core/database/default_data.dart';
import 'package:business_payment_register/core/utils/app_exception.dart';
import 'package:business_payment_register/core/utils/date_ranges.dart';
import 'package:business_payment_register/features/expenses/domain/expense_models.dart';
import 'package:business_payment_register/features/people/domain/person_models.dart';
import 'package:business_payment_register/features/payments/domain/payment_models.dart';
import 'package:business_payment_register/shared/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_db.dart';

void main() {
  late TestRepos r;

  setUp(() => r = TestRepos.create());
  tearDown(() => r.db.close());

  Future<String> addPerson(String name, PersonCategory c) =>
      r.people.addPerson(PersonInput(name: name, category: c));

  Future<String> pay(
    String personId,
    int rupees, {
    PaymentType type = PaymentType.normal,
    DateTime? date,
    String purpose = 'Daily wages',
    String? remarks,
  }) => r.payments.addPayment(
    PaymentInput(
      personId: personId,
      amount: rupees * 100,
      type: type,
      purpose: purpose,
      remarks: remarks,
      date: date ?? r.clock.now(),
    ),
  );

  group('people', () {
    test('can be added under each of the four categories', () async {
      for (final c in PersonCategory.values) {
        await addPerson('Person ${c.name}', c);
      }
      final all = await r.people.getPeople(const PeopleFilter());
      expect(all.map((p) => p.person.category).toSet(), PersonCategory.values.toSet());
      final drivers = await r.people.getPeople(
        const PeopleFilter(category: PersonCategory.driver),
      );
      expect(drivers, hasLength(1));
    });

    test('people with identical names stay separate', () async {
      final a = await addPerson('Ram Bahadur', PersonCategory.labour);
      final b = await addPerson('Ram Bahadur', PersonCategory.labour);
      await pay(a, 500);
      await pay(b, 700);
      final people = await r.people.getPeople(const PeopleFilter(query: 'ram'));
      expect(people, hasLength(2));
      expect({for (final p in people) p.person.id: p.totalPaid}, {a: 50000, b: 70000});
      expect(await r.people.findSameName('ram bahadur'), hasLength(2));
    });

    test('renaming keeps the payment history attached', () async {
      final id = await addPerson('Hari', PersonCategory.driver);
      await pay(id, 1000);
      await r.people.updatePerson(
        id,
        const PersonInput(name: 'Hari Prasad', category: PersonCategory.driver),
      );
      final ledger = await r.payments.getPayments(PaymentFilter(personId: id));
      expect(ledger.single.person.name, 'Hari Prasad');
    });

    test('archiving hides from active list but keeps totals', () async {
      final id = await addPerson('Old Driver', PersonCategory.driver);
      await pay(id, 300);
      await r.people.setArchived(id, true);
      expect(await r.people.getPeople(const PeopleFilter()), isEmpty);
      final archived = await r.people.getPeople(const PeopleFilter(archived: true));
      expect(archived.single.totalPaid, 30000);
      final report = await r.reports.loadReport(DateRange.day(r.clock.now()));
      expect(report.payments.total, 30000);
    });

    test('delete moves person and payments to deleted records; restore brings both back', () async {
      final id = await addPerson('Sita', PersonCategory.employee);
      await pay(id, 1000);
      await pay(id, 2000);
      final other = await addPerson('Gita', PersonCategory.employee);
      await pay(other, 500);
      expect(await r.people.countPayments(id), 2);

      r.clock.advance(const Duration(minutes: 1));
      await r.people.deletePerson(id);
      expect(await r.payments.getPayments(PaymentFilter(personId: id)), isEmpty);
      var report = await r.reports.loadReport(DateRange.day(r.clock.now()));
      expect(report.payments.total, 50000, reason: 'other people are untouched');

      r.clock.advance(const Duration(minutes: 1));
      await r.people.restorePerson(id);
      expect(await r.payments.getPayments(PaymentFilter(personId: id)), hasLength(2));
      report = await r.reports.loadReport(DateRange.day(r.clock.now()));
      expect(report.payments.total, 350000);
    });

    test('a payment deleted on its own stays deleted when its person is restored', () async {
      final id = await addPerson('Mohan', PersonCategory.labour);
      final p1 = await pay(id, 100);
      await pay(id, 200);
      await r.payments.deletePayment(p1);
      r.clock.advance(const Duration(minutes: 5));
      await r.people.deletePerson(id);
      r.clock.advance(const Duration(minutes: 5));
      await r.people.restorePerson(id);
      final ledger = await r.payments.getPayments(PaymentFilter(personId: id));
      expect(ledger.map((e) => e.payment.amount), [20000]);
    });
  });

  group('payments', () {
    test('ledger totals keep advance and normal separate and per person', () async {
      final a = await addPerson('A', PersonCategory.driver);
      final b = await addPerson('B', PersonCategory.labour);
      await pay(a, 1000, type: PaymentType.advance);
      await pay(a, 2500);
      await pay(a, 500, type: PaymentType.advance);
      await pay(b, 9999);

      final ledger = await r.payments.getPayments(PaymentFilter(personId: a));
      final totals = PaymentTotals.from(ledger);
      expect(totals.total, 400000);
      expect(totals.advance, 150000);
      expect(totals.normal, 250000);
      expect(totals.count, 3);
    });

    test('same id saved twice is stored once (double tap)', () async {
      final a = await addPerson('A', PersonCategory.driver);
      final input = PaymentInput(
        personId: a,
        amount: 5000,
        type: PaymentType.normal,
        purpose: 'Diesel',
        date: r.clock.now(),
      );
      await Future.wait([
        r.payments.addPayment(input, id: 'fixed-id'),
        r.payments.addPayment(input, id: 'fixed-id'),
      ]);
      expect(await r.payments.getPayments(const PaymentFilter()), hasLength(1));
      expect(await r.payments.findRecentDuplicate(input), isNotNull);
    });

    test('edit and delete update totals', () async {
      final a = await addPerson('A', PersonCategory.client);
      final id = await pay(a, 1000);
      await r.payments.updatePayment(
        id,
        PaymentInput(
          personId: a,
          amount: 120000,
          type: PaymentType.advance,
          purpose: 'Advance payment',
          remarks: 'Bank transfer',
          date: r.clock.now(),
        ),
      );
      var row = (await r.payments.getPayment(id))!;
      expect(row.payment.amount, 120000);
      expect(row.payment.paymentType, PaymentType.advance);
      expect(row.payment.remarks, 'Bank transfer');

      await r.payments.deletePayment(id);
      expect(await r.payments.getPayments(const PaymentFilter()), isEmpty);
      await r.payments.restorePayment(id);
      row = (await r.payments.getPayment(id))!;
      expect(row.payment.deletedAt, isNull);
    });

    test('validation rejects zero amount, blank purpose and unknown person', () async {
      final a = await addPerson('A', PersonCategory.client);
      expect(
        () => r.payments.addPayment(
          PaymentInput(personId: a, amount: 0, type: PaymentType.normal, purpose: 'x', date: r.clock.now()),
        ),
        throwsA(isA<AppException>()),
      );
      expect(
        () => r.payments.addPayment(
          PaymentInput(personId: a, amount: 10, type: PaymentType.normal, purpose: '  ', date: r.clock.now()),
        ),
        throwsA(isA<AppException>()),
      );
      expect(
        () => r.payments.addPayment(
          PaymentInput(personId: 'nobody', amount: 10, type: PaymentType.normal, purpose: 'x', date: r.clock.now()),
        ),
        throwsA(isA<AppException>()),
      );
    });

    test('filters by date range, type, category and search', () async {
      final now = r.clock.now();
      final d = await addPerson('Driver Dev', PersonCategory.driver);
      final l = await addPerson('Labour Lal', PersonCategory.labour);
      await pay(d, 100, date: now, purpose: 'Diesel / Fuel', remarks: 'Pokhara trip');
      await pay(l, 200, date: now.subtract(const Duration(days: 1)), type: PaymentType.advance);
      await pay(l, 300, date: now.subtract(const Duration(days: 10)));

      Future<int> count(PaymentFilter f) async => (await r.payments.getPayments(f)).length;
      expect(await count(PaymentFilter(range: rangeForPreset(DatePreset.today, now))), 1);
      expect(await count(PaymentFilter(range: rangeForPreset(DatePreset.yesterday, now))), 1);
      expect(await count(PaymentFilter(range: rangeForPreset(DatePreset.last7Days, now))), 2);
      expect(await count(const PaymentFilter(type: PaymentType.advance)), 1);
      expect(await count(const PaymentFilter(category: PersonCategory.labour)), 2);
      expect(await count(const PaymentFilter(search: 'pokhara')), 1);
      expect(await count(const PaymentFilter(search: 'lal')), 2);
      expect(await count(const PaymentFilter(search: 'diesel')), 1);
    });

    test('recent purposes are newest first', () async {
      final a = await addPerson('A', PersonCategory.driver);
      await pay(a, 1, purpose: 'Salary');
      r.clock.advance(const Duration(minutes: 1));
      await pay(a, 1, purpose: 'Diesel / Fuel');
      expect(await r.payments.recentPurposes(), ['Diesel / Fuel', 'Salary']);
    });
  });

  group('expenses', () {
    test('default categories are seeded once with fixed ids', () async {
      await r.db.seedDefaultCategories();
      final cats = await r.categories.watchCategories().first;
      expect(cats, hasLength(DefaultExpenseCategories.all.length));
      expect(cats.first.category.id, DefaultExpenseCategories.fuelId);
    });

    test('expenses need no person and are counted separately from payments', () async {
      final a = await addPerson('A', PersonCategory.driver);
      await pay(a, 1000);
      await r.expenses.addExpense(
        ExpenseInput(
          categoryId: DefaultExpenseCategories.fuelId,
          amount: 450000,
          description: 'Diesel for truck',
          vendorName: 'Sharma Petrol Pump',
          date: r.clock.now(),
        ),
      );
      await r.expenses.addExpense(
        ExpenseInput(
          categoryId: DefaultExpenseCategories.packagingId,
          amount: 120000,
          description: '100 sacks',
          date: r.clock.now(),
        ),
      );
      final report = await r.reports.loadReport(DateRange.day(r.clock.now()));
      expect(report.payments.total, 100000);
      expect(report.expenses.total, 570000);
      expect(report.outgoing, 670000);
      expect(report.expenses.byCategory.first.category.id, DefaultExpenseCategories.fuelId);
      expect(await r.expenses.recentVendors(), ['Sharma Petrol Pump']);
      final byVendor = await r.expenses.getExpenses(const ExpenseFilter(vendor: 'sharma petrol pump'));
      expect(byVendor, hasLength(1));
    });

    test('a used category cannot be deleted, an unused custom one can', () async {
      final custom = await r.categories.addCategory('Electricity', 'other');
      await r.expenses.addExpense(
        ExpenseInput(categoryId: custom, amount: 100, description: 'Bill', date: r.clock.now()),
      );
      expect(() => r.categories.deleteCategory(custom), throwsA(isA<AppException>()));
      final unused = await r.categories.addCategory('Rent', 'other');
      await r.categories.deleteCategory(unused);
      final names = (await r.categories.watchCategories().first).map((c) => c.category.name);
      expect(names, contains('Electricity'));
      expect(names, isNot(contains('Rent')));
    });

    test('renaming a default category clears its system key', () async {
      await r.categories.updateCategory(
        DefaultExpenseCategories.foodId,
        name: 'Tea and snacks',
        iconKey: 'food',
      );
      final c = await r.categories.getCategory(DefaultExpenseCategories.foodId);
      expect(c!.systemKey, isNull);
      expect(c.name, 'Tea and snacks');
    });
  });

  group('reports', () {
    test('daily, weekly and monthly totals', () async {
      // Saturday 12 Dec 2026. Week = Sun 6 Dec – Sat 12 Dec.
      final now = r.clock.now();
      final d = await addPerson('D', PersonCategory.driver);
      final l = await addPerson('L', PersonCategory.labour);
      final c = await addPerson('C', PersonCategory.client);
      final e = await addPerson('E', PersonCategory.employee);
      await pay(d, 4500, date: now);
      await pay(l, 8000, date: now, type: PaymentType.advance);
      await pay(c, 5000, date: now, type: PaymentType.advance);
      await pay(e, 2000, date: now);
      await pay(d, 1000, date: DateTime(2026, 12, 6, 9));
      await pay(d, 700, date: DateTime(2026, 12, 5, 9)); // previous week
      await pay(d, 300, date: DateTime(2026, 11, 30, 9)); // previous month

      final day = await r.reports.loadReport(DateRange.day(now));
      expect(day.payments.total, 1950000);
      expect(day.payments.advance, 1300000);
      expect(day.payments.normal, 650000);
      expect(day.payments.count, 4);
      expect(day.payments.forCategory(PersonCategory.driver), 450000);
      expect(day.payments.forCategory(PersonCategory.labour), 800000);
      expect(day.payments.forCategory(PersonCategory.client), 500000);
      expect(day.payments.forCategory(PersonCategory.employee), 200000);

      final week = await r.reports.loadReport(DateRange.week(now));
      expect(week.range.start, DateTime(2026, 12, 6));
      expect(week.days, hasLength(7));
      expect(week.payments.total, 1950000 + 100000);

      final month = await r.reports.loadReport(DateRange.month(now));
      expect(month.days, hasLength(31));
      expect(month.payments.total, 1950000 + 100000 + 70000);
      expect(month.topPaymentDays().first.day, DateTime(2026, 12, 12));
    });

    test('watchReport updates when a payment is added', () async {
      final a = await addPerson('A', PersonCategory.driver);
      final stream = r.reports.watchReport(DateRange.day(r.clock.now()));
      final totals = <int>[];
      final sub = stream.listen((rep) => totals.add(rep.payments.total));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pay(a, 100);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await sub.cancel();
      expect(totals.first, 0);
      expect(totals.last, 10000);
    });
  });
}
