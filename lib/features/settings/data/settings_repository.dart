import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$AppSettingsTable, AppSettingsData> get _row =>
      _db.select(_db.appSettings)..where((s) => s.id.equals(1));

  Stream<AppSettingsData> watch() => _row.watchSingle();

  Future<AppSettingsData> get() => _row.getSingle();

  Future<void> update(AppSettingsCompanion changes) async {
    await (_db.update(_db.appSettings)..where((s) => s.id.equals(1))).write(changes);
  }

  Future<void> setLanguage(String code) =>
      update(AppSettingsCompanion(preferredLanguage: Value(code)));

  Future<void> setReminder({bool? enabled, int? minutes}) => update(
    AppSettingsCompanion(
      reminderEnabled: enabled == null ? const Value.absent() : Value(enabled),
      reminderMinutes: minutes == null ? const Value.absent() : Value(minutes),
    ),
  );

  Future<void> completeOnboarding() =>
      update(const AppSettingsCompanion(onboardingDone: Value(true)));
}
