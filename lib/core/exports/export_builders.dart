import 'package:intl/intl.dart';

import '../../app/localization/l10n.dart';
import '../../features/expenses/domain/expense_models.dart';
import '../../features/payments/domain/payment_models.dart';
import '../../features/reports/domain/report_models.dart';
import '../../shared/models/enums.dart';
import '../database/app_database.dart';
import '../utils/date_ranges.dart';
import 'export_document.dart';

/// Turns app data into [ExportDocument]s. Labels use [l] (English by
/// default, because PDF text shaping for Devanagari is limited); names and
/// descriptions are exported exactly as entered.
class ExportBuilders {
  ExportBuilders(this.l, {DateTime? now}) : now = now ?? DateTime.now();

  final AppLocalizations l;
  final DateTime now;

  static final _date = DateFormat('d MMM y', 'en');
  static final _time = DateFormat('h:mm a', 'en');
  static final _fileDate = DateFormat('yyyy-MM-dd', 'en');

  String _rangeText(DateRange r) => r.isSingleDay
      ? _date.format(r.start)
      : '${_date.format(r.start)} – ${_date.format(r.lastDay)}';

  ExportDocument periodReport(PeriodReport report, ReportPeriod period) {
    final title = switch (period) {
      ReportPeriod.day => l.periodDay,
      ReportPeriod.week => l.periodWeek,
      ReportPeriod.month => l.periodMonth,
    };
    final p = report.payments;
    final tables = <ExportTable>[
      ExportTable(
        title: l.paymentsByCategory,
        headers: [l.category, l.transactions, l.amount],
        rows: [
          for (final c in PersonCategory.values)
            [TextCell(c.pluralLabel(l)), CountCell(p.countByCategory[c] ?? 0), MoneyCell(p.forCategory(c))],
        ],
        footer: [TextCell(l.personPayments), CountCell(p.count), MoneyCell(p.total)],
      ),
      ExportTable(
        title: l.advanceVsNormal,
        headers: [l.paymentType, l.amount],
        rows: [
          [TextCell(l.typeAdvance), MoneyCell(p.advance)],
          [TextCell(l.typeNormal), MoneyCell(p.normal)],
        ],
      ),
      ExportTable(
        title: '${l.businessExpenses} – ${l.byCategory}',
        headers: [l.category, l.transactions, l.amount],
        rows: [
          for (final c in report.expenses.byCategory)
            [TextCell(expenseCategoryName(c.category, l)), CountCell(c.count), MoneyCell(c.total)],
        ],
        footer: [TextCell(l.businessExpenses), CountCell(report.expenses.count), MoneyCell(report.expenses.total)],
      ),
      if (period != ReportPeriod.day)
        ExportTable(
          title: l.dailyBreakdown,
          headers: [l.date, l.personPayments, l.businessExpenses, l.totalOutgoing],
          rows: [
            for (final d in report.days)
              [TextCell(_date.format(d.day)), MoneyCell(d.payments), MoneyCell(d.expenses), MoneyCell(d.outgoing)],
          ],
          footer: [TextCell(l.all), MoneyCell(p.total), MoneyCell(report.expenses.total), MoneyCell(report.outgoing)],
        ),
      if (period == ReportPeriod.month)
        ExportTable(
          title: l.highestPaymentDays,
          headers: [l.date, l.transactions, l.amount],
          rows: [
            for (final d in report.topPaymentDays(5))
              [TextCell(_date.format(d.day)), CountCell(d.paymentCount), MoneyCell(d.payments)],
          ],
        ),
      _paymentsTable(report.paymentRows),
      _expensesTable(report.expenseRows),
    ];
    return ExportDocument(
      title: '${l.reportsTitle}: $title',
      subtitle: _rangeText(report.range),
      fileBaseName: '${period.name}-report_${_fileDate.format(report.range.start)}',
      generatedAt: now,
      summary: [
        (l.totalOutgoing, MoneyCell(report.outgoing)),
        (l.personPayments, MoneyCell(p.total)),
        (l.businessExpenses, MoneyCell(report.expenses.total)),
        (l.typeAdvance, MoneyCell(p.advance)),
        (l.typeNormal, MoneyCell(p.normal)),
        (l.transactions, CountCell(p.count + report.expenses.count)),
      ],
      tables: tables,
    );
  }

