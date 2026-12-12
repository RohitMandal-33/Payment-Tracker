import '../../shared/models/enums.dart';
import '../database/app_database.dart';

/// Table names used in backup files and in the cloud database.
class SyncTables {
  SyncTables._();
  static const people = 'people';
  static const categories = 'expense_categories';
  static const payments = 'payments';
  static const expenses = 'business_expenses';

  /// Parents before children so references always resolve.
  static const ordered = [people, categories, payments, expenses];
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
