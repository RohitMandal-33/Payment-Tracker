import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/exports/export_builders.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/export_menu.dart';
import '../../people/presentation/people_screen.dart';
import '../domain/report_models.dart';
import 'report_providers.dart';

/// Daily, weekly and monthly reports built from the actual records.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key, this.initialDay});

  /// Opened from a reminder notification: show that day's summary.
  final DateTime? initialDay;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.day;
  late DateTime _anchor = dateOnly(widget.initialDay ?? DateTime.now());

  @override
  void didUpdateWidget(ReportsScreen old) {
    super.didUpdateWidget(old);
    final d = widget.initialDay;
    if (d != null && d != old.initialDay) {
      setState(() {
        _period = ReportPeriod.day;
        _anchor = dateOnly(d);
      });
    }
  }

  void _shift(int direction) {
    setState(() {
      _anchor = switch (_period) {
        ReportPeriod.day => DateTime(_anchor.year, _anchor.month, _anchor.day + direction),
        ReportPeriod.week => DateTime(_anchor.year, _anchor.month, _anchor.day + 7 * direction),
        ReportPeriod.month => shiftMonth(_anchor, direction, context.fmt.calendar),
      };
    });
  }

  Future<void> _pickAnchor() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _anchor,
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 1, 12, 31),
    );
    if (picked != null) setState(() => _anchor = dateOnly(picked));
  }

  String _title(Fmt f, DateRange range) => switch (_period) {
    ReportPeriod.day => f.fullDate(range.start),
    ReportPeriod.week => f.range(range),
    ReportPeriod.month => f.monthYear(range.start),
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final range = rangeForPeriod(_period, _anchor, context.fmt.calendar);
    final async = ref.watch(periodReportProvider(range));
    final today = dateOnly(DateTime.now());
    final atCurrent = range.contains(today);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.reportsTitle),
        actions: [
          ExportMenuButton(
            buildDocument: () async {
              final report = await ref.read(reportsRepositoryProvider).loadReport(range);
              return ExportBuilders(l).periodReport(report, _period);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          SegmentedButton<ReportPeriod>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: ReportPeriod.day, label: Text(l.periodDay)),
              ButtonSegment(value: ReportPeriod.week, label: Text(l.periodWeek)),
              ButtonSegment(value: ReportPeriod.month, label: Text(l.periodMonth)),
            ],
            selected: {_period},
            onSelectionChanged: (s) => setState(() {
              _period = s.first;
              if (_period != ReportPeriod.day && widget.initialDay == null) _anchor = dateOnly(_anchor);
            }),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton.filledTonal(
                key: const ValueKey('period-prev'),
                tooltip: l.previous,
                onPressed: () => _shift(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: TextButton(
                  onPressed: _pickAnchor,
                  child: Text(
                    _title(f, range),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              IconButton.filledTonal(
                key: const ValueKey('period-next'),
                tooltip: l.next,
                onPressed: () => _shift(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          if (!atCurrent)
            Align(
              alignment: Alignment.center,
              child: TextButton(onPressed: () => setState(() => _anchor = today), child: Text(l.today)),
            ),
          const SizedBox(height: 8),
          async.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => ErrorView(e, onRetry: () => ref.invalidate(periodReportProvider(range))),
            data: (report) => _ReportBody(report: report, period: _period),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_search_outlined, color: AppColors.seed),
              title: Text(l.personReport, style: Theme.of(context).textTheme.titleMedium),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final id = await showPersonPicker(context);
                if (id != null && context.mounted) await context.push<void>('/people/$id');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  const _ReportBody({required this.report, required this.period});

  final PeriodReport report;
  final ReportPeriod period;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final p = report.payments;
    final e = report.expenses;

    if (report.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 40),
        child: EmptyState(icon: Icons.bar_chart_outlined, title: l.noDataForPeriod),
      );
    }

    final maxDay = report.maxDayOutgoing == 0 ? 1 : report.maxDayOutgoing;
    final topDays = report.topPaymentDays(3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatTile(label: l.totalOutgoing, value: f.money(report.outgoing), color: AppColors.outInk),
                const Divider(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(label: l.personPayments, value: f.money(p.total), icon: Icons.groups_outlined),
                    ),
                    Expanded(
                      child: StatTile(
                        label: l.businessExpenses,
                        value: f.money(e.total),
                        icon: Icons.shopping_bag_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(f.digits(l.transactionsCount(p.count + e.count)), style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
        SectionHeader(l.advanceVsNormal),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _SplitBar(
                  left: p.advance,
                  right: p.normal,
                  leftColor: AppColors.valueMarker,
                  rightColor: AppColors.textMuted,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(label: l.totalAdvance, value: f.money(p.advance), color: AppColors.advance),
                    ),
                    Expanded(
                      child: StatTile(label: l.totalNormal, value: f.money(p.normal), color: AppColors.normal),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SectionHeader(l.paymentsByCategory),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                for (final c in PersonCategory.values)
                  _AmountRow(
                    key: ValueKey('report-cat-${c.name}'),
                    icon: personCategoryIcon(c),
                    color: AppColors.category(c),
                    label: c.pluralLabel(l),
                    detail: f.digits(l.paymentsCount(p.countByCategory[c] ?? 0)),
                    amount: f.money(p.forCategory(c)),
                  ),
              ],
            ),
          ),
        ),
        if (e.byCategory.isNotEmpty) ...[
          SectionHeader('${l.businessExpenses} · ${l.byCategory}'),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  for (final c in e.byCategory)
                    _AmountRow(
                      icon: expenseIcon(c.category.iconKey),
                      color: AppColors.expense,
                      label: expenseCategoryName(c.category, l),
                      detail: f.digits(l.expensesCount(c.count)),
                      amount: f.money(c.total),
                    ),
                ],
              ),
            ),
          ),
        ],
        if (period == ReportPeriod.month && topDays.isNotEmpty) ...[
          SectionHeader(l.highestPaymentDays),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  for (var i = 0; i < topDays.length; i++)
                    _AmountRow(
                      icon: Icons.emoji_events_outlined,
                      color: i == 0 ? AppColors.advance : AppColors.textMuted,
                      label: f.weekdayDate(topDays[i].day),
                      detail: f.digits(l.paymentsCount(topDays[i].paymentCount)),
                      amount: f.money(topDays[i].payments),
                    ),
                ],
              ),
            ),
          ),
        ],
        if (period != ReportPeriod.day) ...[
          SectionHeader(l.dailyBreakdown),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  for (final d in report.days)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          SizedBox(width: 72, child: Text(f.shortDate(d.day), style: theme.textTheme.bodyMedium)),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                minHeight: 14,
                                value: d.outgoing / maxDay,
                                backgroundColor: AppColors.border.withValues(alpha: 0.5),
                                color: AppColors.seed,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 96,
                            child: Text(
                              d.outgoing == 0 ? '—' : f.money(d.outgoing),
                              textAlign: TextAlign.right,
                              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.detail,
    required this.amount,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String detail;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.titleSmall),
                Text(detail, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Text(amount, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _SplitBar extends StatelessWidget {
  const _SplitBar({required this.left, required this.right, required this.leftColor, required this.rightColor});

  final int left;
  final int right;
  final Color leftColor;
  final Color rightColor;

  @override
  Widget build(BuildContext context) {
    final total = left + right;
    if (total == 0) {
      return Container(
        height: 16,
        decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(8)),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 16,
        child: Row(
          // Stretch, or the coloured parts have no height and never show.
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (left > 0)
              Expanded(
                flex: left,
                child: ColoredBox(color: leftColor),
              ),
            if (right > 0)
              Expanded(
                flex: right,
                child: ColoredBox(color: rightColor),
              ),
          ],
        ),
      ),
    );
  }
}

/// Used by the router to open the reports tab from a notification.
void openDailySummary(BuildContext context, DateTime day) {
  final key = day.year * 10000 + day.month * 100 + day.day;
  context.go('/reports?day=$key');
}
