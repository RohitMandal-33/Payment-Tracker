import 'package:flutter/material.dart';

import '../../app/localization/l10n.dart';
import '../../app/theme/ledger_style.dart';
import '../../app/theme/ledger_tokens.dart';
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
  bool operator ==(Object other) => other is DateSelection && other.preset == preset && other.custom == custom;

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

/// One line of filter pills. While nothing is chosen the pills shrink a little
/// if they must, so none is cut off at the edge; once a filter is chosen the
/// line scrolls sideways instead. [onClear], when given, adds a small round button
/// that clears every filter.
class FilterBar extends StatelessWidget {
  const FilterBar({super.key, required this.children, this.onClear, this.fit = false});

  final List<Widget> children;
  final VoidCallback? onClear;

  /// Shrink the pills to the width of the screen. For short, unchosen labels.
  final bool fit;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: fit
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: _line(context)),
          )
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _line(context),
          ),
  );

  Widget _line(BuildContext context) => SizedBox(
    // A fixed line height, so nothing shifts when a filter is chosen.
    height: _pillHeight,
    child: Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(width: 6), children[i]],
        if (onClear != null) ...[
          const SizedBox(width: 4),
          IconButton(
            key: const ValueKey('clear-filters'),
            tooltip: context.l10n.clearFilters,
            onPressed: onClear,
            style: IconButton.styleFrom(
              minimumSize: const Size(_pillHeight, _pillHeight),
              fixedSize: const Size(_pillHeight, _pillHeight),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.filter_alt_off_outlined, size: 20),
          ),
        ],
      ],
    ),
  );
}

const double _pillHeight = 40;

/// The unchosen pill's solid tone: a little darker than the page.
const _pillTone = Color(0xFFD9DCDA);

