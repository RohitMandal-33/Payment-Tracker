import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/backup/sync_registry.dart';
import '../core/notifications/reminder_content.dart';
import '../core/utils/money.dart';
import 'localization/generated/app_localizations.dart';
import 'providers.dart';

/// Keeps background duties in step with the data:
/// * reschedules the evening reminders after any change,
/// * asks for an automatic cloud backup after changes to any backed-up
///   record and when the internet connection returns, and
/// * saves the automatic backup file daily and when the app is left after
///   changes.
class AppCoordinator {
  AppCoordinator(this._ref);

  final Ref _ref;
  StreamSubscription<Object?>? _dbSub;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _reminderDebounce;
  bool _started = false;

  /// Something changed since the automatic backup file was last saved.
  bool _changedSinceFileBackup = false;

  void start() {
    if (_started) return;
    _started = true;
    final db = _ref.read(databaseProvider);
    // Every table that is backed up, sales and cheques included. The sync
    // controller skips the run when nothing is waiting, so its own writes
    // do not start another backup.
    final backedUp = [for (final spec in SyncRegistry(db).specs) spec.table];
    _dbSub = db.tableUpdates(TableUpdateQuery.onAllTables([...backedUp, db.appSettings, db.reminders])).listen((_) {
      _changedSinceFileBackup = true;
      scheduleReminderRefresh();
      _ref.read(syncControllerProvider.notifier).requestAutoSync();
    });
    try {
      _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
        if (results.any((r) => r != ConnectivityResult.none)) {
          _ref.read(syncControllerProvider.notifier).requestAutoSync(delay: const Duration(seconds: 2));
        }
      });
    } catch (e) {
      debugPrint('Connectivity monitoring unavailable: $e');
    }
    scheduleReminderRefresh(delay: const Duration(milliseconds: 300));
    _ref.read(syncControllerProvider.notifier).requestAutoSync(delay: const Duration(seconds: 3));
    // After the first screens have settled.
    Timer(const Duration(seconds: 8), () => unawaited(_ref.read(autoBackupServiceProvider).start()));
  }

  /// Called when the app goes to the background: save the day's work.
  void onPaused() {
    if (!_started || !_changedSinceFileBackup) return;
    _changedSinceFileBackup = false;
    unawaited(_ref.read(autoBackupServiceProvider).saveNow());
  }

  /// Called when the app returns to the foreground (the date may have changed).
  void onResume() {
    if (!_started) return;
    scheduleReminderRefresh();
    _ref.read(syncControllerProvider.notifier).requestAutoSync(delay: const Duration(seconds: 2));
  }

  void scheduleReminderRefresh({Duration delay = const Duration(seconds: 2)}) {
    _reminderDebounce?.cancel();
    _reminderDebounce = Timer(delay, () => unawaited(refreshReminders()));
  }

  Future<void> refreshReminders() async {
    try {
      final settings = await _ref.read(settingsRepositoryProvider).get();
      final l = lookupAppLocalizations(Locale(settings.preferredLanguage));
      String money(int paisa) => Money.format(paisa, symbol: l.currencySymbol);
      await _ref.read(reminderServiceProvider).reschedule(
        settings: settings,
        loadDay: _ref.read(reportsRepositoryProvider).loadReport,
        l: l,
        money: settings.hideAmounts ? (_) => '${l.currencySymbol} ••••' : money,
      );
      final due = await _ref.read(remindersRepositoryProvider).getAll();
      final ledger = await _ref.read(salesRepositoryProvider).loadLedger();
      await _ref
          .read(reminderServiceProvider)
          .rescheduleDue(buildDueReminders(due, ledger, l, settings.hideAmounts ? null : money), l);
    } catch (e) {
      debugPrint('Reminder refresh failed: $e');
    }
  }

  void dispose() {
    _reminderDebounce?.cancel();
    unawaited(_dbSub?.cancel());
    unawaited(_connectivitySub?.cancel());
  }
}

final appCoordinatorProvider = Provider<AppCoordinator>((ref) {
  final coordinator = AppCoordinator(ref);
  ref.onDispose(coordinator.dispose);
  return coordinator;
});
