import '../../shared/models/enums.dart';
import '../database/app_database.dart';

/// Table names used in backup files and in the cloud database.
class SyncTables {
  SyncTables._();
  static const people = 'people';
  static const categories = 'expense_categories';
  static const payments = 'payments';
  static const expenses = 'business_expenses';
  static const customers = 'customers';
  static const products = 'products';
  static const sales = 'sales';
  static const saleItems = 'sale_items';
  static const incomingPayments = 'incoming_payments';
  static const allocations = 'payment_allocations';
  static const cheques = 'cheques';
  static const auditLogs = 'audit_logs';

  /// Parents before children so references always resolve.
  static const ordered = [
    people,
    categories,
    customers,
    products,
    payments,
    expenses,
    sales,
    saleItems,
    incomingPayments,
    cheques,
    allocations,
    auditLogs,
  ];
}

/// Thrown when a backup or cloud record is malformed.
class BackupFormatException implements Exception {
  const BackupFormatException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Converts records to and from the portable snake_case map format shared by
/// backup files and the Supabase tables. Every decode is validated.
class RecordCodec {
  RecordCodec._();

  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  // ---- encode ----

  static String ts(DateTime d) => d.toUtc().toIso8601String();
  static String? tsN(DateTime? d) => d == null ? null : ts(d);

  static Map<String, Object?> person(Person p) => {
    'id': p.id,
    'name': p.name,
    'category': p.category.name,
    'phone': p.phone,
    'address': p.address,
    'notes': p.notes,
    'is_archived': p.isArchived,
    'created_at': ts(p.createdAt),
    'updated_at': ts(p.updatedAt),
    'deleted_at': tsN(p.deletedAt),
  };

  static Map<String, Object?> category(ExpenseCategory c) => {
    'id': c.id,
    'name': c.name,
    'system_key': c.systemKey,
    'icon_key': c.iconKey,
    'sort_order': c.sortOrder,
    'is_archived': c.isArchived,
    'created_at': ts(c.createdAt),
    'updated_at': ts(c.updatedAt),
    'deleted_at': tsN(c.deletedAt),
  };

  static Map<String, Object?> payment(Payment p) => {
    'id': p.id,
    'person_id': p.personId,
    'amount': p.amount,
    'payment_type': p.paymentType.name,
    'purpose': p.purpose,
    'remarks': p.remarks,
    // Only present when the payment has goods, so a cloud project that has
    // not had migration 0003 yet still accepts every other payment.
    if (p.goodsRate != null) ...{
      'goods_name': p.goodsName,
      'goods_quantity_milli': p.goodsQuantityMilli,
      'goods_unit': p.goodsUnit,
      'goods_rate': p.goodsRate,
    },
    'payment_date': ts(p.paymentDate),
    'created_at': ts(p.createdAt),
    'updated_at': ts(p.updatedAt),
    'deleted_at': tsN(p.deletedAt),
  };

  static Map<String, Object?> expense(BusinessExpense e) => {
    'id': e.id,
    'category_id': e.categoryId,
    'amount': e.amount,
    'description': e.description,
    'remarks': e.remarks,
    'vendor_name': e.vendorName,
    'expense_date': ts(e.expenseDate),
    'created_at': ts(e.createdAt),
    'updated_at': ts(e.updatedAt),
    'deleted_at': tsN(e.deletedAt),
  };

  static Map<String, Object?> customer(Customer c) => {
    'id': c.id,
    'name': c.name,
    'contact_person': c.contactPerson,
    'phone': c.phone,
    'address': c.address,
    'notes': c.notes,
    'is_archived': c.isArchived,
    'created_at': ts(c.createdAt),
    'updated_at': ts(c.updatedAt),
    'deleted_at': tsN(c.deletedAt),
  };

  static Map<String, Object?> product(Product p) => {
    'id': p.id,
    'name': p.name,
    'default_unit': p.defaultUnit,
    'system_key': p.systemKey,
    'is_archived': p.isArchived,
    'created_at': ts(p.createdAt),
    'updated_at': ts(p.updatedAt),
  };