/// A solid rounded pill that opens a choice: a menu or a picker. It shows
/// ▾ while nothing is chosen, and × to clear once something is. Chosen
/// pills turn deep teal with white text.
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
    this.icon,
    this.onClear,
    this.semanticsLabel,
  });

  /// Empty shows the icon alone; then [semanticsLabel] names the pill.
  final String label;
  final String? semanticsLabel;
  final IconData? icon;
  final bool active;

  /// Receives the pill's own context, so a menu can open beneath it.
  final void Function(BuildContext anchor) onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = active ? Colors.white : LedgerTokens.ledgerInk;
    final secondary = active ? Colors.white : LedgerStyle.of(context).secondaryText;
    final clearable = active && onClear != null;
    final iconOnly = label.isEmpty;
    return Semantics(
      button: true,
      selected: active,
      label: semanticsLabel,
      child: Material(
        color: active ? LedgerTokens.forestGreen : _pillTone,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: Builder(
          builder: (anchor) => InkWell(
            onTap: () => onTap(anchor),
            child: SizedBox(
              height: _pillHeight,
              child: Padding(
                padding: EdgeInsetsDirectional.only(start: icon == null ? 12 : 10, end: clearable ? 2 : 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: iconOnly ? 20 : 17, color: secondary),
                      if (!iconOnly) const SizedBox(width: 6),
                    ],
                    if (!iconOnly)
                      Text(
                        label,
                        maxLines: 1,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: ink,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                    const SizedBox(width: 2),
                    if (clearable)
                      IconButton(
                        tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                        style: IconButton.styleFrom(
                          minimumSize: const Size(32, 32),
                          fixedSize: const Size(32, 32),
                          padding: EdgeInsets.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        iconSize: 18,
                        color: ink,
                        onPressed: onClear,
                        icon: const Icon(Icons.close_rounded),
                      )
                    else
                      Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: secondary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One choice in a pill's menu.
class PillOption<T> {
  const PillOption(this.value, this.label, {this.icon, this.key});

  final T value;
  final String label;
  final IconData? icon;
  final Key? key;
}

/// Opens a menu of [options] just below [anchor]; the current choice
/// carries a tick. Returns the chosen option, or null if dismissed.
Future<PillOption<T>?> showPillMenu<T>(BuildContext anchor, List<PillOption<T>> options, {required T current}) {
  final box = anchor.findRenderObject()! as RenderBox;
  final overlay = Overlay.of(anchor).context.findRenderObject()! as RenderBox;
  final topLeft = box.localToGlobal(Offset.zero, ancestor: overlay);
  final position = RelativeRect.fromRect(
    Rect.fromLTWH(topLeft.dx, topLeft.dy + box.size.height + 4, box.size.width, 0),
    Offset.zero & overlay.size,
  );
  return showMenu<PillOption<T>>(
    context: anchor,
    position: position,
    items: [
      for (final o in options)
        PopupMenuItem<PillOption<T>>(
          key: o.key,
          value: o,
          child: Row(
            children: [
              if (o.icon != null) ...[Icon(o.icon, size: 20), const SizedBox(width: 12)],
              Expanded(
                child: Text(o.label, style: o.value == current ? const TextStyle(fontWeight: FontWeight.w700) : null),
              ),
              if (o.value == current) ...[
                const SizedBox(width: 12),
                const Icon(Icons.check_rounded, size: 20, color: LedgerTokens.forestGreen),
              ],
            ],
          ),
        ),
    ],
  );
}

/// A pill with a menu of [items]. Its first entry, [allLabel], clears the
/// choice; the pill reads [placeholder] while nothing is chosen.
class DropdownPill<T extends Object> extends StatelessWidget {
  const DropdownPill({
    super.key,
    required this.placeholder,
    required this.allLabel,
    required this.items,
    required this.value,
    required this.onChanged,
    this.icon,
    this.itemIcon,
  });

  final String placeholder;
  final String allLabel;
  final Map<T, String> items;
  final T? value;
  final ValueChanged<T?> onChanged;
  final IconData? icon;
  final IconData Function(T)? itemIcon;

  @override
  Widget build(BuildContext context) => FilterPill(
    label: value == null ? placeholder : items[value] ?? placeholder,
    icon: icon,
    active: value != null,
    onClear: () => onChanged(null),
    onTap: (anchor) async {
      final picked = await showPillMenu<T?>(anchor, [
        PillOption<T?>(null, allLabel),
        for (final e in items.entries) PillOption<T?>(e.key, e.value, icon: itemIcon?.call(e.key)),
      ], current: value);
      if (picked != null) onChanged(picked.value);
    },
  );
}

/// The date filter as one pill: a calendar ▾ that opens Today, Yesterday,
/// this week or month, and custom dates.
class DateFilterPill extends StatelessWidget {
  const DateFilterPill({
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
    final custom = value.preset == DatePreset.custom && value.custom != null;
    return FilterPill(
      key: const ValueKey('date-filter'),
      icon: Icons.calendar_month_outlined,
      // "All time" needs no words: the calendar alone, until a date is chosen.
      label: value.preset == DatePreset.all ? '' : (custom ? f.range(value.custom!) : presetLabel(value.preset, l)),
      semanticsLabel: value.preset == DatePreset.all ? presetLabel(DatePreset.all, l) : null,
      active: value.preset != DatePreset.all,
      onClear: () => onChanged(const DateSelection.all()),
      onTap: (anchor) async {
        final picked = await showPillMenu<DatePreset>(anchor, [
          for (final p in presets)
            PillOption(
              p,
              presetLabel(p, l),
              key: ValueKey('date-${p.name}'),
              icon: p == DatePreset.custom ? Icons.date_range_outlined : null,
            ),
        ], current: value.preset);
        if (picked == null || !anchor.mounted) return;
        if (picked.value == DatePreset.custom) {
          final range = await pickCustomRange(anchor, initial: value.custom);
          if (range != null) onChanged(DateSelection(DatePreset.custom, range));
        } else {
          onChanged(DateSelection(picked.value));
        }
      },
    );
  }
}

/// A line holding only the date pill.
class DatePresetChips extends StatelessWidget {
  const DatePresetChips({super.key, required this.value, required this.onChanged, this.presets});

  final DateSelection value;
  final ValueChanged<DateSelection> onChanged;
  final List<DatePreset>? presets;

  @override
  Widget build(BuildContext context) => FilterBar(
    children: [
      presets == null
          ? DateFilterPill(value: value, onChanged: onChanged)
          : DateFilterPill(value: value, onChanged: onChanged, presets: presets!),
    ],
  );
}