  ExportDocument personLedger(Person person, List<PaymentWithPerson> rows, DateRange? range) {
    final t = PaymentTotals.from(rows);
    return ExportDocument(
      title: person.name,
      subtitle: [
        person.category.label(l),
        if (person.phone != null) person.phone!,
        range == null ? l.filterAllTime : _rangeText(range),
      ].join(' · '),
      fileBaseName: 'ledger_${_safe(person.name)}_${_fileDate.format(now)}',
      generatedAt: now,
      summary: [
        (l.totalPaid, MoneyCell(t.total)),
        (l.totalAdvance, MoneyCell(t.advance)),
        (l.totalNormal, MoneyCell(t.normal)),
        (l.transactions, CountCell(t.count)),
      ],
      tables: [_paymentsTable(rows, includePerson: false)],
    );
  }

  ExportDocument paymentHistory(List<PaymentWithPerson> rows, String filterText) {
    final t = PaymentTotals.from(rows);
    return ExportDocument(
      title: '${l.historyTitle}: ${l.tabPayments}',
      subtitle: filterText,
      fileBaseName: 'payments_${_fileDate.format(now)}',
      generatedAt: now,
      summary: [
        (l.personPayments, MoneyCell(t.total)),
        (l.typeAdvance, MoneyCell(t.advance)),
        (l.typeNormal, MoneyCell(t.normal)),
        (l.transactions, CountCell(t.count)),
      ],
      tables: [_paymentsTable(rows)],
    );
  }

  ExportDocument expenseHistory(List<ExpenseWithCategory> rows, String filterText) {
    final t = ExpenseTotals.from(rows);
    return ExportDocument(
      title: '${l.historyTitle}: ${l.tabExpenses}',
      subtitle: filterText,
      fileBaseName: 'expenses_${_fileDate.format(now)}',
      generatedAt: now,
      summary: [
        (l.businessExpenses, MoneyCell(t.total)),
        (l.transactions, CountCell(t.count)),
        for (final c in t.byCategory) (expenseCategoryName(c.category, l), MoneyCell(c.total)),
      ],
      tables: [_expensesTable(rows)],
    );
  }

  ExportTable _paymentsTable(List<PaymentWithPerson> rows, {bool includePerson = true}) {
    final total = rows.fold<int>(0, (s, r) => s + r.payment.amount);
    return ExportTable(
      title: l.personPayments,
      headers: [
        l.date,
        l.time,
        if (includePerson) l.paidTo,
        if (includePerson) l.category,
        l.paymentType,
        l.purpose,
        l.remarks,
        l.amount,
      ],
      rows: [
        for (final r in rows)
          [
            TextCell(_date.format(r.payment.paymentDate)),
            TextCell(_time.format(r.payment.paymentDate)),
            if (includePerson) TextCell(r.person.name),
            if (includePerson) TextCell(r.person.category.label(l)),
            TextCell(r.payment.paymentType.label(l)),
            TextCell(r.payment.purpose),
            TextCell(r.payment.remarks ?? ''),
            MoneyCell(r.payment.amount),
          ],
      ],
      footer: [
        TextCell(l.all),
        CountCell(rows.length),
        if (includePerson) const TextCell(''),
        if (includePerson) const TextCell(''),
        const TextCell(''),
        const TextCell(''),
        const TextCell(''),
        MoneyCell(total),
      ],
    );
  }

  ExportTable _expensesTable(List<ExpenseWithCategory> rows) {
    final total = rows.fold<int>(0, (s, r) => s + r.expense.amount);
    return ExportTable(
      title: l.businessExpenses,
      headers: [l.date, l.time, l.category, l.description, l.vendor, l.remarks, l.amount],
      rows: [
        for (final r in rows)
          [
            TextCell(_date.format(r.expense.expenseDate)),
            TextCell(_time.format(r.expense.expenseDate)),
            TextCell(expenseCategoryName(r.category, l)),
            TextCell(r.expense.description),
            TextCell(r.expense.vendorName ?? ''),
            TextCell(r.expense.remarks ?? ''),
            MoneyCell(r.expense.amount),
          ],
      ],
      footer: [
        TextCell(l.all),
        CountCell(rows.length),
        const TextCell(''),
        const TextCell(''),
        const TextCell(''),
        const TextCell(''),
        MoneyCell(total),
      ],
    );
  }

  static String _safe(String name) {
    final s = name.trim().replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
    return s.isEmpty ? 'person' : s.toLowerCase();
  }
}
