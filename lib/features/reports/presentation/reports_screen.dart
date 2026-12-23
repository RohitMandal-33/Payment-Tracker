import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/ledger_tokens.dart';
import '../../../core/exports/export_builders.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/export_menu.dart';
import '../../../shared/widgets/ledger.dart';
import '../../people/presentation/people_screen.dart';
import '../../sales/domain/ledger.dart';
import '../domain/report_models.dart';
import 'money_trend_chart.dart';
import 'report_providers.dart';

/// Daily, weekly and monthly reports built from the actual records.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key, this.initialDay});

  /// Opened from a reminder notification: show that day's summary.
  final DateTime? initialDay;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: ReportPeriod.values.length, vsync: this);
  ReportPeriod _period = ReportPeriod.day;
  late DateTime _anchor = dateOnly(widget.initialDay ?? DateTime.now());

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ReportsScreen old) {
    super.didUpdateWidget(old);
    final d = widget.initialDay;
    if (d != null && d != old.initialDay) {
      setState(() {
        _period = ReportPeriod.day;
        _anchor = dateOnly(d);
      });
      _tabs.index = ReportPeriod.day.index;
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
    ReportPeriod.day => f.weekdayDateYear(range.start),
    ReportPeriod.week => f.range(range),
    ReportPeriod.month => f.monthYear(range.start),
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final range = rangeForPeriod(_period, _anchor, context.fmt.calendar);
    final async = ref.watch(periodReportProvider(range));

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: AppBarSize.titleRow,
        title: Text(l.reportsTitle),
        actions: [
          ExportMenuButton(
            buildDocument: () async {
              final report = await ref.read(reportsRepositoryProvider).loadReport(range);
              final ledger = await ref.read(salesRepositoryProvider).loadLedger();
              return ExportBuilders(
                l,
              ).periodReport(report, _period, incomingByDay: ledger.confirmedIncomingByDay(range));
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          onTap: (i) => setState(() => _period = ReportPeriod.values[i]),
          tabs: [
            for (final p in ReportPeriod.values)
              Tab(
                key: ValueKey('report-${p.name}'),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(switch (p) {
                    ReportPeriod.day => l.periodDay,
                    ReportPeriod.week => l.periodWeek,
                    ReportPeriod.month => l.periodMonth,
                  }),
                ),
              ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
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
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(_title(f, range), style: Theme.of(context).textTheme.titleMedium),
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
          const SizedBox(height: 8),
          async.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => ErrorView(e, onRetry: () => ref.invalidate(periodReportProvider(range))),
            // Without the sales records the net would be wrong, so wait.
            data: (report) {
              final sales = ref.watch(ledgerProvider);
              final ledger = sales.value;
              if (ledger != null) return _ReportBody(report: report, period: _period, ledger: ledger);
              if (sales.hasError) return ErrorView(sales.error!, onRetry: () => ref.invalidate(ledgerProvider));
              return const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              );
            },
          ),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              key: const ValueKey('reports-open-sales'),
              leading: const Icon(Icons.bar_chart_rounded, color: AppColors.seed),
              title: Text(l.salesReportsTitle, style: Theme.of(context).textTheme.titleMedium),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push<void>('/sales-report'),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            clipBehavior: Clip.antiAlias,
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

class _ReportBody extends ConsumerWidget {
  const _ReportBody({required this.report, required this.period, required this.ledger});

  final PeriodReport report;
  final ReportPeriod period;
  final LedgerSnapshot ledger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final p = report.payments;
    final e = report.expenses;

    final range = report.range;
    final incomingByDay = ledger.confirmedIncomingByDay(range);
    final incoming = incomingByDay.values.fold<int>(0, (a, v) => a + v);
    final sold = ledger.incomingSummary(range).salesRecorded;
    if (report.isEmpty && incoming == 0 && sold == 0) {
      return Padding(
        padding: const EdgeInsets.only(top: 40),
        child: EmptyState(icon: Icons.bar_chart_outlined, title: l.noDataForPeriod),
      );
    }

    // One day alone is not a trend, so a daily report shows the week up to it.
    final daily = period == ReportPeriod.day;
    final trendRange = daily
        ? DateRange(DateTime(range.start.year, range.start.month, range.start.day - 6), range.end)
        : range;
    final trendDays = daily ? ref.watch(periodReportProvider(trendRange)).value?.days : report.days;
    final trendIncoming = daily ? ledger.confirmedIncomingByDay(trendRange) : incomingByDay;
    final topDays = report.topPaymentDays(3);
    final activeDays = [
      for (final d in report.days)
        if (d.outgoing > 0 || (incomingByDay[d.day] ?? 0) > 0) d,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _NetCard(incoming: incoming, outgoing: report.outgoing, sold: sold),
        if (trendDays != null) ...[
          SectionHeader(daily ? l.filterLast7 : l.moneyInAndOut),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: MoneyTrendChart(
                key: ValueKey('trend-${trendRange.start}-${trendRange.end}'),
                days: [
                  for (final d in trendDays)
                    TrendDay(day: d.day, incoming: trendIncoming[d.day] ?? 0, outgoing: d.outgoing),
                ],
              ),
            ),
          ),
        ],
        SectionHeader(l.totalOutgoing),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StatTile(label: l.personPayments, value: f.money(p.total)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(label: l.businessExpenses, value: f.money(e.total)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(f.digits(l.transactionsCount(p.count + e.count)), style: theme.textTheme.bodySmall),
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
        if (!daily && activeDays.isNotEmpty) ...[
          SectionHeader(l.dailyBreakdown),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  for (final d in activeDays)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(flex: 4, child: Text(f.shortDate(d.day), style: theme.textTheme.bodyMedium)),
                          _DayAmount(incomingByDay[d.day] ?? 0, incoming: true),
                          const SizedBox(width: 8),
                          _DayAmount(d.outgoing, incoming: false),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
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
      ],
    );
  }
}

/// Money in, money out and what is left of it, before anything else.
class _NetCard extends StatelessWidget {
  const _NetCard({required this.incoming, required this.outgoing, required this.sold});

  final int incoming;
  final int outgoing;
  final int sold;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final net = incoming - outgoing;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.netInMinusOut, style: theme.textTheme.bodyMedium),
            AmountText(
              net.abs(),
              key: const ValueKey('report-net'),
              direction: net >= 0 ? MoneyDirection.incoming : MoneyDirection.outgoing,
              signed: true,
              color: f.hideAmounts ? AppColors.text : null,
              style: AppText.amountHero,
              textAlign: TextAlign.start,
              maxWidthFraction: 0.8,
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    key: const ValueKey('report-in'),
                    label: l.moneyCameIn,
                    value: f.signedMoney(incoming, incoming: true),
                    color: AppColors.inInk,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    key: const ValueKey('report-out'),
                    label: l.moneyWentOut,
                    value: f.signedMoney(outgoing, incoming: false),
                    color: AppColors.outInk,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text(l.salesValueLabel, style: theme.textTheme.bodyMedium)),
                Text(f.money(sold), style: AppText.amountRow.copyWith(color: AppColors.text)),
              ],
            ),
            Text(l.salesValueNote, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// One amount in the daily breakdown; a dash when nothing moved.
class _DayAmount extends StatelessWidget {
  const _DayAmount(this.paisa, {required this.incoming});

  final int paisa;
  final bool incoming;

  @override
  Widget build(BuildContext context) => Expanded(
    flex: 5,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerEnd,
      child: Text(
        paisa == 0 ? '—' : context.fmt.signedMoney(paisa, incoming: incoming),
        style: AppText.amountRow.copyWith(
          fontSize: 15,
          color: paisa == 0
              ? AppColors.textMuted
              : incoming
              ? AppColors.inInk
              : AppColors.outInk,
        ),
      ),
    ),
  );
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
          const SizedBox(width: 8),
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
        decoration: BoxDecoration(color: AppColors.border, borderRadius: AppRadius.pillAll),
      );
    }
    return ClipRRect(
      borderRadius: AppRadius.pillAll,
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
