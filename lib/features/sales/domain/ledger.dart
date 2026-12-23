import 'package:drift/drift.dart' show OrderingTerm, Table, TableInfo;

import '../../../core/utils/ref_code.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../shared/models/enums.dart';
import 'sales_models.dart';

/// A consistent copy of everything sales-related, with every balance and
/// report calculated in one place.
///
/// The rules, in one paragraph: a sale is owed money; cash and bank transfers
/// are money as soon as they are recorded; a cheque is money only once the
/// owner confirmed it cleared. Received/deposited cheques are "pending" and
/// shown separately, and bounced or cancelled cheques count for nothing, so a
/// bounce automatically restores the outstanding balance.
class LedgerSnapshot {
  LedgerSnapshot._({
    required this.customers,
    required this.products,
    required this.sales,
    required this.itemsBySale,
    required this.payments,
  }) {
    for (final record in payments) {
      for (final a in record.allocations) {
        _byPayment.putIfAbsent(a.saleId, () => []).add((record, a));
      }
    }
  }

  /// Every customer, including archived and deleted ones (for lookups).
  final Map<String, Customer> customers;
  final Map<String, Product> products;

  /// Live (not deleted) sales, newest first.
  final List<Sale> sales;
  final Map<String, List<SaleItem>> itemsBySale;

  /// Live payments, newest first.
  final List<PaymentRecord> payments;

  final Map<String, List<(PaymentRecord, PaymentAllocation)>> _byPayment = {};

  /// The tables a snapshot depends on (for change streams).
  static List<TableInfo<Table, dynamic>> tablesOf(AppDatabase db) => [
    db.customers,
    db.products,
    db.sales,
    db.saleItems,
    db.incomingPayments,
    db.paymentAllocations,
    db.cheques,
  ];

  static Future<LedgerSnapshot> load(AppDatabase db) async {
    final customers = {for (final c in await db.select(db.customers).get()) c.id: c};
    final products = {for (final p in await db.select(db.products).get()) p.id: p};

    final sales = await (db.select(db.sales)
          ..where((s) => s.deletedAt.isNull())
          ..orderBy([
            (s) => OrderingTerm.desc(s.saleDate),
            (s) => OrderingTerm.desc(s.createdAt),
          ]))
        .get();
    final liveSaleIds = {for (final s in sales) s.id};

    final items = <String, List<SaleItem>>{};
    final itemRows = await (db.select(db.saleItems)
          ..where((i) => i.deletedAt.isNull())
          ..orderBy([(i) => OrderingTerm.asc(i.createdAt)]))
        .get();
    for (final i in itemRows) {
      items.putIfAbsent(i.saleId, () => []).add(i);
    }

    final cheques = <String, Cheque>{};
    final chequeRows = await (db.select(db.cheques)
          ..where((c) => c.deletedAt.isNull())
          ..orderBy([(c) => OrderingTerm.asc(c.createdAt)]))
        .get();
    for (final c in chequeRows) {
      cheques[c.incomingPaymentId] = c;
    }

    final allocations = <String, List<PaymentAllocation>>{};
    final allocationRows = await (db.select(db.paymentAllocations)
          ..where((a) => a.deletedAt.isNull())
          ..orderBy([(a) => OrderingTerm.asc(a.createdAt)]))
        .get();
    for (final a in allocationRows) {
      if (liveSaleIds.contains(a.saleId)) {
        allocations.putIfAbsent(a.incomingPaymentId, () => []).add(a);
      }
    }

    final paymentRows = await (db.select(db.incomingPayments)
          ..where((p) => p.deletedAt.isNull())
          ..orderBy([
            (p) => OrderingTerm.desc(p.paymentDate),
            (p) => OrderingTerm.desc(p.createdAt),
          ]))
        .get();
    final payments = [
      for (final p in paymentRows) PaymentRecord(p, cheques[p.id], allocations[p.id] ?? const []),
    ];

    return LedgerSnapshot._(
      customers: customers,
      products: products,
      sales: sales,
      itemsBySale: items,
      payments: payments,
    );
  }

  // ---- sales ----

  SaleMoney saleMoney(Sale sale) {
    var confirmed = 0;
    var pending = 0;
    for (final (record, a) in _byPayment[sale.id] ?? const <(PaymentRecord, PaymentAllocation)>[]) {
      switch (record.state) {
        case PaymentState.confirmed:
          confirmed += a.allocatedAmount;
        case PaymentState.pending:
          pending += a.allocatedAmount;
        case PaymentState.voided:
          break;
      }
    }
    return SaleMoney(total: sale.totalAmount, confirmed: confirmed, pending: pending);
  }

