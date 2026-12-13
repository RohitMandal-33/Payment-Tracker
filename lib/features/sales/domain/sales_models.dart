import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/money.dart';
import '../../../shared/models/enums.dart';

/// Quantities are stored in thousandths of a unit and rates in paisa per
/// unit, so every total is exact integer arithmetic.
class Qty {
  Qty._();

  /// Largest quantity accepted: 9,999,999.999 units.
  static const int maxMilli = 9999999999;

  static final NumberFormat _grouping = NumberFormat('#,##,##0', 'en_IN');

  static const _devanagari = {
    '०': '0', '१': '1', '२': '2', '३': '3', '४': '4',
    '५': '5', '६': '6', '७': '7', '८': '8', '९': '9',
  };

  /// Parses `2000`, `2,000.5` or `२०००` into thousandths. Null if invalid.
  static int? parse(String input) {
    var text = input.trim().replaceAll(',', '').replaceAll(' ', '');
    _devanagari.forEach((k, v) => text = text.replaceAll(k, v));
    if (text.isEmpty) return null;
    final m = RegExp(r'^(\d{0,7})(?:\.(\d{0,3}))?$').firstMatch(text);
    if (m == null || (m.group(1)!.isEmpty && (m.group(2) ?? '').isEmpty)) return null;
    final whole = m.group(1)!.isEmpty ? 0 : int.parse(m.group(1)!);
    final milli = whole * 1000 + int.parse((m.group(2) ?? '').padRight(3, '0'));
    return (milli <= 0 || milli > maxMilli) ? null : milli;
  }

  /// `2,000` or `2.5`.
  static String format(int milli) {
    final whole = milli ~/ 1000;
    final fraction = milli % 1000;
    final w = _grouping.format(whole);
    if (fraction == 0) return w;
    var f = fraction.toString().padLeft(3, '0');
    f = f.replaceFirst(RegExp(r'0+$'), '');
    return '$w.$f';
  }

  /// Text for pre-filling a field, e.g. `2000` or `2.5`.
  static String toInputText(int milli) {
    final whole = milli ~/ 1000;
    final fraction = milli % 1000;
    if (fraction == 0) return '$whole';
    return '$whole.${fraction.toString().padLeft(3, '0').replaceFirst(RegExp(r'0+$'), '')}';
  }

  /// Line total in paisa = quantity × rate, rounded to the nearest paisa.
  /// Null when it would be zero or larger than the app accepts.
  static int? lineTotal(int quantityMilli, int ratePaisa) {
    if (quantityMilli <= 0 || ratePaisa <= 0) return null;
    final product = BigInt.from(quantityMilli) * BigInt.from(ratePaisa);
    final total = (product + BigInt.from(500)) ~/ BigInt.from(1000);
    if (total < BigInt.one || total > BigInt.from(Money.maxPaisa)) return null;
    return total.toInt();
  }
}

/// Units offered by default. Anything else is a custom unit typed by the
/// owner; quantities are never converted between units.
const defaultUnits = ['KG', 'Quintal', 'Metric Ton', 'Sack'];

// ---- inputs ----

class SaleLineInput {
  const SaleLineInput({
    required this.productId,
    required this.quantityMilli,
    required this.unit,
    required this.ratePerUnit,
    this.productName,
  });

  final String productId;
  final int quantityMilli;
  final String unit;
  final int ratePerUnit;

  /// Name to keep with the sale (e.g. in the owner's language). Falls back to
  /// the product's current name.
  final String? productName;
}

class SaleInput {
  const SaleInput({
    required this.customerId,
    required this.date,
    required this.lines,
    this.remarks,
  });

  final String customerId;
  final DateTime date;
  final List<SaleLineInput> lines;
  final String? remarks;
}

class CustomerInput {
  const CustomerInput({
    required this.name,
    this.contactPerson,
    this.phone,
    this.address,
    this.notes,
  });

  final String name;
  final String? contactPerson;
  final String? phone;
  final String? address;
  final String? notes;
}

class AllocationInput {
  const AllocationInput({required this.saleId, required this.amount});
  final String saleId;
  final int amount;
}

/// What is stored when a cheque has no number: the column cannot be empty.
const noChequeNumber = '-';

