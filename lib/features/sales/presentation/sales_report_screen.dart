import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/exports/export_builders.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/ledger.dart';
import '../../../shared/widgets/date_filter.dart';
import '../../../shared/widgets/export_menu.dart';
import '../../reports/domain/report_models.dart';
import '../../reports/presentation/report_providers.dart';
import '../domain/sales_models.dart';
import 'sales_widgets.dart';

/// Daily, weekly and monthly sales: products, customers and collections.
class SalesReportScreen extends ConsumerStatefulWidget {
  const SalesReportScreen({super.key});

  @override
  ConsumerState<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends ConsumerState<SalesReportScreen> {
  ReportPeriod _period = ReportPeriod.month;
  DateTime _anchor = dateOnly(DateTime.now());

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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final range = rangeForPeriod(_period, _anchor, context.fmt.calendar);
    final ledger = ref.watch(ledgerProvider);
    final outgoing = ref.watch(periodReportProvider(range)).value;
    final title = switch (_period) {
      ReportPeriod.day => f.weekdayDateYear(range.start),
      ReportPeriod.week => f.range(range),
      ReportPeriod.month => f.monthYear(range.start),
    };
    final today = dateOnly(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Text(l.salesReportsTitle),
        actions: [
          ExportMenuButton(
            buildDocument: () async {
              final snapshot = await ref.read(salesRepositoryProvider).loadLedger();
              final out = await ref.read(reportsRepositoryProvider).loadReport(range);
              return ExportBuilders(l).salesReport(snapshot.salesReport(range), _period, outgoing: out.outgoing);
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
            onSelectionChanged: (s) => setState(() => _period = s.first),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton.filledTonal(
                key: const ValueKey('sales-period-prev'),
                tooltip: l.previous,
                onPressed: () => _shift(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: TextButton(
                  onPressed: _pickAnchor,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                ),
              ),
              IconButton.filledTonal(
                key: const ValueKey('sales-period-next'),
                tooltip: l.next,
                onPressed: () => _shift(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          if (!range.contains(today))
            Center(
              child: TextButton(onPressed: () => setState(() => _anchor = today), child: Text(l.today)),
            ),
          ledger.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => ErrorView(e),
            data: (snapshot) {
              final r = snapshot.salesReport(range);
              final out = outgoing?.outgoing;
              final net = out == null ? null : r.collectedInPeriod - out;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    color: AppColors.seed,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.totalSalesValue,
                            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.background),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              f.money(r.totalAmount),
                              key: const ValueKey('sales-report-total'),
                              style: AppText.amountHero.copyWith(color: Colors.white),
                            ),
                          ),
                          Text(
                            f.digits(l.salesCount(r.saleCount)),
                            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.background),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SectionHeader(l.collectionsOnTheseSales),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: StatTile(
                                  label: l.paidConfirmed,
                                  value: f.money(r.confirmedOnSales),
                                  color: AppColors.success,
                                ),
                              ),
                              Expanded(
                                child: StatTile(
                                  label: l.pendingCheques,
                                  value: f.money(r.pendingOnSales),
                                  color: AppColors.text,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: StatTile(
                              label: l.stillOwed,
                              value: f.money(r.outstandingOnSales),
                              color: r.outstandingOnSales > 0 ? AppColors.danger : AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SectionHeader(l.moneyInAndOut),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _Row(l.confirmedIncoming, f.money(r.collectedInPeriod), AppColors.success),
                          _Row(l.totalOutgoing, out == null ? '…' : f.money(out), AppColors.danger),
                          const Divider(),
                          _Row(
                            l.netConfirmedCash,
                            net == null ? '…' : f.money(net),
                            (net ?? 0) >= 0 ? AppColors.success : AppColors.danger,
                            bold: true,
                          ),
                          const SizedBox(height: 4),
                          Text(l.netCashNote, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                  SectionHeader(l.productWiseSales),
                  if (r.products.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(l.noSalesInPeriod, style: theme.textTheme.bodyMedium),
                    )
                  else
                    Card(
                      child: Column(
                        children: [
                          for (final p in r.products)
                            ListTile(
                              key: ValueKey('product-row-${p.productId}-${p.unit}'),
                              title: Text(p.name),
                              subtitle: Text(
                                f.digits(
                                  '${Qty.format(p.quantityMilli)} ${unitLabel(p.unit, l)} · ${l.averageRateLine(f.money(p.averageRate), unitLabel(p.unit, l))} · ${l.transactionsCount(p.transactions)}',
                                ),
                              ),
                              trailing: Text(f.money(p.amount), style: theme.textTheme.titleSmall),
                              onTap: () => context.push<void>('/product-report/${p.productId}'),
                            ),
                        ],
                      ),
                    ),
                  if (_period != ReportPeriod.day && r.days.isNotEmpty) ...[
                    SectionHeader(l.dailyBreakdown),
                    Card(
                      child: Column(
                        children: [
                          for (final d in r.days)
                            ListTile(
                              dense: true,
                              title: Text(f.weekdayDate(d.day)),
                              subtitle: Text(f.digits(l.salesCount(d.count))),
                              trailing: Text(f.money(d.amount), style: theme.textTheme.titleSmall),
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (_period != ReportPeriod.day) ...[
                    SectionHeader(l.customerWiseSales),
                    if (r.customers.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(l.noSalesInPeriod, style: theme.textTheme.bodyMedium),
                      )
                    else
                      Card(
                        child: Column(
                          children: [
                            for (final c in r.customers)
                              ListTile(
                                title: Text(c.customer.name),
                                subtitle: Text(f.digits(l.salesCount(c.count))),
                                trailing: Text(f.money(c.amount), style: theme.textTheme.titleSmall),
                                onTap: () => context.push<void>('/customer/${c.customer.id}'),
                              ),
                          ],
                        ),
                      ),
                  ],
                  SectionHeader(l.salesInPeriod),
                  LedgerGroup(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    children: [
                      for (final s in r.sales) SaleCard(sale: s, onTap: () => context.push<void>('/sale/${s.sale.id}')),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, this.color, {this.bold = false});

  final String label;
  final String value;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: bold ? theme.textTheme.titleMedium : theme.textTheme.bodyLarge)),
          Text(
            value,
            style: (bold ? theme.textTheme.titleLarge : theme.textTheme.titleMedium)?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// All sales of one product: quantity, value, average rate, and every sale.
class ProductReportScreen extends ConsumerStatefulWidget {
  const ProductReportScreen({super.key, required this.productId});
  final String productId;

  @override
  ConsumerState<ProductReportScreen> createState() => _ProductReportScreenState();
}

class _ProductReportScreenState extends ConsumerState<ProductReportScreen> {
  DateSelection _date = const DateSelection.all();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final ledger = ref.watch(ledgerProvider);
    final range = _date.resolve(DateTime.now(), context.fmt.calendar);
    final report = ledger.value?.productReport(widget.productId, range);
    return Scaffold(
      appBar: AppBar(
        title: Text(report == null ? l.productReport : productName(report.product, l)),
        actions: [
          if (report != null)
            ExportMenuButton(
              buildDocument: () async {
                final snapshot = await ref.read(salesRepositoryProvider).loadLedger();
                return ExportBuilders(l).productReport(snapshot.productReport(widget.productId, range)!, range);
              },
            ),
        ],
      ),
      body: report == null
          ? (ledger.isLoading
                ? const Center(child: CircularProgressIndicator())
                : EmptyState(icon: Icons.grass, title: l.recordNotFound))
          : ListView(
              padding: const EdgeInsets.only(bottom: 32, top: 8),
              children: [
                DatePresetChips(
                  value: _date,
                  onChanged: (v) => setState(() => _date = v),
                  presets: const [DatePreset.all, DatePreset.thisMonth, DatePreset.last7Days, DatePreset.custom],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: StatTile(label: l.totalSalesValue, value: f.money(report.totalAmount)),
                              ),
                              Expanded(
                                child: StatTile(label: l.numberOfSales, value: '${report.transactions}'),
                              ),
                            ],
                          ),
                          if (report.byUnit.isNotEmpty) const Divider(height: 28),
                          for (final u in report.byUnit)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${f.digits(Qty.format(u.quantityMilli))} ${unitLabel(u.unit, l)}',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                  Text(
                                    l.averageRateLine(f.money(u.averageRate), unitLabel(u.unit, l)),
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(l.dateWiseSales, style: theme.textTheme.titleMedium),
                ),
                if (report.lines.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(l.noSalesInPeriod, style: theme.textTheme.bodyMedium),
                  )
                else
                  for (final line in report.lines)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: Card(
                        child: ListTile(
                          title: Text('${line.customerName} · ${f.date(line.date)}'),
                          subtitle: Text(
                            '${f.digits(Qty.format(line.quantityMilli))} ${unitLabel(line.unit, l)} × ${f.money(line.rate)}',
                          ),
                          trailing: Text(f.money(line.total), style: theme.textTheme.titleSmall),
                          onTap: () => context.push<void>('/sale/${line.saleId}'),
                        ),
                      ),
                    ),
              ],
            ),
    );
  }
}