  SaleWithDetails? _details(Sale sale) {
    final customer = customers[sale.customerId];
    if (customer == null) return null;
    return SaleWithDetails(sale, customer, itemsBySale[sale.id] ?? const [], saleMoney(sale));
  }

  SaleWithDetails? sale(String id) {
    for (final s in sales) {
      if (s.id == id) return _details(s);
    }
    return null;
  }

  List<SaleWithDetails> saleDetails({
    DateRange? range,
    String? customerId,
    String? productId,
    String search = '',
  }) {
    final q = search.trim().toLowerCase();
    final out = <SaleWithDetails>[];
    for (final s in sales) {
      if (range != null && !range.contains(s.saleDate)) continue;
      if (customerId != null && s.customerId != customerId) continue;
      final d = _details(s);
      if (d == null) continue;
      if (productId != null && !d.items.any((i) => i.productId == productId)) continue;
      if (q.isNotEmpty) {
        final hit = d.customer.name.toLowerCase().contains(q) ||
            matchesRef(s.id, q) ||
            (s.remarks ?? '').toLowerCase().contains(q) ||
            d.items.any((i) => i.productNameSnapshot.toLowerCase().contains(q));
        if (!hit) continue;
      }
      out.add(d);
    }
    return out;
  }

  /// Sales of [customerId] that can still take a payment, oldest first.
  List<SaleWithDetails> openSales(String customerId, {String? ignorePaymentId}) {
    final out = <SaleWithDetails>[];
    for (final s in sales.reversed) {
      if (s.customerId != customerId) continue;
      final d = _detailsIgnoring(s, ignorePaymentId);
      if (d != null && d.money.open > 0) out.add(d);
    }
    return out;
  }

  /// Like [saleMoney] but pretending [ignorePaymentId] was not recorded, so
  /// that editing a payment's allocation can reuse its own amounts.
  SaleWithDetails? _detailsIgnoring(Sale sale, String? ignorePaymentId) {
    final customer = customers[sale.customerId];
    if (customer == null) return null;
    var confirmed = 0;
    var pending = 0;
    for (final (record, a) in _byPayment[sale.id] ?? const <(PaymentRecord, PaymentAllocation)>[]) {
      if (record.payment.id == ignorePaymentId) continue;
      switch (record.state) {
        case PaymentState.confirmed:
          confirmed += a.allocatedAmount;
        case PaymentState.pending:
          pending += a.allocatedAmount;
        case PaymentState.voided:
          break;
      }
    }
    return SaleWithDetails(
      sale,
      customer,
      itemsBySale[sale.id] ?? const [],
      SaleMoney(total: sale.totalAmount, confirmed: confirmed, pending: pending),
    );
  }

  /// Money tied to [sale] by payments that are not void, optionally ignoring
  /// one payment. Used to refuse edits that would leave a sale over-paid.
  int allocatedToSale(String saleId, {String? ignorePaymentId}) {
    var total = 0;
    for (final (record, a) in _byPayment[saleId] ?? const <(PaymentRecord, PaymentAllocation)>[]) {
      if (record.payment.id == ignorePaymentId) continue;
      if (record.state != PaymentState.voided) total += a.allocatedAmount;
    }
    return total;
  }

  bool saleHasActiveAllocations(String saleId) => (_byPayment[saleId] ?? const []).isNotEmpty;

  // ---- customers ----

  Iterable<Customer> get liveCustomers => customers.values.where((c) => c.deletedAt == null);

  List<PaymentRecord> paymentsOf(String customerId) => [
    for (final p in payments)
      if (p.payment.customerId == customerId) p,
  ];

  PaymentRecord? payment(String id) {
    for (final p in payments) {
      if (p.payment.id == id) return p;
    }
    return null;
  }

  CustomerSummary customerSummary(Customer customer) {
    var total = 0;
    var confirmed = 0;
    var count = 0;
    final lines = <SaleItem>[];
    for (final s in sales) {
      if (s.customerId != customer.id) continue;
      count++;
      total += s.totalAmount;
      confirmed += saleMoney(s).confirmed;
      lines.addAll(itemsBySale[s.id] ?? const []);
    }
    var pending = 0;
    var credit = 0;
    for (final p in paymentsOf(customer.id)) {
      if (p.state == PaymentState.pending) pending += p.payment.amount;
      credit += p.credit;
    }
    return CustomerSummary(
      customer: customer,
      saleCount: count,
      totalSales: total,
      confirmed: confirmed,
      pendingCheques: pending,
      credit: credit,
      products: _groupItems(lines),
    );
  }

