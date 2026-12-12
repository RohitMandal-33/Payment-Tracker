import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/money.dart';
import 'localization/generated/app_localizations.dart';
import 'providers.dart';

/// Keeps background duties in step with the data:
/// * reschedules the evening reminders after any change, and
/// * asks for an automatic cloud backup after changes and when the
///   internet connection returns.
class AppCoordinator {
  AppCoordinator(this._ref);

  final Ref _ref;
  StreamSubscription<Object?>? _dbSub;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _reminderDebounce;
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;
    final db = _ref.read(databaseProvider);
    _dbSub = db
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            db.people,
            db.payments,
            db.businessExpenses,
            db.expenseCategories,
            db.appSettings,
          ]),
        )
        .listen((_) {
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
      await _ref.read(reminderServiceProvider).reschedule(
        settings: settings,
        loadDay: _ref.read(reportsRepositoryProvider).loadReport,
        l: l,
        money: (paisa) => Money.format(paisa, symbol: l.currencySymbol),
      );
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
