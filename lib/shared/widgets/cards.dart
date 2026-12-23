import 'package:flutter/material.dart';

import '../../app/localization/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/ledger_tokens.dart';
import '../../core/database/app_database.dart';
import '../../core/utils/date_ranges.dart';
import '../../core/utils/formatters.dart';
import '../../features/expenses/domain/expense_models.dart';
import '../../features/people/domain/person_models.dart';
import '../../features/payments/domain/payment_models.dart';
import '../../features/sales/domain/sales_models.dart' show Qty;
import '../models/enums.dart';
import 'common.dart';
import 'date_filter.dart';
import 'ledger.dart';
import '../../core/utils/ref_code.dart';

IconData expenseIcon(String key) => switch (key) {
  'fuel' => Icons.local_gas_station_rounded,
  'packaging' => Icons.inventory_2_outlined,
  'food' => Icons.restaurant_rounded,
  'transport' => Icons.local_shipping_outlined,
  'vehicle' => Icons.build_outlined,
  'materials' => Icons.handyman_outlined,
  'shopping' => Icons.shopping_bag_outlined,
  'bills' => Icons.receipt_long_outlined,
  'rent' => Icons.home_work_outlined,
  _ => Icons.category_outlined,
};

const expenseIconKeys = [
  'fuel',
  'packaging',
  'food',
  'transport',
  'vehicle',
  'materials',
  'shopping',
  'bills',
  'rent',
  'other',
];

IconData personCategoryIcon(PersonCategory c) => switch (c) {
  PersonCategory.driver => Icons.local_shipping_outlined,
  PersonCategory.labour => Icons.engineering_outlined,
  PersonCategory.client => Icons.handshake_outlined,
  PersonCategory.employee => Icons.badge_outlined,
};

/// Text and background colours for each person type, so Driver, Labour,
/// Client and Employee can be told apart at a glance. Each pair keeps the
/// text at a contrast of at least 4.5:1.
(Color ink, Color wash) personCategoryColors(PersonCategory c) => switch (c) {
  PersonCategory.driver => (const Color(0xFF0B57D0), const Color(0xFFD3E3FD)), // blue
  PersonCategory.labour => (const Color(0xFF7A4100), const Color(0xFFFCE8C8)), // amber
  PersonCategory.client => (const Color(0xFF0D652D), const Color(0xFFC4EED0)), // green
  PersonCategory.employee => (const Color(0xFF7B1FA2), const Color(0xFFF0E1F7)), // purple
};

/// Driver, Labour, Client or Employee: an icon and a word in that type's colour.
class CategoryPill extends StatelessWidget {
  const CategoryPill(this.category, {super.key});
  final PersonCategory category;

  @override
  Widget build(BuildContext context) {
    final (ink, wash) = personCategoryColors(category);
    return StatusChip(label: category.label(context.l10n), ink: ink, wash: wash, icon: personCategoryIcon(category));
  }
}

/// Advance (gold: money given ahead) or Normal (neutral).
class TypePill extends StatelessWidget {
  const TypePill(this.type, {super.key});
  final PaymentType type;

  @override
  Widget build(BuildContext context) {
    final label = type.label(context.l10n);
    return type == PaymentType.advance
        ? StatusChip.pending(label, icon: Icons.schedule_rounded)
        : StatusChip.neutral(label);
  }
}

/// One payment to a person: a ruled row with a terracotta marker and a
/// "−" amount, because it is money going out.
class PaymentCard extends StatelessWidget {
  const PaymentCard({super.key, required this.row, required this.onTap, this.showPerson = true, this.showDate = false});

  final PaymentWithPerson row;
  final VoidCallback onTap;