  static Map<String, Object?> sale(Sale s) => {
    'id': s.id,
    'customer_id': s.customerId,
    'sale_date': ts(s.saleDate),
    'total_amount': s.totalAmount,
    'remarks': s.remarks,
    'created_at': ts(s.createdAt),
    'updated_at': ts(s.updatedAt),
    'deleted_at': tsN(s.deletedAt),
  };

  static Map<String, Object?> saleItem(SaleItem i) => {
    'id': i.id,
    'sale_id': i.saleId,
    'product_id': i.productId,
    'product_name_snapshot': i.productNameSnapshot,
    'quantity_milli': i.quantityMilli,
    'unit': i.unit,
    'rate_per_unit': i.ratePerUnit,
    'line_total': i.lineTotal,
    'created_at': ts(i.createdAt),
    'updated_at': ts(i.updatedAt),
    'deleted_at': tsN(i.deletedAt),
  };

  static Map<String, Object?> incomingPayment(IncomingPayment p) => {
    'id': p.id,
    'customer_id': p.customerId,
    'method': p.method.name,
    'amount': p.amount,
    'payment_date': ts(p.paymentDate),
    'remarks': p.remarks,
    'created_at': ts(p.createdAt),
    'updated_at': ts(p.updatedAt),
    'deleted_at': tsN(p.deletedAt),
  };

  static Map<String, Object?> allocation(PaymentAllocation a) => {
    'id': a.id,
    'incoming_payment_id': a.incomingPaymentId,
    'sale_id': a.saleId,
    'allocated_amount': a.allocatedAmount,
    'created_at': ts(a.createdAt),
    'updated_at': ts(a.updatedAt),
    'deleted_at': tsN(a.deletedAt),
  };

  /// The cheque photo path is deliberately left out: it only exists on this
  /// phone.
  static Map<String, Object?> cheque(Cheque c) => {
    'id': c.id,
    'incoming_payment_id': c.incomingPaymentId,
    'cheque_number': c.chequeNumber,
    'bank_name': c.bankName,
    'cheque_amount': c.chequeAmount,
    'received_date': ts(c.receivedDate),
    'cheque_date': ts(c.chequeDate),
    'deposit_date': tsN(c.depositDate),
    'clearance_date': tsN(c.clearanceDate),
    'status': c.status.name,
    'confirmed_amount': c.confirmedAmount,
    'remarks': c.remarks,
    'created_at': ts(c.createdAt),
    'updated_at': ts(c.updatedAt),
    'deleted_at': tsN(c.deletedAt),
  };

  static Map<String, Object?> auditLog(AuditLog a) => {
    'id': a.id,
    'record_id': a.recordId,
    'record_type': a.recordType,
    'action': a.action,
    'previous_value': a.previousValue,
    'new_value': a.newValue,
    'created_at': ts(a.createdAt),
    'updated_at': ts(a.updatedAt),
  };

  // ---- decode ----

  static Person personFrom(Map<String, dynamic> m, SyncStatus status) => Person(
    id: _id(m, 'id'),
    name: _text(m, 'name', max: 120),
    category: _enum(PersonCategory.values, m, 'category'),
    phone: _optText(m, 'phone'),
    address: _optText(m, 'address'),
    notes: _optText(m, 'notes'),
    isArchived: _bool(m, 'is_archived'),
    createdAt: _date(m, 'created_at'),
    updatedAt: _date(m, 'updated_at'),
    deletedAt: _optDate(m, 'deleted_at'),
    syncStatus: status,
  );

  static ExpenseCategory categoryFrom(Map<String, dynamic> m, SyncStatus status) =>
      ExpenseCategory(
        id: _id(m, 'id'),
        name: _text(m, 'name', max: 60),
        systemKey: _optText(m, 'system_key'),
        iconKey: _optText(m, 'icon_key') ?? 'other',
        sortOrder: _int(m, 'sort_order'),
        isArchived: _bool(m, 'is_archived'),
        createdAt: _date(m, 'created_at'),
        updatedAt: _date(m, 'updated_at'),
        deletedAt: _optDate(m, 'deleted_at'),
        syncStatus: status,
      );

