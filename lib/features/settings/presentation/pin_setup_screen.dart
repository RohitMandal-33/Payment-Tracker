import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/widgets/dialogs.dart';
import 'pin_pad.dart';

enum PinMode { create, change, remove }

/// Create, change or remove the app PIN.
class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key, required this.mode});
  final PinMode mode;

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

enum _Step { verifyCurrent, enterNew, confirmNew }

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  late _Step _step = widget.mode == PinMode.create ? _Step.enterNew : _Step.verifyCurrent;
  String? _first;
  String? _error;
  int _padKey = 0;
  bool _busy = false;

  void _goTo(_Step step, {String? error}) => setState(() {
    _step = step;
    _error = error;
    _padKey++;
  });

  Future<void> _onPin(String pin) async {
    if (_busy) return;
    final l = context.l10n;
    final pins = ref.read(pinServiceProvider);
    switch (_step) {
      case _Step.verifyCurrent:
        _busy = true;
        final ok = await pins.verify(pin);
        _busy = false;
        if (!mounted) return;
        if (!ok) return _goTo(_Step.verifyCurrent, error: l.wrongPin);
        if (widget.mode == PinMode.remove) return _finishRemove();
        _goTo(_Step.enterNew);
      case _Step.enterNew:
        _first = pin;
        _goTo(_Step.confirmNew);
      case _Step.confirmNew:
        if (pin != _first) {
          _first = null;
          return _goTo(_Step.enterNew, error: l.pinMismatch);
        }
        _busy = true;
        await pins.setPin(pin);
        await ref.read(settingsRepositoryProvider).update(const AppSettingsCompanion(pinEnabled: Value(true)));
        _busy = false;
        if (!mounted) return;
        showSnack(context, l.pinSet);
        context.pop();
    }
  }

  Future<void> _finishRemove() async {
    final l = context.l10n;
    await ref.read(pinServiceProvider).clear();
    await ref.read(settingsRepositoryProvider).update(
      const AppSettingsCompanion(pinEnabled: Value(false), biometricEnabled: Value(false)),
    );
    if (!mounted) return;
    showSnack(context, l.pinRemoved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final title = switch (_step) {
      _Step.verifyCurrent => l.currentPin,
      _Step.enterNew => l.createPin,
      _Step.confirmNew => l.confirmPin,
    };
    final appBar = switch (widget.mode) {
      PinMode.create => l.setPin,
      PinMode.change => l.changePin,
      PinMode.remove => l.removePin,
    };
    return Scaffold(
      appBar: AppBar(title: Text(appBar)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: PinPad(key: ValueKey('$_step-$_padKey'), title: title, errorText: _error, onComplete: _onPin),
          ),
        ),
      ),
    );
  }
}
