import 'package:business_payment_register/core/utils/ref_code.dart';
import 'package:business_payment_register/features/expenses/domain/expense_models.dart';
import 'package:business_payment_register/features/payments/domain/payment_models.dart';
import 'package:business_payment_register/features/people/domain/person_models.dart';
import 'package:business_payment_register/shared/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_db.dart';

void main() {
  late TestRepos r;
  setUp(() => r = TestRepos.create());
  tearDown(() => r.db.close());

  test('a reference number is read only from six or seven letters and digits', () {
    expect(refSearchPrefix('4BFD3B2'), '4bfd3b2');
    expect(refSearchPrefix('Ref. no. 4bfd3b'), '4bfd3b');
    expect(refSearchPrefix('ab12'), isNull, reason: 'too short: would match by chance');
    expect(refSearchPrefix('Ram Bahadur'), isNull);
    expect(matchesRef('4bfd3b2a-0000-4000-8000-000000000000', '4BFD3B2'), isTrue);
    expect(matchesRef('4bfd3b2a-0000-4000-8000-000000000000', '4BFD3B9'), isFalse);
  });

  test('payments and expenses are found by their reference number', () async {
    final ram = await r.people.addPerson(const PersonInput(name: 'Ram', category: PersonCategory.driver));
    final day = DateTime(2026, 12, 10, 9);
    final paid = await r.payments.addPayment(
      PaymentInput(personId: ram, amount: 150000, type: PaymentType.normal, purpose: 'Wages', date: day),
    );
    await r.payments.addPayment(
      PaymentInput(personId: ram, amount: 90000, type: PaymentType.normal, purpose: 'Diesel', date: day),
    );
    final found = await r.payments.getPayments(PaymentFilter(search: refCode(paid)));
    expect(found.map((p) => p.payment.id), [paid]);

    final cat = (await r.db.select(r.db.expenseCategories).get()).first.id;
    final spent = await r.expenses.addExpense(
      ExpenseInput(categoryId: cat, amount: 50000, description: 'Sacks', date: day),
    );
    final expenses = await r.expenses.getExpenses(ExpenseFilter(search: 'Ref. ${refCode(spent).toLowerCase()}'));
    expect(expenses.map((e) => e.expense.id), [spent]);
  });
}