/// True when [stored] is a real cheque number the owner typed (older records
/// have one; new cheques are saved without).
bool hasChequeNumber(String stored) {
  final n = stored.trim();
  return n.isNotEmpty && n != noChequeNumber;
}

class ChequeInput {
  const ChequeInput({
    this.number = '',
    required this.bank,
    required this.chequeDate,
    this.depositDate,
    this.remarks,
    this.imagePath,
  });

  final String number;
  final String bank;

  /// The date written on the cheque.
  final DateTime chequeDate;
  final DateTime? depositDate;
  final String? remarks;
  final String? imagePath;
}

class IncomingPaymentInput {
  const IncomingPaymentInput({
    required this.customerId,
    required this.method,
    required this.amount,
    required this.date,
    this.allocations = const [],
    this.keepRemainderAsCredit = false,
    this.cheque,
    this.remarks,
  });

  final String customerId;
  final IncomingMethod method;
  final int amount;

  /// Date money (or the cheque) was received.
  final DateTime date;
  final List<AllocationInput> allocations;

  /// The owner explicitly accepts that part of this payment settles no sale.
  final bool keepRemainderAsCredit;
  final ChequeInput? cheque;
  final String? remarks;
}

// ---- derived values ----

enum PaymentState {
  /// Money is in: cash/transfer, or a cleared cheque.
  confirmed,

  /// A cheque that is received or deposited but not yet cleared.
  pending,

  /// A bounced or cancelled cheque: counts for nothing.
  voided,
}

/// A payment together with its cheque and the sales it settles.
class PaymentRecord {
  PaymentRecord(this.payment, this.cheque, this.allocations);

  final IncomingPayment payment;
  final Cheque? cheque;
  final List<PaymentAllocation> allocations;

  bool get isCheque => payment.method == IncomingMethod.cheque;

  PaymentState get state {
    if (!isCheque) return PaymentState.confirmed;
    final c = cheque;
    if (c == null) return PaymentState.pending;
    return switch (c.status) {
      ChequeStatus.cleared => PaymentState.confirmed,
      ChequeStatus.received || ChequeStatus.deposited => PaymentState.pending,
      ChequeStatus.bounced || ChequeStatus.cancelled => PaymentState.voided,
    };
  }

  /// What the bank/customer actually paid. For a pending or void cheque this
  /// is the face amount, which is not money yet; check [state].
  int get amount {
    if (isCheque && state == PaymentState.confirmed) {
      return cheque?.confirmedAmount ?? cheque?.chequeAmount ?? payment.amount;
    }
    return payment.amount;
  }

  int get allocated => allocations.fold(0, (s, a) => s + a.allocatedAmount);

  /// Confirmed money not tied to any sale: the customer's credit.
  int get credit => state == PaymentState.confirmed ? amount - allocated : 0;

  /// The day the money counted as received.
  DateTime get receivedOn => (isCheque && state == PaymentState.confirmed)
      ? (cheque?.clearanceDate ?? payment.paymentDate)
      : payment.paymentDate;
}

class SaleMoney {
  const SaleMoney({required this.total, required this.confirmed, required this.pending});

  final int total;

  /// Allocated from confirmed (cleared / cash) payments.
  final int confirmed;

  /// Allocated from cheques not yet cleared. Not yet money.
  final int pending;

  /// Sale total minus confirmed payments. Pending cheques do not reduce it.
  int get outstanding => total - confirmed;

  /// How much more could still be allocated to this sale.
  int get open => (total - confirmed - pending).clamp(0, total);
}

class SaleWithDetails {
  const SaleWithDetails(this.sale, this.customer, this.items, this.money);

  final Sale sale;
  final Customer customer;
  final List<SaleItem> items;
  final SaleMoney money;
}

class ProductQuantity {
  const ProductQuantity({
    required this.productId,
    required this.name,
    required this.unit,
    required this.quantityMilli,
    required this.amount,
    required this.transactions,
  });

  final String productId;
  final String name;
  final String unit;
  final int quantityMilli;
  final int amount;
  final int transactions;

  /// Average price of one unit in paisa.
  int get averageRate => quantityMilli == 0 ? 0 : (amount * 1000 / quantityMilli).round();
}

