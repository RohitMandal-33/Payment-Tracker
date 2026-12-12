import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

/// Whether the app starts locked (decided in main() before the first frame).
final initiallyLockedProvider = Provider<bool>((ref) => false);

/// True while the app is locked behind the PIN screen.
class LockState extends Notifier<bool> {
  DateTime? _pausedAt;

  /// How long the app may stay in the background before it locks again.
  static const gracePeriod = Duration(seconds: 30);

  @override
  bool build() => ref.read(initiallyLockedProvider);

  Future<void> lockIfNeeded() async {
    final settings = await ref.read(settingsRepositoryProvider).get();
    if (settings.pinEnabled && await ref.read(pinServiceProvider).hasPin()) state = true;
  }

  void unlock() => state = false;

  void onPaused() => _pausedAt = DateTime.now();

  Future<void> onResumed() async {
    final paused = _pausedAt;
    _pausedAt = null;
    if (paused != null && DateTime.now().difference(paused) >= gracePeriod) {
      await lockIfNeeded();
    }
  }
}

final lockStateProvider = NotifierProvider<LockState, bool>(LockState.new);

/// Hides the whole app (including its task-switcher preview content) while locked.
class AppLockGate extends ConsumerWidget {
  const AppLockGate({super.key, required this.child, required this.lockScreen});

  final Widget child;
  final Widget lockScreen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locked = ref.watch(lockStateProvider);
    return Stack(
      children: [
        // The app stays mounted underneath so no form state is lost.
        Offstage(offstage: locked, child: TickerMode(enabled: !locked, child: child)),
        if (locked) Positioned.fill(child: lockScreen),
      ],
    );
  }
}
