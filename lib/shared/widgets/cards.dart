import 'package:flutter/material.dart';

import '../../app/localization/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../core/database/app_database.dart';
import '../../core/utils/formatters.dart';
import '../../features/expenses/domain/expense_models.dart';
import '../../features/people/domain/person_models.dart';
import '../../features/payments/domain/payment_models.dart';
import '../../features/sales/domain/sales_models.dart' show Qty;
import '../models/enums.dart';
import 'common.dart';

IconData expenseIcon(String key) => switch (key) {
  'fuel' => Icons.local_gas_station,
  'packaging' => Icons.inventory_2_outlined,
  'food' => Icons.restaurant,
  'transport' => Icons.local_shipping_outlined,
  'vehicle' => Icons.build_outlined,
  'materials' => Icons.handyman_outlined,
  'shopping' => Icons.shopping_bag_outlined,
  'bills' => Icons.receipt_long_outlined,
  'rent' => Icons.home_work_outlined,
  _ => Icons.category_outlined,
};

const expenseIconKeys = [
  'fuel', 'packaging', 'food', 'transport', 'vehicle', 'materials', 'shopping', 'bills', 'rent', 'other',
];

IconData personCategoryIcon(PersonCategory c) => switch (c) {
  PersonCategory.driver => Icons.local_shipping,
  PersonCategory.labour => Icons.engineering,
  PersonCategory.client => Icons.handshake_outlined,
  PersonCategory.employee => Icons.badge_outlined,
};

class CategoryPill extends StatelessWidget {
  const CategoryPill(this.category, {super.key});
  final PersonCategory category;

  @override
  Widget build(BuildContext context) => Pill(
    category.label(context.l10n),
    color: AppColors.category(category),
    background: AppColors.categoryBg(category),
  );
}

class TypePill extends StatelessWidget {
  const TypePill(this.type, {super.key});
  final PaymentType type;

  @override
  Widget build(BuildContext context) => Pill(
    type.label(context.l10n).toUpperCase(),
    color: AppColors.type(type),
    background: AppColors.typeBg(type),
  );
}

/// One payment in a list: person, category, amount, type, purpose, time.
class PaymentCard extends StatelessWidget {
  const PaymentCard({
    super.key,
    required this.row,
    required this.onTap,
    this.showPerson = true,
    this.showDate = false,
  });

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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showPerson) ...[
                InitialAvatar(
                  name: row.person.name,
                  color: AppColors.category(row.person.category),
                  background: AppColors.categoryBg(row.person.category),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showPerson)
                      Text(row.person.name, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(p.purpose, style: theme.textTheme.bodyLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (p.hasGoods)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '${p.paymentType == PaymentType.advance ? '${context.l10n.goodsPromisedShort}: ' : ''}'
                          '${p.goodsName == null ? '' : '${p.goodsName} '}'
                          '${Qty.format(p.goodsQuantityMilli!)} ${p.goodsUnit} × ${f.money(p.goodsRate!)}',
                          style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.seed, fontWeight: FontWeight.w600),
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
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TypePill(p.paymentType),
                        if (showPerson) CategoryPill(row.person.category),
                        Text(when, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                f.money(p.amount),
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.expenseBg,
                child: Icon(expenseIcon(row.category.iconKey), color: AppColors.expense),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.description, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(
                      expenseCategoryName(row.category, context.l10n),
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (e.vendorName != null)
                      Text('${e.vendorName}', style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(
                      showDate ? f.dateTime(e.expenseDate) : f.time(e.expenseDate),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                f.money(e.amount),
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.expense),
              ),
            ],
          ),
        ),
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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              InitialAvatar(
                name: person.name,
                color: AppColors.category(person.category),
                background: AppColors.categoryBg(person.category),
                size: 52,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(person.name, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        CategoryPill(person.category),
                        if (person.isArchived) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.inventory_2_outlined, size: 16, color: theme.colorScheme.outline),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stats.paymentCount == 0
                          ? l.neverPaid
                          : '${l.totalPaid}: ${f.money(stats.totalPaid)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (onQuickPay != null)
                IconButton.filledTonal(
                  tooltip: l.addPayment,
                  iconSize: 26,
                  onPressed: onQuickPay,
                  icon: const Icon(Icons.add),
                )
              else
                const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

/// A big number with a caption, used on the dashboard and ledgers.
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
            Flexible(child: Text(label, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w800),
          ),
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
    final synced = status == SyncStatus.synced;
    return Pill(
      synced ? l.backedUp : l.notBackedUp,
      color: synced ? AppColors.success : AppColors.warning,
      background: synced ? AppColors.successBg : AppColors.warningBg,
      icon: synced ? Icons.cloud_done_outlined : Icons.cloud_upload_outlined,
    );
  }
}

/// Wraps a list of person categories as filter chips (with "All").
class PersonCategoryFilter extends StatelessWidget {
  const PersonCategoryFilter({super.key, required this.selected, required this.onChanged});

  final PersonCategory? selected;
  final ValueChanged<PersonCategory?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          ChoiceChip(label: Text(l.all), selected: selected == null, onSelected: (_) => onChanged(null)),
          for (final c in PersonCategory.values) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              avatar: Icon(personCategoryIcon(c), size: 18),
              label: Text(c.label(l)),
              selected: selected == c,
              onSelected: (_) => onChanged(selected == c ? null : c),
            ),
          ],
        ],
      ),
    );
  }
}

/// Two large buttons: ADVANCE / NORMAL.
class PaymentTypeSelector extends StatelessWidget {
  const PaymentTypeSelector({super.key, required this.value, required this.onChanged});

  final PaymentType value;
  final ValueChanged<PaymentType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget button(PaymentType type, String label) {
      final selected = value == type;
      final color = AppColors.type(type);
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          label: label,
          child: Material(
            color: selected ? color : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: selected ? color : AppColors.border, width: selected ? 2 : 1.4),
            ),
            child: InkWell(
              key: ValueKey('type-${type.name}'),
              borderRadius: BorderRadius.circular(14),
              onTap: () => onChanged(type),
              child: SizedBox(
                height: 60,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      selected ? Icons.check_circle : Icons.circle_outlined,
                      color: selected ? Colors.white : AppColors.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: selected ? Colors.white : const Color(0xFF14201B),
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
class DetailRow extends StatelessWidget {
  const DetailRow({super.key, required this.label, required this.value, this.child});

  final String label;
  final String value;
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
          Expanded(child: child ?? Text(value, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}

/// Groups list rows under a date heading.
class DateGroupHeader extends StatelessWidget {
  const DateGroupHeader({super.key, required this.day, required this.total});

  final DateTime day;
  final int total;

  @override
  Widget build(BuildContext context) {
    final f = context.fmt;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      child: Row(
        children: [
          Expanded(child: Text(f.relativeDay(day), style: theme.textTheme.titleSmall)),
          Text(f.money(total), style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}

/// Convenience: the first/last Person row from a [Person].
String personSubtitle(Person p, AppLocalizations l) =>
    [p.category.label(l), if (p.phone != null) p.phone!].join(' · ');
