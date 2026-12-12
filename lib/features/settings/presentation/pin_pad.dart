import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';

/// A 4-digit PIN entry pad with large buttons. Calls [onComplete] once four
/// digits have been entered. Give it a new [key] to reset it.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.onComplete,
    this.errorText,
    this.enabled = true,
    this.extra,
  });

  final String title;
  final ValueChanged<String> onComplete;
  final String? errorText;
  final bool enabled;

  /// Optional widget shown in the bottom-left key slot (e.g. fingerprint).
  final Widget? extra;

  static const length = 4;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _digits = '';

  void _add(String d) {
    if (!widget.enabled || _digits.length >= PinPad.length) return;
    HapticFeedback.selectionClick();
    setState(() => _digits += d);
    if (_digits.length == PinPad.length) {
      final pin = _digits;
      widget.onComplete(pin);
    }
  }

  void _back() {
    if (_digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < PinPad.length; i++)
              Container(
                width: 20,
                height: 20,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _digits.length ? AppColors.seed : Colors.transparent,
                  border: Border.all(color: widget.errorText != null ? AppColors.danger : AppColors.seed, width: 2),
                ),
              ),
          ],
        ),
        SizedBox(
          height: 36,
          child: Center(
            child: widget.errorText == null
                ? null
                : Text(widget.errorText!, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 8),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [for (final d in row) _key(d)],
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: 88, height: 72, child: Center(child: widget.extra)),
              _key('0'),
              SizedBox(
                width: 88,
                height: 72,
                child: IconButton(
                  key: const ValueKey('pin-backspace'),
                  iconSize: 28,
                  onPressed: widget.enabled ? _back : null,
                  icon: const Icon(Icons.backspace_outlined),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _key(String d) => SizedBox(
    width: 88,
    height: 72,
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(side: BorderSide(color: AppColors.border, width: 1.4)),
        child: InkWell(
          key: ValueKey('pin-$d'),
          customBorder: const CircleBorder(),
          onTap: widget.enabled ? () => _add(d) : null,
          child: Center(child: Text(d, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600))),
        ),
      ),
    ),
  );
}
