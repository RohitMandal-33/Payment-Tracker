import '../../../core/format/numerals.dart';
import '../../../core/utils/date_ranges.dart';
import '../../expenses/domain/expense_models.dart';
import '../../payments/domain/payment_models.dart';

enum ReportPeriod { day, week, month }

/// Months follow the owner's calendar: a Bikram Sambat month by default.
DateRange rangeForPeriod(
  ReportPeriod period,
  DateTime anchor, [
  CalendarSystem calendar = CalendarSystem.ad,
]) => switch (period) {
  ReportPeriod.day => DateRange.day(anchor),
  ReportPeriod.week => DateRange.week(anchor),
  ReportPeriod.month => DateRange.monthIn(anchor, calendar),
};

/// Totals for one calendar day.
class DayTotal {
  const DayTotal({
    required this.day,
    required this.payments,
    required this.paymentCount,
    required this.expenses,
    required this.expenseCount,
  });

  final DateTime day;
  final int payments;
  final int paymentCount;
  final int expenses;
  final int expenseCount;

  int get outgoing => payments + expenses;
}

/// Everything the dashboard, reports, exports and reminders need for a range.
///
/// Total business outgoing = person payments + business expenses. The two
/// come from separate tables, so nothing is counted twice.
class PeriodReport {
  PeriodReport._({
    required this.range,
    required this.paymentRows,
    required this.expenseRows,
    required this.payments,
    required this.expenses,
    required this.days,
  });

  factory PeriodReport.build(
    DateRange range,
    List<PaymentWithPerson> paymentRows,
    List<ExpenseWithCategory> expenseRows,
  ) {
    final livePayments = [
      for (final r in paymentRows)
        if (r.payment.deletedAt == null && range.contains(r.payment.paymentDate)) r,
    ];
    final liveExpenses = [
      for (final r in expenseRows)
        if (r.expense.deletedAt == null && range.contains(r.expense.expenseDate)) r,
    ];

    final days = <DayTotal>[];
    for (final day in range.days) {
      final dayRange = DateRange.day(day);
      var p = 0, pc = 0, e = 0, ec = 0;
      for (final r in livePayments) {
        if (dayRange.contains(r.payment.paymentDate)) {
          p += r.payment.amount;
          pc++;
        }
      }
      for (final r in liveExpenses) {
        if (dayRange.contains(r.expense.expenseDate)) {
          e += r.expense.amount;
          ec++;
        }
      }
      days.add(DayTotal(day: day, payments: p, paymentCount: pc, expenses: e, expenseCount: ec));
    }

    return PeriodReport._(
      range: range,
      paymentRows: livePayments,
      expenseRows: liveExpenses,
      payments: PaymentTotals.from(livePayments),
      expenses: ExpenseTotals.from(liveExpenses),
      days: days,
    );
  }

  final DateRange range;
  final List<PaymentWithPerson> paymentRows;
  final List<ExpenseWithCategory> expenseRows;
  final PaymentTotals payments;
  final ExpenseTotals expenses;
  final List<DayTotal> days;

  int get outgoing => payments.total + expenses.total;

  bool get isEmpty => payments.count == 0 && expenses.count == 0;

  /// Days with the highest person payments, highest first (ties: earlier day).
  List<DayTotal> topPaymentDays([int n = 3]) {
    final withPayments = days.where((d) => d.payments > 0).toList()
      ..sort((a, b) {
        final c = b.payments.compareTo(a.payments);
        return c != 0 ? c : a.day.compareTo(b.day);
      });
    return withPayments.take(n).toList();
  }

  int get maxDayOutgoing =>
      days.fold(0, (m, d) => d.outgoing > m ? d.outgoing : m);
}
