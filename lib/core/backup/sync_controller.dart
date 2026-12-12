import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'cloud_sync_service.dart';

class SyncState {
  const SyncState({this.running = false, this.lastRunError});
  final bool running;
  final SyncException? lastRunError;
}

/// Runs cloud backups: on demand, automatically after changes (debounced),
/// when the connection returns, and with back-off retries after failures.
class SyncController extends Notifier<SyncState> {
  Timer? _debounce;
  Timer? _retry;
  int _failures = 0;

  static const _retryDelays = [
    Duration(seconds: 30),
    Duration(minutes: 2),
    Duration(minutes: 10),
    Duration(minutes: 30),
  ];

  @override
  SyncState build() {
    ref.onDispose(() {
      _debounce?.cancel();
      _retry?.cancel();
    });
    return const SyncState();
  }

  bool get _canSync {
    final auth = ref.read(cloudAuthProvider);
    return auth.isConfigured && auth.currentUser != null;
  }

  /// Backs up now. Throws [SyncException] on failure.
  Future<SyncReport?> syncNow({bool fullRestore = false}) async {
    final service = ref.read(cloudSyncServiceProvider);
    if (service == null || state.running) return null;
    state = const SyncState(running: true);
    try {
      final report = await service.sync(fullRestore: fullRestore);
      _failures = 0;
      _retry?.cancel();
      state = const SyncState();
      return report;
    } catch (error) {
      final e = SyncException.from(error);
      state = SyncState(lastRunError: e);
      if (e.code != SyncErrorCode.signedOut) _scheduleRetry();
      throw e;
    }
  }

  /// Requests an automatic backup soon, if enabled and anything is pending.
  void requestAutoSync({Duration delay = const Duration(seconds: 5)}) {
    if (!_canSync) return;
    _debounce?.cancel();
    _debounce = Timer(delay, _autoSync);
  }

  Future<void> _autoSync() async {
    final service = ref.read(cloudSyncServiceProvider);
    if (service == null || !_canSync || state.running) return;
    final settings = await ref.read(settingsRepositoryProvider).get();
    if (!settings.autoBackupEnabled) return;
    if (await service.pendingCount() == 0 && _failures == 0) return;
    try {
      await syncNow();
    } on SyncException {
      // Recorded in state and metadata; a retry is scheduled.
    }
  }

  void _scheduleRetry() {
    _failures++;
    _retry?.cancel();
    _retry = Timer(_retryDelays[min(_failures - 1, _retryDelays.length - 1)], _autoSync);
  }
}
