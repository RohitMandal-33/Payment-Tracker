import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/backup/auto_backup_service.dart';
import '../core/backup/backup_status_repository.dart';
import '../core/backup/cloud_config.dart';
import '../core/backup/cloud_sync_service.dart';
import '../core/backup/local_backup_service.dart';
import '../core/backup/remote_store.dart';
import '../core/backup/sync_controller.dart';
import '../core/database/app_database.dart';
import '../core/exports/export_service.dart';
import '../core/notifications/reminder_service.dart';
import '../core/security/biometric_service.dart';
import '../core/security/pin_service.dart';
import '../core/utils/clock.dart';
import '../core/utils/contact_launcher.dart';
import '../features/expenses/data/expense_categories_repository.dart';
import '../features/expenses/data/expenses_repository.dart';
import '../features/payments/data/payments_repository.dart';
import '../features/people/data/people_repository.dart';
import '../features/reports/data/reports_repository.dart';
import '../features/sales/data/customers_repository.dart';
import '../features/sales/data/products_repository.dart';
import '../features/sales/data/reminders_repository.dart';
import '../features/sales/data/sales_repository.dart';
import '../features/sales/domain/ledger.dart';
import '../features/settings/data/settings_repository.dart';

// ---- Core services (overridden in main.dart and in tests) ----

final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

final reminderServiceProvider = Provider<ReminderService>((ref) => ReminderService());

/// Null when cloud backup is not configured in this build.
final supabaseClientProvider = Provider<SupabaseClient?>((ref) => null);

final clockProvider = Provider<Clock>((ref) => const Clock());

final pinServiceProvider = Provider<PinService>((ref) => PinService(const SecureSecretStore()));

final biometricServiceProvider = Provider<BiometricService>((ref) => BiometricService());

final contactLauncherProvider = Provider<ContactLauncher>((ref) => const ContactLauncher());

final exportServiceProvider = Provider<ExportService>((ref) => const ExportService());

// ---- Repositories ----

final peopleRepositoryProvider = Provider(
  (ref) => PeopleRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

final paymentsRepositoryProvider = Provider(
  (ref) => PaymentsRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

final expensesRepositoryProvider = Provider(
  (ref) => ExpensesRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

final expenseCategoriesRepositoryProvider = Provider(
  (ref) => ExpenseCategoriesRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

final customersRepositoryProvider = Provider(
  (ref) => CustomersRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

final productsRepositoryProvider = Provider(
  (ref) => ProductsRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

final salesRepositoryProvider = Provider(
  (ref) => SalesRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

final remindersRepositoryProvider = Provider(
  (ref) => RemindersRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

/// Reminders by customer or cheque ID.
final remindersProvider = StreamProvider<Map<String, Reminder>>(
  (ref) => ref.watch(remindersRepositoryProvider).watchAll(),
);

/// The whole sales ledger, refreshed whenever anything in it changes.
final ledgerProvider = StreamProvider<LedgerSnapshot>(
  (ref) => ref.watch(salesRepositoryProvider).watchLedger(),
);

final reportsRepositoryProvider = Provider(
  (ref) => ReportsRepository(
    ref.watch(databaseProvider),
    ref.watch(paymentsRepositoryProvider),
    ref.watch(expensesRepositoryProvider),
  ),
);

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final settingsProvider = StreamProvider<AppSettingsData>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

// ---- Backup ----

final localBackupServiceProvider = Provider(
  (ref) => LocalBackupService(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

final autoBackupServiceProvider = Provider((ref) {
  final service = AutoBackupService(ref.watch(localBackupServiceProvider), clock: ref.watch(clockProvider));
  ref.onDispose(service.dispose);
  return service;
});

final backupStatusRepositoryProvider = Provider(
  (ref) => BackupStatusRepository(ref.watch(databaseProvider)),
);

final pendingBackupCountProvider = StreamProvider<int>(
  (ref) => ref.watch(backupStatusRepositoryProvider).watchPendingCount(),
);

final syncMetadataProvider = StreamProvider<SyncMetadataData>(
  (ref) => ref.watch(backupStatusRepositoryProvider).watchMeta(),
);

final cloudAuthProvider = Provider((ref) => CloudAuth(ref.watch(supabaseClientProvider)));

final cloudUserProvider = StreamProvider<User?>((ref) => ref.watch(cloudAuthProvider).watchUser());

final cloudSyncServiceProvider = Provider<CloudSyncService?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) return null;
  return CloudSyncService(
    ref.watch(databaseProvider),
    SupabaseRemoteStore(client),
    clock: ref.watch(clockProvider),
  );
});

final syncControllerProvider = NotifierProvider<SyncController, SyncState>(SyncController.new);
