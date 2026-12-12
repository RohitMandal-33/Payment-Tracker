import '../../../core/database/app_database.dart';
import '../../../core/utils/date_ranges.dart';
import '../../expenses/data/expenses_repository.dart';
import '../../expenses/domain/expense_models.dart';
import '../../payments/data/payments_repository.dart';
import '../../payments/domain/payment_models.dart';
import '../domain/report_models.dart';

/// Builds summaries from the actual transaction tables. Totals are never
/// stored, so they can never drift out of step with the records.
class ReportsRepository {
  ReportsRepository(this._db, this._payments, this._expenses);

  final AppDatabase _db;
  final PaymentsRepository _payments;
  final ExpensesRepository _expenses;

  Future<PeriodReport> loadReport(DateRange range) async {
    final payments = await _payments.getPayments(PaymentFilter(range: range));
    final expenses = await _expenses.getExpenses(ExpenseFilter(range: range));
    return PeriodReport.build(range, payments, expenses);
  }

  /// Emits a fresh report whenever payments, people or expenses change.
  Stream<PeriodReport> watchReport(DateRange range) => _db.watchTables(
    [_db.payments, _db.people, _db.businessExpenses, _db.expenseCategories],
    () => loadReport(range),
  );
}
