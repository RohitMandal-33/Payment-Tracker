import 'package:intl/intl.dart';

import '../../app/localization/l10n.dart';
import '../../features/expenses/domain/expense_models.dart';
import '../../features/payments/domain/payment_models.dart';
import '../../features/reports/domain/report_models.dart';
import '../../features/sales/domain/ledger.dart';
import '../../features/sales/domain/sales_models.dart';
import '../../features/sales/presentation/sales_widgets.dart' show chequeStatusLabel, methodLabel, unitLabel;
import '../../shared/models/enums.dart';
import '../database/app_database.dart';
import '../utils/date_ranges.dart';
import '../utils/money.dart';
import 'export_document.dart';
import '../utils/ref_code.dart';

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

  /// [incomingByDay] is the confirmed money received on each day, which adds
  /// money in and the net to the report.
  ExportDocument periodReport(PeriodReport report, ReportPeriod period, {Map<DateTime, int>? incomingByDay}) {
    final incoming = incomingByDay?.values.fold<int>(0, (a, v) => a + v);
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
          headers: [l.date, if (incomingByDay != null) l.moneyCameIn, l.personPayments, l.businessExpenses, l.totalOutgoing],
          rows: [
            for (final d in report.days)
              [
                TextCell(_date.format(d.day)),
                if (incomingByDay != null) MoneyCell(incomingByDay[d.day] ?? 0),
                MoneyCell(d.payments),
                MoneyCell(d.expenses),
                MoneyCell(d.outgoing),
              ],
          ],
          footer: [
            TextCell(l.all),
            if (incoming != null) MoneyCell(incoming),
            MoneyCell(p.total),
            MoneyCell(report.expenses.total),
            MoneyCell(report.outgoing),
          ],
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
        if (incoming != null) ...[
          (l.moneyCameIn, MoneyCell(incoming)),
          (l.netLabel, MoneyCell(incoming - report.outgoing)),
        ],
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
        l.referenceNo,
        if (includePerson) l.paidTo,
        if (includePerson) l.category,
        l.paymentType,
        l.purpose,
        l.goodsColumn,
        l.remarks,
        l.amount,
      ],
      rows: [
        for (final r in rows)
          [
            TextCell(_date.format(r.payment.paymentDate)),
            TextCell(_time.format(r.payment.paymentDate)),
            TextCell(refCode(r.payment.id)),
            if (includePerson) TextCell(r.person.name),
            if (includePerson) TextCell(r.person.category.label(l)),
            TextCell(r.payment.paymentType.label(l)),
            TextCell(r.payment.purpose),
            TextCell(_goodsText(r.payment)),
            TextCell(r.payment.remarks ?? ''),
            MoneyCell(r.payment.amount),
          ],
      ],
      footer: [
        TextCell(l.all),
        CountCell(rows.length),
        const TextCell(''),
        if (includePerson) const TextCell(''),
        if (includePerson) const TextCell(''),
        const TextCell(''),
        const TextCell(''),
        const TextCell(''),
        const TextCell(''),
        MoneyCell(total),
      ],
    );
  }

  /// "Paddy 2,000 KG × NPR 35", with "(promised)" for an advance.
  String _goodsText(Payment p) {
    if (!p.hasGoods) return '';
    final text = '${p.goodsName == null ? '' : '${p.goodsName} '}'
        '${Qty.format(p.goodsQuantityMilli!)} ${p.goodsUnit} × ${Money.format(p.goodsRate!)}';
    return p.paymentType == PaymentType.advance ? '$text (${l.goodsPromisedShort})' : text;
  }

  ExportTable _expensesTable(List<ExpenseWithCategory> rows) {
    final total = rows.fold<int>(0, (s, r) => s + r.expense.amount);
    return ExportTable(
      title: l.businessExpenses,
      headers: [l.date, l.time, l.referenceNo, l.category, l.description, l.vendor, l.remarks, l.amount],
      rows: [
        for (final r in rows)
          [
            TextCell(_date.format(r.expense.expenseDate)),
            TextCell(_time.format(r.expense.expenseDate)),
            TextCell(refCode(r.expense.id)),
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
        const TextCell(''),
        MoneyCell(total),
      ],
    );
  }

  // ---- sales module ----

  static String _qtyText(int milli, String unit, AppLocalizations l) => '${Qty.format(milli)} ${unitLabel(unit, l)}';

  ExportDocument salesReport(SalesReport r, ReportPeriod period, {required int outgoing}) {
    final title = switch (period) {
      ReportPeriod.day => l.periodDay,
      ReportPeriod.week => l.periodWeek,
      ReportPeriod.month => l.periodMonth,
    };
    final range = DateRange(r.start, r.end);
    return ExportDocument(
      title: '${l.salesReportsTitle}: $title',
      subtitle: _rangeText(range),
      fileBaseName: 'sales-${period.name}-report_${_fileDate.format(r.start)}',
      generatedAt: now,
      summary: [
        (l.totalSalesValue, MoneyCell(r.totalAmount)),
        (l.numberOfSales, CountCell(r.saleCount)),
        (l.paidConfirmed, MoneyCell(r.confirmedOnSales)),
        (l.pendingCheques, MoneyCell(r.pendingOnSales)),
        (l.stillOwed, MoneyCell(r.outstandingOnSales)),
        (l.confirmedIncoming, MoneyCell(r.collectedInPeriod)),
        (l.totalOutgoing, MoneyCell(outgoing)),
        (l.netConfirmedCash, MoneyCell(r.collectedInPeriod - outgoing)),
      ],
      tables: [
        ExportTable(
          title: l.productWiseSales,
          headers: [l.product, l.quantity, l.averageRate, l.transactions, l.amount],
          rows: [
            for (final p in r.products)
              [
                TextCell(p.name),
                TextCell(_qtyText(p.quantityMilli, p.unit, l)),
                MoneyCell(p.averageRate),
                CountCell(p.transactions),
                MoneyCell(p.amount),
              ],
          ],
          footer: [TextCell(l.all), const TextCell(''), const TextCell(''), CountCell(r.saleCount), MoneyCell(r.totalAmount)],
        ),
        if (period != ReportPeriod.day)
          ExportTable(
            title: l.dailyBreakdown,
            headers: [l.date, l.numberOfSales, l.amount],
            rows: [
              for (final d in r.days) [TextCell(_date.format(d.day)), CountCell(d.count), MoneyCell(d.amount)],
            ],
          ),
        if (period != ReportPeriod.day)
          ExportTable(
            title: l.customerWiseSales,
            headers: [l.customer, l.numberOfSales, l.amount],
            rows: [
              for (final c in r.customers) [TextCell(c.customer.name), CountCell(c.count), MoneyCell(c.amount)],
            ],
          ),
        _salesTable(r.sales),
      ],
    );
  }

  ExportTable _salesTable(List<SaleWithDetails> sales, {bool includeCustomer = true}) => ExportTable(
    title: l.salesInPeriod,
    headers: [
      l.date,
      l.referenceNo,
      if (includeCustomer) l.customer,
      l.productsSold,
      l.saleTotal,
      l.paidConfirmed,
      l.pendingCheques,
      l.stillOwed,
    ],
    rows: [
      for (final s in sales)
        [
          TextCell(_date.format(s.sale.saleDate)),
          TextCell(refCode(s.sale.id)),
          if (includeCustomer) TextCell(s.customer.name),
          TextCell(
            s.items
                .map((i) => '${i.productNameSnapshot} ${_qtyText(i.quantityMilli, i.unit, l)} @ ${Money.format(i.ratePerUnit, symbol: 'NPR')}')
                .join('; '),
          ),
          MoneyCell(s.sale.totalAmount),
          MoneyCell(s.money.confirmed),
          MoneyCell(s.money.pending),
          MoneyCell(s.money.outstanding),
        ],
    ],
    footer: [
      TextCell(l.all),
      const TextCell(''),
      if (includeCustomer) const TextCell(''),
      CountCell(sales.length),
      MoneyCell(sales.fold(0, (a, s) => a + s.sale.totalAmount)),
      MoneyCell(sales.fold(0, (a, s) => a + s.money.confirmed)),
      MoneyCell(sales.fold(0, (a, s) => a + s.money.pending)),
      MoneyCell(sales.fold(0, (a, s) => a + s.money.outstanding)),
    ],
  );

  ExportDocument productReport(ProductReport r, DateRange? range) => ExportDocument(
    title: '${l.productReport}: ${r.product.name}',
    subtitle: range == null ? l.filterAllTime : _rangeText(range),
    fileBaseName: 'product_${_safe(r.product.name)}_${_fileDate.format(now)}',
    generatedAt: now,
    summary: [
      (l.totalSalesValue, MoneyCell(r.totalAmount)),
      (l.numberOfSales, CountCell(r.transactions)),
    ],
    tables: [
      ExportTable(
        title: l.unit,
        headers: [l.unit, l.quantity, l.averageRate, l.transactions, l.amount],
        rows: [
          for (final u in r.byUnit)
            [
              TextCell(unitLabel(u.unit, l)),
              TextCell(Qty.format(u.quantityMilli)),
              MoneyCell(u.averageRate),
              CountCell(u.transactions),
              MoneyCell(u.amount),
            ],
        ],
      ),
      ExportTable(
        title: l.dateWiseSales,
        headers: [l.date, l.customer, l.quantity, l.rate, l.amount],
        rows: [
          for (final line in r.lines)
            [
              TextCell(_date.format(line.date)),
              TextCell(line.customerName),
              TextCell(_qtyText(line.quantityMilli, line.unit, l)),
              MoneyCell(line.rate),
              MoneyCell(line.total),
            ],
        ],
        footer: [TextCell(l.all), const TextCell(''), const TextCell(''), const TextCell(''), MoneyCell(r.totalAmount)],
      ),
    ],
  );

  /// One sale on a page to send to its customer: the goods, the total, and
  /// what has been paid. Only the part of each payment that went to this
  /// sale is listed, so the customer's other dealings stay out of it.
  ExportDocument saleReceipt(SaleWithDetails d, List<PaymentRecord> payments) => ExportDocument(
    title: l.saleReceipt,
    subtitle: [d.customer.name, _date.format(d.sale.saleDate), '${l.referenceNo} ${refCode(d.sale.id)}'].join(' · '),
    fileBaseName: 'receipt_${refCode(d.sale.id)}_${_fileDate.format(d.sale.saleDate)}',
    generatedAt: now,
    summary: [
      (l.grandTotal, MoneyCell(d.sale.totalAmount)),
      (l.paidSoFar, MoneyCell(d.money.confirmed)),
      if (d.money.pending > 0) (l.pendingCheques, MoneyCell(d.money.pending)),
      (l.balanceDue, MoneyCell(d.money.outstanding)),
    ],
    tables: [
      ExportTable(
        title: l.productsSold,
        headers: [l.product, l.quantity, l.rate, l.amount],
        rows: [
          for (final i in d.items)
            [
              TextCell(i.productNameSnapshot),
              TextCell(_qtyText(i.quantityMilli, i.unit, l)),
              MoneyCell(i.ratePerUnit),
              MoneyCell(i.lineTotal),
            ],
        ],
        footer: [TextCell(l.grandTotal), const TextCell(''), const TextCell(''), MoneyCell(d.sale.totalAmount)],
      ),
      if (payments.isNotEmpty)
        ExportTable(
          title: l.paymentsForThisSale,
          headers: [l.date, l.method, l.status, l.amount],
          rows: [
            for (final p in payments)
              [
                TextCell(_date.format(p.payment.paymentDate)),
                TextCell([methodLabel(p.payment.method, l), if (p.cheque != null) p.cheque!.bankName].join(' · ')),
                TextCell(p.cheque == null ? l.stateConfirmed : chequeStatusLabel(p.cheque!.status, l)),
                MoneyCell(
                  p.allocations.where((a) => a.saleId == d.sale.id).fold(0, (sum, a) => sum + a.allocatedAmount),
                ),
              ],
          ],
        ),
    ],
  );

  /// A customer's full statement: sales, payments and cheques, with balances.
  ExportDocument customerLedger(LedgerSnapshot ledger, String customerId) {
    final customer = ledger.customers[customerId]!;
    final summary = ledger.customerSummary(customer);
    final sales = ledger.saleDetails(customerId: customerId).reversed.toList();
    final payments = ledger.paymentsOf(customerId).reversed.toList();
    return ExportDocument(
      title: customer.name,
      subtitle: [
        l.customerLedger,
        if (customer.contactPerson != null) customer.contactPerson!,
        if (customer.phone != null) customer.phone!,
      ].join(' · '),
      fileBaseName: 'customer-ledger_${_safe(customer.name)}_${_fileDate.format(now)}',
      generatedAt: now,
      summary: [
        (l.totalSales, MoneyCell(summary.totalSales)),
        (l.paidConfirmed, MoneyCell(summary.confirmed)),
        (l.pendingCheques, MoneyCell(summary.pendingCheques)),
        (l.stillOwed, MoneyCell(summary.outstanding)),
        if (summary.credit > 0) (l.customerCredit, MoneyCell(summary.credit)),
      ],
      tables: [
        _statement(sales, payments),
        ExportTable(
          title: l.productsBought,
          headers: [l.product, l.quantity, l.averageRate, l.amount],
          rows: [
            for (final p in summary.products)
              [TextCell(p.name), TextCell(_qtyText(p.quantityMilli, p.unit, l)), MoneyCell(p.averageRate), MoneyCell(p.amount)],
          ],
        ),
        _salesTable(sales, includeCustomer: false),
        _incomingTable(payments),
      ],
    );
  }

  /// A statement of account in date order, as a bank or wallet statement
  /// reads: each sale is a debit, each payment that counts as money a
  /// credit, with the balance still due after every line. Pending, bounced
  /// and cancelled cheques are listed with their status but credit nothing.
  ExportTable _statement(List<SaleWithDetails> sales, List<PaymentRecord> payments) {
    final lines = <(DateTime, String, String, int, int, String)>[
      for (final s in sales)
        (
          s.sale.saleDate,
          refCode(s.sale.id),
          s.items.map((i) => '${i.productNameSnapshot} ${_qtyText(i.quantityMilli, i.unit, l)}').join(', '),
          s.sale.totalAmount,
          0,
          '',
        ),
      for (final p in payments)
        (
          p.receivedOn,
          refCode(p.payment.id),
          [methodLabel(p.payment.method, l), if (p.cheque != null) p.cheque!.bankName].join(' · '),
          0,
          p.state == PaymentState.confirmed ? p.amount : 0,
          p.cheque == null ? l.stateConfirmed : chequeStatusLabel(p.cheque!.status, l),
        ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    var balance = 0;
    final rows = <List<ExportCell>>[];
    for (final line in lines) {
      balance += line.$4 - line.$5;
      rows.add([
        TextCell(_date.format(line.$1)),
        TextCell(line.$2),
        TextCell(line.$3),
        line.$4 == 0 ? const TextCell('') : MoneyCell(line.$4),
        line.$5 == 0 ? const TextCell('') : MoneyCell(line.$5),
        TextCell(line.$6),
        MoneyCell(balance),
      ]);
    }
    return ExportTable(
      title: l.statementOfAccount,
      headers: [l.date, l.referenceNo, l.description, l.debitSale, l.creditReceived, l.status, l.balanceDue],
      rows: rows,
      footer: [
        TextCell(l.all),
        CountCell(lines.length),
        const TextCell(''),
        MoneyCell(lines.fold(0, (a, x) => a + x.$4)),
        MoneyCell(lines.fold(0, (a, x) => a + x.$5)),
        const TextCell(''),
        MoneyCell(balance),
      ],
    );
  }

  /// History → Sales: every sale in the filter with its goods and quantities.
  ExportDocument salesHistory(List<SaleWithDetails> sales, String filterText) => ExportDocument(
    title: '${l.historyTitle}: ${l.tabSales}',
    subtitle: filterText,
    fileBaseName: 'sales_${_fileDate.format(now)}',
    generatedAt: now,
    summary: [
      (l.totalSales, MoneyCell(sales.fold(0, (a, s) => a + s.sale.totalAmount))),
      (l.paidConfirmed, MoneyCell(sales.fold(0, (a, s) => a + s.money.confirmed))),
      (l.pendingCheques, MoneyCell(sales.fold(0, (a, s) => a + s.money.pending))),
      (l.stillOwed, MoneyCell(sales.fold(0, (a, s) => a + s.money.outstanding))),
      (l.transactions, CountCell(sales.length)),
    ],
    tables: [_salesTable(sales)],
  );

  /// History → Received: money received from customers in the filter.
  ExportDocument receivedHistory(List<PaymentRecord> payments, Map<String, Customer> customers, String filterText) =>
      ExportDocument(
        title: '${l.historyTitle}: ${l.tabReceived}',
        subtitle: filterText,
        fileBaseName: 'payments-received_${_fileDate.format(now)}',
        generatedAt: now,
        summary: [
          // Bounced and cancelled cheques are listed but add nothing.
          (
            l.paymentsReceivedHistory,
            MoneyCell(payments.fold(0, (a, p) => a + (p.state == PaymentState.voided ? 0 : p.amount))),
          ),
          (
            l.countedAsReceived,
            MoneyCell(payments.fold(0, (a, p) => a + (p.state == PaymentState.confirmed ? p.amount : 0))),
          ),
          (l.transactions, CountCell(payments.length)),
        ],
        tables: [_incomingTable(payments, customers: customers)],
      );

  /// Payments received; with [customers], a column says who paid.
  ExportTable _incomingTable(List<PaymentRecord> payments, {Map<String, Customer>? customers}) => ExportTable(
    title: l.paymentsReceivedHistory,
    headers: [
      l.date,
      l.referenceNo,
      if (customers != null) l.customer,
      l.method,
      l.chequeNumber,
      l.issuingBank,
      l.chequeDateLabel,
      l.status,
      l.amount,
      l.countedAsReceived,
    ],
    rows: [
      for (final p in payments)
        [
          TextCell(_date.format(p.payment.paymentDate)),
          TextCell(refCode(p.payment.id)),
          if (customers != null) TextCell(customers[p.payment.customerId]?.name ?? ''),
          TextCell(methodLabel(p.payment.method, l)),
          TextCell(p.cheque == null || !hasChequeNumber(p.cheque!.chequeNumber) ? '' : p.cheque!.chequeNumber),
          TextCell(p.cheque?.bankName ?? ''),
          TextCell(p.cheque == null ? '' : _date.format(p.cheque!.chequeDate)),
          TextCell(p.cheque == null ? l.stateConfirmed : chequeStatusLabel(p.cheque!.status, l)),
          MoneyCell(p.payment.amount),
          MoneyCell(p.state == PaymentState.confirmed ? p.amount : 0),
        ],
    ],
    footer: [
      TextCell(l.all),
      const TextCell(''),
      if (customers != null) const TextCell(''),
      const TextCell(''),
      const TextCell(''),
      const TextCell(''),
      const TextCell(''),
      const TextCell(''),
      MoneyCell(payments.fold(0, (a, p) => a + p.payment.amount)),
      MoneyCell(payments.fold(0, (a, p) => a + (p.state == PaymentState.confirmed ? p.amount : 0))),
    ],
  );

  ExportDocument chequeList(LedgerSnapshot ledger, ChequeFilter filter) {
    final list = ledger.cheques(filter);
    final t = LedgerSnapshot.chequeTotals(list);
    String d(DateTime? v) => v == null ? '' : _date.format(v);
    return ExportDocument(
      title: l.chequeTrackerTitle,
      subtitle: [
        if (filter.status != null) chequeStatusLabel(filter.status!, l),
        if (filter.range != null) _rangeText(DateRange(filter.range!.start, filter.range!.end)),
        if (filter.search.trim().isNotEmpty) '"${filter.search.trim()}"',
      ].join(' · ').ifEmpty(l.filterAllTime),
      fileBaseName: 'cheques_${_fileDate.format(now)}',
      generatedAt: now,
      summary: [
        (l.chequesReceivedTotal, MoneyCell(t.received)),
        (l.chequesPendingTotal, MoneyCell(t.pending)),
        (l.chequesDepositedTotal, MoneyCell(t.deposited)),
        (l.chequesClearedTotal, MoneyCell(t.cleared)),
        (l.chequesBouncedTotal, MoneyCell(t.bounced)),
      ],
      tables: [
        ExportTable(
          title: l.tabCheques,
          headers: [
            l.customer,
            l.issuingBank,
            l.chequeNumber,
            l.chequeReceivedDate,
            l.chequeDateLabel,
            l.depositDate,
            l.clearanceDate,
            l.status,
            l.amount,
            l.confirmedAmount,
          ],
          rows: [
            for (final c in list)
              [
                TextCell(c.customer.name),
                TextCell(c.cheque.bankName),
                TextCell(hasChequeNumber(c.cheque.chequeNumber) ? c.cheque.chequeNumber : ''),
                TextCell(d(c.cheque.receivedDate)),
                TextCell(d(c.cheque.chequeDate)),
                TextCell(d(c.cheque.depositDate)),
                TextCell(d(c.cheque.clearanceDate)),
                TextCell(chequeStatusLabel(c.cheque.status, l)),
                MoneyCell(c.cheque.chequeAmount),
                c.cheque.confirmedAmount == null ? const TextCell('') : MoneyCell(c.cheque.confirmedAmount!),
              ],
          ],
        ),
      ],
    );
  }

  static String _safe(String name) {
    final s = name.trim().replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
    return s.isEmpty ? 'person' : s.toLowerCase();
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}