  static Payment paymentFrom(Map<String, dynamic> m, SyncStatus status) => Payment(
    id: _id(m, 'id'),
    personId: _id(m, 'person_id'),
    amount: _amount(m),
    paymentType: _enum(PaymentType.values, m, 'payment_type'),
    purpose: _text(m, 'purpose', max: 200),
    remarks: _optText(m, 'remarks'),
    goodsName: _optText(m, 'goods_name'),
    goodsQuantityMilli: _optPositive(m, 'goods_quantity_milli'),
    goodsUnit: _optText(m, 'goods_unit'),
    goodsRate: _optPositive(m, 'goods_rate'),
    paymentDate: _date(m, 'payment_date'),
    createdAt: _date(m, 'created_at'),
    updatedAt: _date(m, 'updated_at'),
    deletedAt: _optDate(m, 'deleted_at'),
    syncStatus: status,
  );

  static BusinessExpense expenseFrom(Map<String, dynamic> m, SyncStatus status) =>
      BusinessExpense(
        id: _id(m, 'id'),
        categoryId: _id(m, 'category_id'),
        amount: _amount(m),
        description: _text(m, 'description', max: 200),
        remarks: _optText(m, 'remarks'),
        vendorName: _optText(m, 'vendor_name'),
        expenseDate: _date(m, 'expense_date'),
        createdAt: _date(m, 'created_at'),
        updatedAt: _date(m, 'updated_at'),
        deletedAt: _optDate(m, 'deleted_at'),
        syncStatus: status,
      );

  static Customer customerFrom(Map<String, dynamic> m, SyncStatus status) => Customer(
    id: _id(m, 'id'),
    name: _text(m, 'name', max: 120),
    contactPerson: _optText(m, 'contact_person'),
    phone: _optText(m, 'phone'),
    address: _optText(m, 'address'),
    notes: _optText(m, 'notes'),
    isArchived: _bool(m, 'is_archived'),
    createdAt: _date(m, 'created_at'),
    updatedAt: _date(m, 'updated_at'),
    deletedAt: _optDate(m, 'deleted_at'),
    syncStatus: status,
  );

  static Product productFrom(Map<String, dynamic> m, SyncStatus status) => Product(
    id: _id(m, 'id'),
    name: _text(m, 'name', max: 80),
    defaultUnit: _text(m, 'default_unit', max: 40),
    systemKey: _optText(m, 'system_key'),
    isArchived: _bool(m, 'is_archived'),
    createdAt: _date(m, 'created_at'),
    updatedAt: _date(m, 'updated_at'),
    syncStatus: status,
  );

  static Sale saleFrom(Map<String, dynamic> m, SyncStatus status) => Sale(
    id: _id(m, 'id'),
    customerId: _id(m, 'customer_id'),
    saleDate: _date(m, 'sale_date'),
    totalAmount: _positive(m, 'total_amount'),
    remarks: _optText(m, 'remarks'),
    createdAt: _date(m, 'created_at'),
    updatedAt: _date(m, 'updated_at'),
    deletedAt: _optDate(m, 'deleted_at'),
    syncStatus: status,
  );

  static SaleItem saleItemFrom(Map<String, dynamic> m, SyncStatus status) => SaleItem(
    id: _id(m, 'id'),
    saleId: _id(m, 'sale_id'),
    productId: _id(m, 'product_id'),
    productNameSnapshot: _text(m, 'product_name_snapshot', max: 120),
    quantityMilli: _positive(m, 'quantity_milli'),
    unit: _text(m, 'unit', max: 40),
    ratePerUnit: _positive(m, 'rate_per_unit'),
    lineTotal: _positive(m, 'line_total'),
    createdAt: _date(m, 'created_at'),
    updatedAt: _date(m, 'updated_at'),
    deletedAt: _optDate(m, 'deleted_at'),
    syncStatus: status,
  );

  static IncomingPayment incomingPaymentFrom(Map<String, dynamic> m, SyncStatus status) =>
      IncomingPayment(
        id: _id(m, 'id'),
        customerId: _id(m, 'customer_id'),
        method: _enum(IncomingMethod.values, m, 'method'),
        amount: _amount(m),
        paymentDate: _date(m, 'payment_date'),
        remarks: _optText(m, 'remarks'),
        createdAt: _date(m, 'created_at'),
        updatedAt: _date(m, 'updated_at'),
        deletedAt: _optDate(m, 'deleted_at'),
        syncStatus: status,
      );