  /// Every non-deleted customer, outstanding balance first.
  List<CustomerSummary> customerSummaries() {
    final out = [for (final c in liveCustomers) customerSummary(c)];
    out.sort((a, b) {
      final byOwed = b.outstanding.compareTo(a.outstanding);
      return byOwed != 0 ? byOwed : a.customer.name.toLowerCase().compareTo(b.customer.name.toLowerCase());
    });
    return out;
  }

  // ---- cheques ----

  List<ChequeDetails> cheques([ChequeFilter filter = const ChequeFilter()]) {
    final q = filter.search.trim().toLowerCase();
    final out = <ChequeDetails>[];
    for (final record in payments) {
      final c = record.cheque;
      if (c == null) continue;
      final customer = customers[record.payment.customerId];
      if (customer == null) continue;
      if (filter.status != null && c.status != filter.status) continue;
      if (filter.customerId != null && customer.id != filter.customerId) continue;
      if (filter.bank != null && c.bankName.toLowerCase() != filter.bank!.toLowerCase()) continue;
      final range = filter.range;
      if (range != null && !(c.chequeDate.isBefore(range.end) && !c.chequeDate.isBefore(range.start))) {
        continue;
      }
      if (q.isNotEmpty &&
          !(c.chequeNumber.toLowerCase().contains(q) ||
              matchesRef(record.payment.id, q) ||
              customer.name.toLowerCase().contains(q) ||
              c.bankName.toLowerCase().contains(q))) {
        continue;
      }
      out.add(_chequeDetails(record, customer, c));
    }
    return out;
  }

  ChequeDetails? chequeOf(String paymentId) {
    final record = payment(paymentId);
    final c = record?.cheque;
    final customer = record == null ? null : customers[record.payment.customerId];
    if (record == null || c == null || customer == null) return null;
    return _chequeDetails(record, customer, c);
  }

  ChequeDetails _chequeDetails(PaymentRecord record, Customer customer, Cheque c) {
    final saleById = {for (final s in sales) s.id: s};
    return ChequeDetails(record, customer, c, [
      for (final a in record.allocations)
        if (saleById[a.saleId] != null) (saleById[a.saleId]!, a.allocatedAmount),
    ]);
  }