class CustomerSummary {
  const CustomerSummary({
    required this.customer,
    required this.saleCount,
    required this.totalSales,
    required this.confirmed,
    required this.pendingCheques,
    required this.credit,
    required this.products,
  });

  final Customer customer;
  final int saleCount;
  final int totalSales;
  final int confirmed;

  /// Face value of cheques received but not cleared.
  final int pendingCheques;

  /// Confirmed money that settles no sale.
  final int credit;
  final List<ProductQuantity> products;

  int get outstanding => totalSales - confirmed;
}

class ChequeDetails {
  const ChequeDetails(this.record, this.customer, this.cheque, this.sales);

  final PaymentRecord record;
  final Customer customer;
  final Cheque cheque;

  /// Sales this cheque settles, with the allocated amounts.
  final List<(Sale, int)> sales;
}

class ChequeTotals {
  const ChequeTotals({
    required this.received,
    required this.pending,
    required this.deposited,
    required this.cleared,
    required this.bounced,
    required this.cancelled,
    required this.count,
  });

  /// Everything received except cancelled cheques.
  final int received;
  final int pending;
  final int deposited;
  final int cleared;
  final int bounced;
  final int cancelled;
  final int count;

  /// Not yet money: received plus deposited.
  int get awaitingClearance => pending + deposited;
}

class ChequeFilter {
  const ChequeFilter({
    this.status,
    this.customerId,
    this.bank,
    this.range,
    this.search = '',
  });

  final ChequeStatus? status;
  final String? customerId;
  final String? bank;

  /// Filters on the date written on the cheque.
  final DateRange? range;
  final String search;
}

class CustomerDayRow {
  const CustomerDayRow(this.day, this.count, this.amount);
  final DateTime day;
  final int count;
  final int amount;
}

class CustomerSalesRow {
  const CustomerSalesRow(this.customer, this.count, this.amount);
  final Customer customer;
  final int count;
  final int amount;
}

/// Sales made in a period and how much of it has been collected.
class SalesReport {
  const SalesReport({
    required this.start,
    required this.end,
    required this.sales,
    required this.products,
    required this.customers,
    required this.days,
    required this.totalAmount,
    required this.collectedInPeriod,
    required this.confirmedOnSales,
    required this.pendingOnSales,
    required this.outstandingOnSales,
  });

  final DateTime start;
  final DateTime end;
  final List<SaleWithDetails> sales;
  final List<ProductQuantity> products;
  final List<CustomerSalesRow> customers;
  final List<CustomerDayRow> days;
  final int totalAmount;

  /// Cash actually received (cleared) in the period, for any sale.
  final int collectedInPeriod;

  /// For the sales made in the period: collected, in pending cheques, owed.
  final int confirmedOnSales;
  final int pendingOnSales;
  final int outstandingOnSales;

  int get saleCount => sales.length;
}

class ProductSaleLine {
  const ProductSaleLine({
    required this.date,
    required this.customerName,
    required this.quantityMilli,
    required this.unit,
    required this.rate,
    required this.total,
    required this.saleId,
  });

  final DateTime date;
  final String customerName;
  final int quantityMilli;
  final String unit;
  final int rate;
  final int total;
  final String saleId;
}

class ProductReport {
  const ProductReport({required this.product, required this.byUnit, required this.lines});

  final Product product;
  final List<ProductQuantity> byUnit;
  final List<ProductSaleLine> lines;

  int get totalAmount => byUnit.fold(0, (s, p) => s + p.amount);
  int get transactions => lines.map((l) => l.saleId).toSet().length;
}

/// Money in and money still to come, for the home dashboard.
class IncomingSummary {
  const IncomingSummary({
    required this.salesRecorded,
    required this.saleCount,
    required this.confirmedIncoming,
    required this.pendingCheques,
    required this.outstanding,
    required this.credit,
  });

  /// Sales made in the period (value, not cash).
  final int salesRecorded;
  final int saleCount;

  /// Cash and cleared cheques received in the period.
  final int confirmedIncoming;

  /// Cheques received or deposited, not yet cleared (as of now).
  final int pendingCheques;

  /// What customers still owe, all time (as of now).
  final int outstanding;
  final int credit;
}