  static PaymentAllocation allocationFrom(Map<String, dynamic> m, SyncStatus status) =>
      PaymentAllocation(
        id: _id(m, 'id'),
        incomingPaymentId: _id(m, 'incoming_payment_id'),
        saleId: _id(m, 'sale_id'),
        allocatedAmount: _positive(m, 'allocated_amount'),
        createdAt: _date(m, 'created_at'),
        updatedAt: _date(m, 'updated_at'),
        deletedAt: _optDate(m, 'deleted_at'),
        syncStatus: status,
      );

  static Cheque chequeFrom(Map<String, dynamic> m, SyncStatus status) => Cheque(
    id: _id(m, 'id'),
    incomingPaymentId: _id(m, 'incoming_payment_id'),
    chequeNumber: _text(m, 'cheque_number', max: 40),
    bankName: _text(m, 'bank_name', max: 80),
    chequeAmount: _positive(m, 'cheque_amount'),
    receivedDate: _date(m, 'received_date'),
    chequeDate: _date(m, 'cheque_date'),
    depositDate: _optDate(m, 'deposit_date'),
    clearanceDate: _optDate(m, 'clearance_date'),
    status: _enum(ChequeStatus.values, m, 'status'),
    confirmedAmount: m['confirmed_amount'] == null ? null : _positive(m, 'confirmed_amount'),
    remarks: _optText(m, 'remarks'),
    imagePath: null,
    createdAt: _date(m, 'created_at'),
    updatedAt: _date(m, 'updated_at'),
    deletedAt: _optDate(m, 'deleted_at'),
    syncStatus: status,
  );

  static AuditLog auditLogFrom(Map<String, dynamic> m, SyncStatus status) => AuditLog(
    id: _id(m, 'id'),
    recordId: _text(m, 'record_id', max: 80),
    recordType: _text(m, 'record_type', max: 40),
    action: _text(m, 'action', max: 60),
    previousValue: _optText(m, 'previous_value'),
    newValue: _optText(m, 'new_value'),
    createdAt: _date(m, 'created_at'),
    updatedAt: _date(m, 'updated_at'),
    syncStatus: status,
  );

  // ---- validation helpers ----

  static Never _bad(String field, Object? value) =>
      throw BackupFormatException('Invalid value for "$field": $value');

  static String _id(Map<String, dynamic> m, String k) {
    final v = m[k];
    if (v is String && _uuid.hasMatch(v)) return v.toLowerCase();
    _bad(k, v);
  }

  static String _text(Map<String, dynamic> m, String k, {required int max}) {
    final v = m[k];
    if (v is String && v.trim().isNotEmpty && v.length <= max) return v;
    _bad(k, v);
  }

  static String? _optText(Map<String, dynamic> m, String k) {
    final v = m[k];
    if (v == null) return null;
    if (v is String) return v.isEmpty ? null : v;
    _bad(k, v);
  }

  static bool _bool(Map<String, dynamic> m, String k) {
    final v = m[k];
    if (v is bool) return v;
    _bad(k, v);
  }

  static int _int(Map<String, dynamic> m, String k) {
    final v = m[k];
    if (v is int) return v;
    _bad(k, v);
  }

  static int _positive(Map<String, dynamic> m, String k) {
    final v = m[k];
    if (v is int && v > 0) return v;
    _bad(k, v);
  }

  static int? _optPositive(Map<String, dynamic> m, String k) {
    final v = m[k];
    if (v == null) return null;
    if (v is int && v > 0) return v;
    _bad(k, v);
  }

  static int _amount(Map<String, dynamic> m) {
    final v = m['amount'];
    if (v is int && v > 0) return v;
    _bad('amount', v);
  }

  static DateTime _date(Map<String, dynamic> m, String k) {
    final v = m[k];
    if (v is String) {
      final d = DateTime.tryParse(v);
      if (d != null) return d.toLocal();
    }
    _bad(k, v);
  }

  static DateTime? _optDate(Map<String, dynamic> m, String k) =>
      m[k] == null ? null : _date(m, k);

  static T _enum<T extends Enum>(List<T> values, Map<String, dynamic> m, String k) {
    final v = m[k];
    for (final e in values) {
      if (e.name == v) return e;
    }
    _bad(k, v);
  }
}
