import 'package:flutter/material.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/ledger_tokens.dart';
import 'sales_widgets.dart';

/// Lets the owner choose a unit from big buttons, or type a custom one.
/// Returns the unit, or null if dismissed. Units are never converted.
Future<String?> pickUnit(BuildContext context, {required String current, required List<String> units}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: _UnitSheet(current: current, units: units),
    ),
  );
}

class _UnitSheet extends StatefulWidget {
  const _UnitSheet({required this.current, required this.units});
  final String current;
  final List<String> units;

  @override
  State<_UnitSheet> createState() => _UnitSheetState();
}

class _UnitSheetState extends State<_UnitSheet> {
  final _custom = TextEditingController();

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  void _useCustom() {
    final text = _custom.text.trim();
    if (text.isNotEmpty) Navigator.of(context).pop(text.length > 40 ? text.substring(0, 40) : text);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.chooseUnit, style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final u in widget.units)
                ChoiceChip(
                  key: ValueKey('unit-$u'),
                  label: Text(unitLabel(u, l)),
                  selected: u.toLowerCase() == widget.current.toLowerCase(),
                  onSelected: (_) => Navigator.of(context).pop(u),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(l.otherUnit, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('custom-unit'),
                  controller: _custom,
                  maxLength: 40,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _useCustom(),
                  decoration: InputDecoration(hintText: l.otherUnitHint, counterText: ''),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton(onPressed: _useCustom, child: Text(l.useUnit)),
            ],
          ),
          const SizedBox(height: 8),
          Text(l.noUnitConversion, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

/// A tappable box showing the chosen unit.
class UnitSelector extends StatelessWidget {
  const UnitSelector({super.key, required this.unit, required this.onTap});

  final String unit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InkWell(
      borderRadius: AppRadius.controlAll,
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: l.unit, suffixIcon: const Icon(Icons.arrow_drop_down)),
        child: Text(unitLabel(unit, l), style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}
