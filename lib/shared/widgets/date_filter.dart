import 'package:flutter/material.dart';

import '../../app/localization/l10n.dart';
import '../../core/utils/date_ranges.dart';
import '../../core/utils/formatters.dart';

/// The owner's current date filter: a preset, or custom dates.
class DateSelection {
  const DateSelection(this.preset, [this.custom]);
  const DateSelection.all() : this(DatePreset.all);

  final DatePreset preset;
  final DateRange? custom;

  /// "This month" is a Bikram Sambat month when [calendar] is BS.
  DateRange? resolve(DateTime now, [CalendarSystem calendar = CalendarSystem.ad]) =>
      rangeForPreset(preset, now, custom: custom, calendar: calendar);

  @override
  bool operator ==(Object other) =>
      other is DateSelection && other.preset == preset && other.custom == custom;

  @override
  int get hashCode => Object.hash(preset, custom);
}

String presetLabel(DatePreset p, AppLocalizations l) => switch (p) {
  DatePreset.all => l.filterAllTime,
  DatePreset.today => l.filterToday,
  DatePreset.yesterday => l.filterYesterday,
  DatePreset.last7Days => l.filterLast7,
  DatePreset.thisWeek => l.filterThisWeek,
  DatePreset.thisMonth => l.filterThisMonth,
  DatePreset.custom => l.filterCustom,
};

/// Opens the system date-range picker.
Future<DateRange?> pickCustomRange(BuildContext context, {DateRange? initial}) async {
  final now = DateTime.now();
  final picked = await showDateRangePicker(
    context: context,
    firstDate: DateTime(2000),
    lastDate: DateTime(now.year + 1, 12, 31),
    initialDateRange: initial == null ? null : DateTimeRange(start: initial.start, end: initial.lastDay),
    helpText: context.l10n.filterCustom,
    saveText: context.l10n.save,
  );
  if (picked == null) return null;
  return DateRange.days(picked.start, picked.end);
}

/// A scrolling row of date presets with a "Custom dates" option.
class DatePresetChips extends StatelessWidget {
  const DatePresetChips({
    super.key,
    required this.value,
    required this.onChanged,
    this.presets = const [
      DatePreset.all,
      DatePreset.today,
      DatePreset.yesterday,
      DatePreset.last7Days,
      DatePreset.thisMonth,
      DatePreset.custom,
    ],
  });

  final DateSelection value;
  final ValueChanged<DateSelection> onChanged;
  final List<DatePreset> presets;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final p in presets) ...[
            ChoiceChip(
              key: ValueKey('date-${p.name}'),
              avatar: p == DatePreset.custom ? const Icon(Icons.date_range, size: 18) : null,
              label: Text(
                p == DatePreset.custom && value.preset == DatePreset.custom && value.custom != null
                    ? f.range(value.custom!)
                    : presetLabel(p, l),
              ),
              selected: value.preset == p,
              onSelected: (_) async {
                if (p == DatePreset.custom) {
                  final range = await pickCustomRange(context, initial: value.custom);
                  if (range != null) onChanged(DateSelection(DatePreset.custom, range));
                } else {
                  onChanged(DateSelection(p));
                }
              },
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
