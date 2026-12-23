import 'package:drift/drift.dart';

import '../../shared/models/enums.dart';
import '../format/numerals.dart';
import 'converters.dart';

/// People the business pays: drivers, labourers, clients and employees.
@DataClassName('Person')
@TableIndex(name: 'idx_people_category', columns: {#category})
@TableIndex(name: 'idx_people_name', columns: {#name})
@TableIndex(name: 'idx_people_sync', columns: {#syncStatus})
class People extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get category => textEnum<PersonCategory>()();
  TextColumn get phone => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer().map(const EpochMsConverter())();
  IntColumn get updatedAt => integer().map(const EpochMsConverter())();

  /// Set when the owner deletes the person. The row is kept so history can be
  /// restored and so the deletion reaches the cloud backup.
  IntColumn get deletedAt => integer().map(const EpochMsConverter()).nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Money paid to a person. Amount is in paisa (NPR × 100).
@DataClassName('Payment')
@TableIndex(name: 'idx_payments_person', columns: {#personId})
@TableIndex(name: 'idx_payments_date', columns: {#paymentDate})
@TableIndex(name: 'idx_payments_type', columns: {#paymentType})
@TableIndex(name: 'idx_payments_person_date', columns: {#personId, #paymentDate})
@TableIndex(name: 'idx_payments_sync', columns: {#syncStatus})
class Payments extends Table {
  TextColumn get id => text()();
  TextColumn get personId => text().references(People, #id)();
  // ignore: recursive_getters
  IntColumn get amount => integer().check(amount.isBiggerThanValue(0))();
  TextColumn get paymentType => textEnum<PaymentType>()();
  TextColumn get purpose => text().withLength(min: 1, max: 200)();
  TextColumn get remarks => text().nullable()();

  /// Goods this payment is for, all optional. For a normal payment this is
  /// what was bought; for an advance it is what was promised and at what
  /// rate. Quantity is in thousandths, the rate in paisa per [goodsUnit].
  TextColumn get goodsName => text().nullable().withLength(min: 1, max: 80)();
  IntColumn get goodsQuantityMilli => integer().nullable()();
  TextColumn get goodsUnit => text().nullable().withLength(min: 1, max: 40)();
  IntColumn get goodsRate => integer().nullable()();
  IntColumn get paymentDate => integer().map(const EpochMsConverter())();
  IntColumn get createdAt => integer().map(const EpochMsConverter())();
  IntColumn get updatedAt => integer().map(const EpochMsConverter())();

  /// A deleted (voided) payment is excluded from every total.
  IntColumn get deletedAt => integer().map(const EpochMsConverter()).nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Default and custom categories for business expenses.
@DataClassName('ExpenseCategory')
@TableIndex(name: 'idx_expense_categories_sync', columns: {#syncStatus})
class ExpenseCategories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// Set for built-in categories so they can be shown in the owner's
  /// language. Cleared when the owner renames the category.
  TextColumn get systemKey => text().nullable()();
  TextColumn get iconKey => text().withDefault(const Constant('other'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(100))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer().map(const EpochMsConverter())();
  IntColumn get updatedAt => integer().map(const EpochMsConverter())();
  IntColumn get deletedAt => integer().map(const EpochMsConverter()).nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Business purchases that are not paid to a person: fuel, sacks, food...
@DataClassName('BusinessExpense')
@TableIndex(name: 'idx_expenses_category', columns: {#categoryId})
@TableIndex(name: 'idx_expenses_date', columns: {#expenseDate})
@TableIndex(name: 'idx_expenses_vendor', columns: {#vendorName})
@TableIndex(name: 'idx_expenses_sync', columns: {#syncStatus})
class BusinessExpenses extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text().references(ExpenseCategories, #id)();
  // ignore: recursive_getters
  IntColumn get amount => integer().check(amount.isBiggerThanValue(0))();
  TextColumn get description => text().withLength(min: 1, max: 200)();
  TextColumn get remarks => text().nullable()();
  TextColumn get vendorName => text().nullable()();
  IntColumn get expenseDate => integer().map(const EpochMsConverter())();
  IntColumn get createdAt => integer().map(const EpochMsConverter())();
  IntColumn get updatedAt => integer().map(const EpochMsConverter())();
  IntColumn get deletedAt => integer().map(const EpochMsConverter()).nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// People and businesses that buy products. Kept apart from [People] (the
/// people the business pays) so sales never mix with outgoing payments.
@DataClassName('Customer')
@TableIndex(name: 'idx_customers_name', columns: {#name})
@TableIndex(name: 'idx_customers_sync', columns: {#syncStatus})
class Customers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get contactPerson => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer().map(const EpochMsConverter())();
  IntColumn get updatedAt => integer().map(const EpochMsConverter())();
  IntColumn get deletedAt => integer().map(const EpochMsConverter()).nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Products the business sells (Paddy, Maize, ...). Never deleted, only
/// archived, because old sales refer to them.
@DataClassName('Product')
@TableIndex(name: 'idx_products_name', columns: {#name})
@TableIndex(name: 'idx_products_sync', columns: {#syncStatus})
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();

  /// Unit suggested when this product is picked. Never converted.
  TextColumn get defaultUnit => text().withDefault(const Constant('KG'))();

  /// Set for built-in products so they show in the owner's language until
  /// renamed.
  TextColumn get systemKey => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer().map(const EpochMsConverter())();
  IntColumn get updatedAt => integer().map(const EpochMsConverter())();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A sale to a customer. The total is the sum of its (live) items, in paisa.
@DataClassName('Sale')
@TableIndex(name: 'idx_sales_customer', columns: {#customerId})
@TableIndex(name: 'idx_sales_date', columns: {#saleDate})
@TableIndex(name: 'idx_sales_sync', columns: {#syncStatus})
class Sales extends Table {
  TextColumn get id => text()();
  TextColumn get customerId => text().references(Customers, #id)();
  IntColumn get saleDate => integer().map(const EpochMsConverter())();
  IntColumn get totalAmount => integer()();
  TextColumn get remarks => text().nullable()();
  IntColumn get createdAt => integer().map(const EpochMsConverter())();
  IntColumn get updatedAt => integer().map(const EpochMsConverter())();
  IntColumn get deletedAt => integer().map(const EpochMsConverter()).nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One product line of a sale. Name, unit and rate are snapshots, so later
/// changes to the product never alter history.
@DataClassName('SaleItem')
@TableIndex(name: 'idx_sale_items_sale', columns: {#saleId})
@TableIndex(name: 'idx_sale_items_product', columns: {#productId})
@TableIndex(name: 'idx_sale_items_sync', columns: {#syncStatus})
class SaleItems extends Table {
  TextColumn get id => text()();
  TextColumn get saleId => text().references(Sales, #id)();
  TextColumn get productId => text().references(Products, #id)();
  TextColumn get productNameSnapshot => text()();

  /// Quantity in thousandths of the unit (2.5 KG = 2500) so no rounding error
  /// can creep in.
  IntColumn get quantityMilli => integer()();
  TextColumn get unit => text()();

  /// Price of one unit in paisa.
  IntColumn get ratePerUnit => integer()();
  IntColumn get lineTotal => integer()();
  IntColumn get createdAt => integer().map(const EpochMsConverter())();
  IntColumn get updatedAt => integer().map(const EpochMsConverter())();
  IntColumn get deletedAt => integer().map(const EpochMsConverter()).nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Money received from a customer. A cheque payment has a [Cheques] row and
/// only counts once that cheque is cleared.
@DataClassName('IncomingPayment')
@TableIndex(name: 'idx_incoming_customer', columns: {#customerId})
@TableIndex(name: 'idx_incoming_date', columns: {#paymentDate})
@TableIndex(name: 'idx_incoming_sync', columns: {#syncStatus})
class IncomingPayments extends Table {
  TextColumn get id => text()();
  TextColumn get customerId => text().references(Customers, #id)();
  TextColumn get method => textEnum<IncomingMethod>()();
  // ignore: recursive_getters
  IntColumn get amount => integer().check(amount.isBiggerThanValue(0))();
  IntColumn get paymentDate => integer().map(const EpochMsConverter())();
  TextColumn get remarks => text().nullable()();
  IntColumn get createdAt => integer().map(const EpochMsConverter())();
  IntColumn get updatedAt => integer().map(const EpochMsConverter())();
  IntColumn get deletedAt => integer().map(const EpochMsConverter()).nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// How much of an incoming payment settles which sale.
@DataClassName('PaymentAllocation')
@TableIndex(name: 'idx_alloc_payment', columns: {#incomingPaymentId})
@TableIndex(name: 'idx_alloc_sale', columns: {#saleId})
@TableIndex(name: 'idx_alloc_sync', columns: {#syncStatus})
class PaymentAllocations extends Table {
  TextColumn get id => text()();
  TextColumn get incomingPaymentId => text().references(IncomingPayments, #id)();
  TextColumn get saleId => text().references(Sales, #id)();
  // ignore: recursive_getters
  IntColumn get allocatedAmount => integer().check(allocatedAmount.isBiggerThanValue(0))();
  IntColumn get createdAt => integer().map(const EpochMsConverter())();
  IntColumn get updatedAt => integer().map(const EpochMsConverter())();
  IntColumn get deletedAt => integer().map(const EpochMsConverter()).nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Cheque details of a cheque-method incoming payment.
@DataClassName('Cheque')
@TableIndex(name: 'idx_cheques_payment', columns: {#incomingPaymentId})
@TableIndex(name: 'idx_cheques_number', columns: {#chequeNumber})
@TableIndex(name: 'idx_cheques_status', columns: {#status})
@TableIndex(name: 'idx_cheques_date', columns: {#chequeDate})
@TableIndex(name: 'idx_cheques_sync', columns: {#syncStatus})
class Cheques extends Table {
  TextColumn get id => text()();
  TextColumn get incomingPaymentId => text().references(IncomingPayments, #id)();
  TextColumn get chequeNumber => text().withLength(min: 1, max: 40)();
  TextColumn get bankName => text().withLength(min: 1, max: 80)();
  // ignore: recursive_getters
  IntColumn get chequeAmount => integer().check(chequeAmount.isBiggerThanValue(0))();
  IntColumn get receivedDate => integer().map(const EpochMsConverter())();

  /// The date written on the cheque.
  IntColumn get chequeDate => integer().map(const EpochMsConverter())();
  IntColumn get depositDate => integer().map(const EpochMsConverter()).nullable()();
  IntColumn get clearanceDate => integer().map(const EpochMsConverter()).nullable()();
  TextColumn get status => textEnum<ChequeStatus>()();

  /// What the bank actually paid; set when the owner confirms payment.
  IntColumn get confirmedAmount => integer().nullable()();
  TextColumn get remarks => text().nullable()();

  /// Photo of the cheque. Stays on this phone only (not backed up).
  TextColumn get imagePath => text().nullable()();
  IntColumn get createdAt => integer().map(const EpochMsConverter())();
  IntColumn get updatedAt => integer().map(const EpochMsConverter())();
  IntColumn get deletedAt => integer().map(const EpochMsConverter()).nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Append-only trail of important financial changes.
@DataClassName('AuditLog')
@TableIndex(name: 'idx_audit_record', columns: {#recordId})
@TableIndex(name: 'idx_audit_sync', columns: {#syncStatus})
class AuditLogs extends Table {
  TextColumn get id => text()();
  TextColumn get recordId => text()();
  TextColumn get recordType => text()();
  TextColumn get action => text()();
  TextColumn get previousValue => text().nullable()();
  TextColumn get newValue => text().nullable()();
  IntColumn get createdAt => integer().map(const EpochMsConverter())();

  /// Equal to [createdAt]; present so every synced table has one.
  IntColumn get updatedAt => integer().map(const EpochMsConverter())();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A reminder the owner set on a customer who owes money or on a cheque.
/// It is an alarm on this phone, so it is not part of backups or the cloud.
@DataClassName('Reminder')
class Reminders extends Table {
  /// The customer's or the cheque's ID.
  TextColumn get recordId => text()();
  TextColumn get kind => textEnum<ReminderKind>()();

  /// The day to be reminded on.
  IntColumn get remindOn => integer().map(const EpochMsConverter())();
  IntColumn get createdAt => integer().map(const EpochMsConverter())();

  @override
  Set<Column<Object>> get primaryKey => {recordId};
}

/// Single-row table (id = 1) with the owner's preferences.
@DataClassName('AppSettingsData')
class AppSettings extends Table {
  IntColumn get id => integer()();
  BoolColumn get reminderEnabled => boolean().withDefault(const Constant(true))();

  /// Minutes after midnight. Default 20:00.
  IntColumn get reminderMinutes => integer().withDefault(const Constant(20 * 60))();
  TextColumn get preferredLanguage => text().withDefault(const Constant('en'))();
  TextColumn get currency => text().withDefault(const Constant('NPR'))();
  BoolColumn get pinEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get biometricEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get autoBackupEnabled => boolean().withDefault(const Constant(true))();
  BoolColumn get onboardingDone => boolean().withDefault(const Constant(false))();

  /// Digits for amounts and dates. Existing installs keep international
  /// digits, which is what they showed before this setting existed.
  TextColumn get numeralSystem =>
      textEnum<NumeralSystem>().withDefault(const Constant('international'))();

  /// The calendar dates are shown in first. Bikram Sambat by default.
  TextColumn get calendarSystem => textEnum<CalendarSystem>().withDefault(const Constant('bs'))();

  /// High-contrast "sun mode" for outdoor use.
  BoolColumn get sunMode => boolean().withDefault(const Constant(false))();

  /// Dots instead of amounts, for when someone else can see the screen.
  BoolColumn get hideAmounts => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Single-row table (id = 1) describing the state of the cloud backup.
@DataClassName('SyncMetadataData')
class SyncMetadata extends Table {
  IntColumn get id => integer()();
  IntColumn get lastSuccessfulBackupAt =>
      integer().map(const EpochMsConverter()).nullable()();
  IntColumn get lastAttemptAt => integer().map(const EpochMsConverter()).nullable()();
  TextColumn get lastError => text().nullable()();

  /// The cloud account the local data was last synced with.
  TextColumn get cloudUserId => text().nullable()();

  /// JSON map of table name → highest server sequence already pulled.
  TextColumn get pullCursors => text().withDefault(const Constant('{}'))();
  IntColumn get lastLocalExportAt => integer().map(const EpochMsConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