  /// Hide the person line on that person's own ledger.
  final bool showPerson;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final f = context.fmt;
    final theme = Theme.of(context);
    final p = row.payment;
    final when = showDate ? f.dateTime(p.paymentDate) : f.time(p.paymentDate);
    return LedgerRow(
      marker: MoneyDirection.outgoing.marker,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showPerson) ...[InitialAvatar(name: row.person.name, size: 40), const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Only the name and purpose share the line with the amount;
                // everything below uses the full width.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (showPerson)
                            Text(
                              row.person.name,
                              style: theme.textTheme.titleMedium,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          Text(
                            p.purpose,
                            style: theme.textTheme.bodyMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AmountText(p.amount, direction: MoneyDirection.outgoing, signed: true, showIcon: true),
                  ],
                ),
                if (p.hasGoods)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '${p.paymentType == PaymentType.advance ? '${context.l10n.goodsPromisedShort}: ' : ''}'
                      '${p.goodsName == null ? '' : '${p.goodsName} '}'
                      '${f.digits(Qty.format(p.goodsQuantityMilli!))} ${p.goodsUnit} × ${f.money(p.goodsRate!)}',
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (p.remarks != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      p.remarks!,
                      style: theme.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                const SizedBox(height: 6),
                // Only an advance earns a chip; the category and time are a
                // quiet line, so the row reads at a glance.
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (p.paymentType == PaymentType.advance) TypePill(p.paymentType),
                    Text(
                      [if (showPerson) row.person.category.label(context.l10n), when].join(' · '),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One business expense: money going out, so terracotta and "−".
class ExpenseCard extends StatelessWidget {
  const ExpenseCard({super.key, required this.row, required this.onTap, this.showDate = false});

  final ExpenseWithCategory row;
  final VoidCallback onTap;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final f = context.fmt;
    final theme = Theme.of(context);
    final e = row.expense;
    return LedgerRow(
      marker: MoneyDirection.outgoing.marker,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.softCream,
            child: Icon(expenseIcon(row.category.iconKey), color: AppColors.text, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.description,
                            style: theme.textTheme.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(expenseCategoryName(row.category, context.l10n), style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AmountText(e.amount, direction: MoneyDirection.outgoing, signed: true, showIcon: true),
                  ],
                ),
                if (e.vendorName != null)
                  Text(e.vendorName!, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(showDate ? f.dateTime(e.expenseDate) : f.time(e.expenseDate), style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PersonCard extends StatelessWidget {
  const PersonCard({super.key, required this.stats, required this.onTap, this.onQuickPay});

  final PersonWithStats stats;
  final VoidCallback onTap;
  final VoidCallback? onQuickPay;

  @override
  Widget build(BuildContext context) {
    final f = context.fmt;
    final l = context.l10n;
    final theme = Theme.of(context);
    final person = stats.person;
    return LedgerRow(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      child: Row(
        children: [
          InitialAvatar(name: person.name, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(person.name, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    CategoryPill(person.category),
                    if (person.isArchived) StatusChip.neutral(l.archived, icon: Icons.inventory_2_outlined),
                  ],
                ),
                const SizedBox(height: 4),
                if (stats.paymentCount == 0)
                  Text(l.neverPaid, style: theme.textTheme.bodySmall)
                else
                  Text.rich(
                    TextSpan(
                      text: '${l.totalPaid}: ',
                      children: [
                        TextSpan(
                          text: f.signedMoney(stats.totalPaid, incoming: false),
                          style: AppText.amountRow.copyWith(fontSize: 14, color: AppColors.outInk),
                        ),
                      ],
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          if (onQuickPay != null)
            IconButton.filledTonal(
              tooltip: l.addPayment,
              iconSize: 26,
              style: IconButton.styleFrom(backgroundColor: AppColors.softCream, foregroundColor: AppColors.primaryDark),
              onPressed: onQuickPay,
              icon: const Icon(Icons.add_rounded),
            )
          else
            const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

/// A figure with a caption, used on summaries and ledgers.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.color, this.icon});

  final String label;
  final String value;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[Icon(icon, size: 16, color: color ?? AppColors.textMuted), const SizedBox(width: 4)],
            Flexible(
              child: Text(label, style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: AppText.amountTile.copyWith(color: color ?? AppColors.text)),
        ),
      ],
    );
  }
}

/// Backed-up indicator for a record.
class SyncBadge extends StatelessWidget {
  const SyncBadge(this.status, {super.key});
  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return status == SyncStatus.synced
        ? StatusChip.confirmed(l.backedUp, icon: Icons.cloud_done_outlined)
        : StatusChip.pending(l.notBackedUp, icon: Icons.cloud_upload_outlined);
  }
}

/// The person-category filter as one dropdown pill (with "All").
class PersonCategoryFilter extends StatelessWidget {
  const PersonCategoryFilter({super.key, required this.selected, required this.onChanged});

  final PersonCategory? selected;
  final ValueChanged<PersonCategory?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FilterBar(
      children: [
        DropdownPill<PersonCategory>(
          key: const ValueKey('person-category-filter'),
          icon: Icons.category_outlined,
          placeholder: l.filterCategory,
          allLabel: l.all,
          items: {for (final c in PersonCategory.values) c: c.label(l)},
          itemIcon: personCategoryIcon,
          value: selected,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// Two large buttons: ADVANCE / NORMAL. The chosen one is Forest Green with
/// a tick, so the choice is clear without colour too.
class PaymentTypeSelector extends StatelessWidget {
  const PaymentTypeSelector({super.key, required this.value, required this.onChanged});

  final PaymentType value;
  final ValueChanged<PaymentType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget button(PaymentType type, String label) {
      final selected = value == type;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          label: label,
          child: Material(
            color: selected ? LedgerTokens.forestGreen : LedgerTokens.paperWhite,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: selected ? LedgerTokens.forestGreen : LedgerTokens.fieldBorder,
                width: selected ? 2 : 1,
              ),
            ),
            child: InkWell(
              key: ValueKey('type-${type.name}'),
              borderRadius: BorderRadius.circular(14),
              onTap: () => onChanged(type),
              child: SizedBox(
                height: 56,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                      color: selected ? Colors.white : LedgerTokens.fieldBorder,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : LedgerTokens.ledgerInk,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        button(PaymentType.advance, l.typeAdvanceCaps),
        const SizedBox(width: 12),
        button(PaymentType.normal, l.typeNormalCaps),
      ],
    );
  }
}

/// A labelled row for detail screens.
/// The record's short reference, which can be selected and copied.
class ReferenceRow extends StatelessWidget {
  const ReferenceRow(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) => DetailRow(
    key: const ValueKey('reference-no'),
    label: context.l10n.referenceNo,
    value: '',
    child: SelectableText(
      refCode(id),
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.2),
    ),
  );
}

class DetailRow extends StatelessWidget {
  const DetailRow({super.key, required this.label, required this.value, this.secondary, this.child});

  final String label;
  final String value;

  /// A quieter second line, such as the same date in the other calendar.
  final String? secondary;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: theme.textTheme.bodySmall)),
          Expanded(
            child:
                child ??
                (secondary == null || secondary!.isEmpty
                    ? Text(value, style: theme.textTheme.bodyLarge)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(value, style: theme.textTheme.bodyLarge),
                          Text(secondary!, style: theme.textTheme.bodySmall),
                        ],
                      )),
          ),
        ],
      ),
    );
  }
}

/// The day heading above a group of ledger rows, with the day's total.
class DateGroupHeader extends StatelessWidget {
  const DateGroupHeader({super.key, required this.day, required this.total, this.direction = MoneyDirection.outgoing});

  final DateTime day;
  final int total;
  final MoneyDirection direction;

  @override
  Widget build(BuildContext context) {
    final f = context.fmt;
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 18, 16, 2),
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
      child: Row(
        children: [
          Expanded(child: Text(f.relativeDay(day), style: theme.textTheme.titleSmall)),
          AmountText(
            total,
            direction: direction,
            signed: direction != MoneyDirection.value,
            style: AppText.amountRow.copyWith(fontSize: 15),
          ),
        ],
      ),
    );
  }
}

/// Convenience: the first/last Person row from a [Person].
String personSubtitle(Person p, AppLocalizations l) => [p.category.label(l), if (p.phone != null) p.phone!].join(' · ');

/// Puts each run of rows between [DateGroupHeader]s on one [LedgerGroup],
/// so a day reads as one block of statement lines.
List<Widget> groupLedgerRows(List<Widget> items, {EdgeInsetsGeometry? margin}) {
  final out = <Widget>[];
  var run = <Widget>[];
  void flush() {
    if (run.isEmpty) return;
    out.add(margin == null ? LedgerGroup(children: run) : LedgerGroup(margin: margin, children: run));
    run = <Widget>[];
  }

  for (final w in items) {
    if (w is DateGroupHeader) {
      flush();
      out.add(w);
    } else {
      run.add(w);
    }
  }
  flush();
  return out;
}

/// One day of records, in the order they were given.
class DayGroup<T> {
  DayGroup(this.day);

  final DateTime day;
  final List<T> rows = [];

  /// Adds up [amount] over this day's rows.
  int total(int Function(T row) amount) => rows.fold<int>(0, (sum, r) => sum + amount(r));
}

/// Splits date-sorted [rows] into days in a single pass, so a long history
/// costs one walk through the list rather than one walk per day.
List<DayGroup<T>> groupByDay<T>(Iterable<T> rows, DateTime Function(T row) dateOf) {
  final groups = <DayGroup<T>>[];
  for (final r in rows) {
    final day = dateOnly(dateOf(r));
    if (groups.isEmpty || groups.last.day != day) groups.add(DayGroup<T>(day));
    groups.last.rows.add(r);
  }
  return groups;
}

/// A scrolling list of days: [leading] widgets, then for each day its
/// header and a card of its rows. Only the days on screen are built, so it
/// stays quick however many years of records there are.
class DayGroupedList<T> extends StatelessWidget {
  const DayGroupedList({
    super.key,
    required this.groups,
    required this.header,
    required this.row,
    this.leading = const [],
    this.padding = const EdgeInsets.only(bottom: 100),
  });

  final List<DayGroup<T>> groups;
  final Widget Function(DayGroup<T> group) header;
  final Widget Function(T row) row;
  final List<Widget> leading;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ListView.builder(
    padding: padding,
    itemCount: leading.length + groups.length,
    itemBuilder: (context, i) {
      if (i < leading.length) return leading[i];
      final g = groups[i - leading.length];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header(g),
          LedgerGroup(children: [for (final r in g.rows) row(r)]),
        ],
      );
    },
  );
}
