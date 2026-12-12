import 'package:drift/drift.dart';

import '../../shared/models/enums.dart';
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
