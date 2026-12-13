import 'package:business_payment_register/core/database/app_database.dart';
import 'package:business_payment_register/core/utils/clock.dart';
import 'package:business_payment_register/features/expenses/data/expense_categories_repository.dart';
import 'package:business_payment_register/features/expenses/data/expenses_repository.dart';
import 'package:business_payment_register/features/people/data/people_repository.dart';
import 'package:business_payment_register/features/payments/data/payments_repository.dart';
import 'package:business_payment_register/features/reports/data/reports_repository.dart';
import 'package:business_payment_register/features/sales/data/customers_repository.dart';
import 'package:business_payment_register/features/sales/data/products_repository.dart';
import 'package:business_payment_register/features/sales/data/sales_repository.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// A fresh in-memory database. Nothing here touches real business records.
AppDatabase newTestDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(
    DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
  );
}

class TestRepos {
  TestRepos(this.db, this.clock)
    : people = PeopleRepository(db, clock: clock),
      payments = PaymentsRepository(db, clock: clock),
      expenses = ExpensesRepository(db, clock: clock),
      categories = ExpenseCategoriesRepository(db, clock: clock),
      customers = CustomersRepository(db, clock: clock),
      products = ProductsRepository(db, clock: clock),
      sales = SalesRepository(db, clock: clock) {
    reports = ReportsRepository(db, payments, expenses);
  }

  factory TestRepos.create({DateTime? now}) =>
      TestRepos(newTestDatabase(), FixedClock(now ?? DateTime(2026, 12, 12, 10)));

  final AppDatabase db;
  final FixedClock clock;
  final PeopleRepository people;
  final PaymentsRepository payments;
  final ExpensesRepository expenses;
  final ExpenseCategoriesRepository categories;
  final CustomersRepository customers;
  final ProductsRepository products;
  final SalesRepository sales;
  late final ReportsRepository reports;
}
