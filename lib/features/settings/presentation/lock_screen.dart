import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_lock.dart';
import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import 'pin_pad.dart';

/// Shown over the whole app when a PIN is set and the app is locked.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  static const maxAttempts = 5;
  static const lockoutSeconds = 30;

  int _padKey = 0;
  int _failures = 0;
  int _lockedFor = 0;
  bool _wrong = false;
  bool _biometricEnabled = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    unawaited(_init());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    final settings = await ref.read(settingsRepositoryProvider).get();
    if (!mounted) return;
    setState(() => _biometricEnabled = settings.biometricEnabled);
    if (settings.biometricEnabled) await _biometric();
  }

  Future<void> _biometric() async {
    final ok = await ref.read(biometricServiceProvider).authenticate(context.l10n.unlockReason);
    if (ok && mounted) ref.read(lockStateProvider.notifier).unlock();
  }

  Future<void> _submit(String pin) async {
    final ok = await ref.read(pinServiceProvider).verify(pin);
    if (!mounted) return;
    if (ok) {
      ref.read(lockStateProvider.notifier).unlock();
      return;
    }
    setState(() {
      _wrong = true;
      _failures++;
      _padKey++;
    });
    if (_failures >= maxAttempts) {
      _failures = 0;
      setState(() => _lockedFor = lockoutSeconds);
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return t.cancel();
        setState(() => _lockedFor--);
        if (_lockedFor <= 0) {
          t.cancel();
          setState(() => _wrong = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locked = _lockedFor > 0;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 56, color: AppColors.seed),
                const SizedBox(height: 12),
                Text(l.appTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 28),
                PinPad(
                  key: ValueKey(_padKey),
                  title: l.enterPin,
                  enabled: !locked,
                  errorText: locked ? context.fmt.digits(l.tooManyAttempts(_lockedFor)) : (_wrong ? l.wrongPin : null),
                  onComplete: _submit,
                  extra: _biometricEnabled
                      ? IconButton(
                          tooltip: l.useFingerprint,
                          iconSize: 34,
                          color: AppColors.seed,
                          onPressed: _biometric,
                          icon: const Icon(Icons.fingerprint),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
                Text(l.forgotPinHint, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