  /// Distinct bank names already used, for the filter and suggestions.
  List<String> bankNames() {
    final seen = <String, String>{};
    for (final p in payments) {
      final b = p.cheque?.bankName.trim();
      if (b != null && b.isNotEmpty) seen.putIfAbsent(b.toLowerCase(), () => b);
    }
    return seen.values.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  static ChequeTotals chequeTotals(List<ChequeDetails> list) {
    var received = 0, pending = 0, deposited = 0, cleared = 0, bounced = 0, cancelled = 0;
    for (final d in list) {
      final c = d.cheque;
      switch (c.status) {
        case ChequeStatus.received:
          pending += c.chequeAmount;
          received += c.chequeAmount;
        case ChequeStatus.deposited:
          deposited += c.chequeAmount;
          received += c.chequeAmount;
        case ChequeStatus.cleared:
          cleared += d.record.amount;
          received += c.chequeAmount;
        case ChequeStatus.bounced:
          bounced += c.chequeAmount;
          received += c.chequeAmount;
        case ChequeStatus.cancelled:
          cancelled += c.chequeAmount;
      }
    }
    return ChequeTotals(
      received: received,
      pending: pending,
      deposited: deposited,
      cleared: cleared,
      bounced: bounced,
      cancelled: cancelled,
      count: list.length,
    );
  }

  /// Cheques still waiting (received or deposited), earliest date first.
  List<ChequeDetails> upcomingCheques() {
    final list = [
      for (final d in cheques())
        if (d.cheque.status == ChequeStatus.received || d.cheque.status == ChequeStatus.deposited) d,
    ]..sort((a, b) => a.cheque.chequeDate.compareTo(b.cheque.chequeDate));
    return list;
  }

  // ---- totals and reports ----

  /// Everything customers still owe: sales minus confirmed payments.
  int get totalOutstanding {
    var total = 0;
    for (final s in sales) {
      total += saleMoney(s).outstanding;
    }
    return total;
  }

  int get totalPendingCheques {
    var total = 0;
    for (final p in payments) {
      if (p.state == PaymentState.pending) total += p.payment.amount;
    }
    return total;
  }

  int get totalCredit => payments.fold(0, (s, p) => s + p.credit);

  int confirmedIncoming(DateRange? range) {
    var total = 0;
    for (final p in payments) {
      if (p.state != PaymentState.confirmed) continue;
      if (range != null && !range.contains(p.receivedOn)) continue;
      total += p.amount;
    }
    return total;
  }

  /// Confirmed money received on each day of [range] that had any.
  Map<DateTime, int> confirmedIncomingByDay(DateRange range) {
    final out = <DateTime, int>{};
    for (final p in payments) {
      if (p.state != PaymentState.confirmed || !range.contains(p.receivedOn)) continue;
      out.update(dateOnly(p.receivedOn), (v) => v + p.amount, ifAbsent: () => p.amount);
    }
    return out;
  }

  IncomingSummary incomingSummary(DateRange? range) {
    var recorded = 0;
    var count = 0;
    for (final s in sales) {
      if (range != null && !range.contains(s.saleDate)) continue;
      recorded += s.totalAmount;
      count++;
    }
    return IncomingSummary(
      salesRecorded: recorded,
      saleCount: count,
      confirmedIncoming: confirmedIncoming(range),
      pendingCheques: totalPendingCheques,
      outstanding: totalOutstanding,
      credit: totalCredit,
    );
  }

  SalesReport salesReport(DateRange range) {
    final list = saleDetails(range: range);
    final lines = <SaleItem>[];
    final perCustomer = <String, (int, int)>{};
    final perDay = <DateTime, (int, int)>{};
    var total = 0, confirmed = 0, pending = 0, outstanding = 0;
    for (final d in list) {
      lines.addAll(d.items);
      total += d.sale.totalAmount;
      confirmed += d.money.confirmed;
      pending += d.money.pending;
      outstanding += d.money.outstanding;
      final c = perCustomer[d.customer.id] ?? (0, 0);
      perCustomer[d.customer.id] = (c.$1 + 1, c.$2 + d.sale.totalAmount);
      final day = dateOnly(d.sale.saleDate);
      final dd = perDay[day] ?? (0, 0);
      perDay[day] = (dd.$1 + 1, dd.$2 + d.sale.totalAmount);
    }
    final customerRows = [
      for (final e in perCustomer.entries) CustomerSalesRow(customers[e.key]!, e.value.$1, e.value.$2),
    ]..sort((a, b) => b.amount.compareTo(a.amount));
    final dayRows = [
      for (final e in perDay.entries) CustomerDayRow(e.key, e.value.$1, e.value.$2),
    ]..sort((a, b) => a.day.compareTo(b.day));
    return SalesReport(
      start: range.start,
      end: range.end,
      sales: list,
      products: _groupItems(lines),
      customers: customerRows,
      days: dayRows,
      totalAmount: total,
      collectedInPeriod: confirmedIncoming(range),
      confirmedOnSales: confirmed,
      pendingOnSales: pending,
      outstandingOnSales: outstanding,
    );
  }

  ProductReport? productReport(String productId, DateRange? range) {
    final product = products[productId];
    if (product == null) return null;
    final lines = <ProductSaleLine>[];
    final items = <SaleItem>[];
    for (final s in sales) {
      if (range != null && !range.contains(s.saleDate)) continue;
      for (final i in itemsBySale[s.id] ?? const <SaleItem>[]) {
        if (i.productId != productId) continue;
        items.add(i);
        lines.add(
          ProductSaleLine(
            date: s.saleDate,
            customerName: customers[s.customerId]?.name ?? '',
            quantityMilli: i.quantityMilli,
            unit: i.unit,
            rate: i.ratePerUnit,
            total: i.lineTotal,
            saleId: s.id,
          ),
        );
      }
    }
    return ProductReport(product: product, byUnit: _groupItems(items), lines: lines);
  }

  /// Totals per product and unit. Different units are kept apart, never
  /// converted into each other.
  static List<ProductQuantity> _groupItems(List<SaleItem> items) {
    final groups = <String, List<SaleItem>>{};
    for (final i in items) {
      groups.putIfAbsent('${i.productId}|${i.unit}', () => []).add(i);
    }
    final out = <ProductQuantity>[];
    for (final g in groups.values) {
      final latest = g.reduce((a, b) => a.createdAt.isAfter(b.createdAt) ? a : b);
      out.add(
        ProductQuantity(
          productId: latest.productId,
          name: latest.productNameSnapshot,
          unit: latest.unit,
          quantityMilli: g.fold(0, (s, i) => s + i.quantityMilli),
          amount: g.fold(0, (s, i) => s + i.lineTotal),
          transactions: g.map((i) => i.saleId).toSet().length,
        ),
      );
    }
    out.sort((a, b) => b.amount.compareTo(a.amount));
    return out;
  }
}
