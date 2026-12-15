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
import '../../../shared/widgets/date_filter.dart';
import '../../../shared/widgets/export_menu.dart';
import '../domain/ledger.dart';
import '../domain/sales_models.dart';
import 'sales_widgets.dart';

/// The Sales tab: Sales, Customers and Cheques.
class SalesHubScreen extends ConsumerWidget {
  const SalesHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.salesTitle),
          actions: [
            IconButton(
              key: const ValueKey('open-sales-report'),
              tooltip: l.salesReportsTitle,
              icon: const Icon(Icons.bar_chart),
              onPressed: () => context.push<void>('/sales-report'),
            ),
            IconButton(
              tooltip: l.productsTitle,
              icon: const Icon(Icons.grass),
              onPressed: () => context.push<void>('/settings/products'),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(key: const ValueKey('tab-sales'), text: l.tabSales),
              Tab(key: const ValueKey('tab-customers'), text: l.tabCustomers),
              Tab(key: const ValueKey('tab-cheques'), text: l.tabCheques),
            ],
          ),
        ),
        body: const TabBarView(children: [_SalesTab(), _CustomersTab(), ChequeTrackerTab()]),
      ),
    );
  }
}

// =========================================================================
// Sales
// =========================================================================

class _SalesTab extends ConsumerStatefulWidget {
  const _SalesTab();

  @override
  ConsumerState<_SalesTab> createState() => _SalesTabState();
}

class _SalesTabState extends ConsumerState<_SalesTab> {
  DateSelection _date = const DateSelection.all();
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final ledger = ref.watch(ledgerProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-sale'),
        // Tab screens stay mounted together; each button needs its own tag.
        heroTag: 'fab-add-sale',
        onPressed: () => context.push<void>('/sale/new'),
        icon: const Icon(Icons.add),
        label: Text(l.recordSale),
      ),
      body: ledger.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(e, onRetry: () => ref.invalidate(ledgerProvider)),
        data: (snapshot) {
          final range = _date.resolve(DateTime.now(), context.fmt.calendar);
          final sales = snapshot.saleDetails(range: range, search: _search.text);
          final total = sales.fold<int>(0, (s, d) => s + d.sale.totalAmount);
          return ListView(
            padding: const EdgeInsets.only(bottom: 100, top: 8),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(hintText: l.searchSales, prefixIcon: const Icon(Icons.search)),
                ),
              ),
              DatePresetChips(value: _date, onChanged: (v) => setState(() => _date = v)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Row(
                  children: [
                    Expanded(child: Text(f.digits(l.salesCount(sales.length)), style: theme.textTheme.titleSmall)),
                    Text(f.money(total), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              if (sales.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: EmptyState(
                    icon: Icons.point_of_sale,
                    title: snapshot.sales.isEmpty ? l.noSalesYet : l.noSalesInPeriod,
                    message: snapshot.sales.isEmpty ? l.noSalesYetHelp : null,
                  ),
                )
              else
                for (final s in sales)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SaleCard(sale: s, onTap: () => context.push<void>('/sale/${s.sale.id}')),
                  ),
            ],
          );
        },
      ),
    );
  }
}

// =========================================================================
// Customers
// =========================================================================

class _CustomersTab extends ConsumerStatefulWidget {
  const _CustomersTab();

  @override
  ConsumerState<_CustomersTab> createState() => _CustomersTabState();
}

class _CustomersTabState extends ConsumerState<_CustomersTab> {
  final _search = TextEditingController();
  bool _showArchived = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ledger = ref.watch(ledgerProvider);
    final q = _search.text.trim().toLowerCase();
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-customer'),
        // Tab screens stay mounted together; each button needs its own tag.
        heroTag: 'fab-add-customer',
        onPressed: () => context.push<String>('/customer/new'),
        icon: const Icon(Icons.person_add_alt_1),
        label: Text(l.addCustomer),
      ),
      body: ledger.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(e, onRetry: () => ref.invalidate(ledgerProvider)),
        data: (snapshot) {
          final all = snapshot.customerSummaries();
          final list = [
            for (final s in all)
              if ((_showArchived || !s.customer.isArchived) &&
                  (q.isEmpty ||
                      s.customer.name.toLowerCase().contains(q) ||
                      (s.customer.phone ?? '').contains(q) ||
                      (s.customer.contactPerson ?? '').toLowerCase().contains(q)))
                s,
          ];
          final owed = snapshot.totalOutstanding;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(hintText: l.searchCustomers, prefixIcon: const Icon(Icons.search)),
              ),
              if (all.any((s) => s.customer.isArchived))
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.showArchived),
                  value: _showArchived,
                  onChanged: (v) => setState(() => _showArchived = v),
                ),
              if (owed > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: InfoBanner(
                    message: l.customersOweTotal(context.fmt.money(owed)),
                    icon: Icons.account_balance_wallet_outlined,
                    color: AppColors.danger,
                    background: AppColors.dangerBg,
                  ),
                ),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: EmptyState(
                    icon: Icons.storefront_outlined,
                    title: all.isEmpty ? l.noCustomersYet : l.noMatches,
                    message: all.isEmpty ? l.noCustomersYetHelp : null,
                  ),
                )
              else
                for (final s in list)
                  Padding(
                    padding: EdgeInsets.zero,
                    child: CustomerCard(summary: s, onTap: () => context.push<void>('/customer/${s.customer.id}')),
                  ),
            ],
          );
        },
      ),
    );
  }
}

// =========================================================================
// Cheque tracker
// =========================================================================

class ChequeTrackerTab extends ConsumerStatefulWidget {
  const ChequeTrackerTab({super.key});

  @override
  ConsumerState<ChequeTrackerTab> createState() => _ChequeTrackerTabState();
}

class _ChequeTrackerTabState extends ConsumerState<ChequeTrackerTab> {
  ChequeStatus? _status;
  String? _customerId;
  String? _bank;
  DateSelection _date = const DateSelection.all();
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  ChequeFilter _filter() => ChequeFilter(
    status: _status,
    customerId: _customerId,
    bank: _bank,
    range: _date.resolve(DateTime.now(), context.fmt.calendar),
    search: _search.text,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final ledger = ref.watch(ledgerProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-cheque'),
        // Tab screens stay mounted together; each button needs its own tag.
        heroTag: 'fab-add-cheque',
        onPressed: () => context.push<void>('/incoming/new'),
        icon: const Icon(Icons.add),
        label: Text(l.recordIncomingPayment),
      ),
      body: ledger.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(e, onRetry: () => ref.invalidate(ledgerProvider)),
        data: (snapshot) {
          final totals = LedgerSnapshot.chequeTotals(snapshot.cheques());
          final list = snapshot.cheques(_filter());
          final upcoming = snapshot.upcomingCheques().take(5).toList();
          final banks = snapshot.bankNames();
          final customers = [
            for (final c in snapshot.liveCustomers)
              if (snapshot.payments.any((p) => p.cheque != null && p.payment.customerId == c.id)) c,
          ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
          return ListView(
            padding: const EdgeInsets.only(bottom: 100, top: 8),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _ChequeSummary(totals: totals, outstanding: snapshot.totalOutstanding),
              ),
              if (upcoming.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                  child: Text(l.upcomingChequeDates, style: theme.textTheme.titleMedium),
                ),
                for (final d in upcoming)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Card(
                      child: ListTile(
                        dense: true,
                        leading: const Icon(Icons.event, color: AppColors.warning),
                        title: Text('${d.customer.name} · ${f.money(d.cheque.chequeAmount)}'),
                        subtitle: Text('${f.date(d.cheque.chequeDate)} · ${d.cheque.bankName}${hasChequeNumber(d.cheque.chequeNumber) ? ' ${d.cheque.chequeNumber}' : ''}'),
                        trailing: ChequeStatusPill(d.cheque.status),
                        onTap: () => context.push<void>('/incoming/${d.record.payment.id}'),
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  key: const ValueKey('cheque-search'),
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(hintText: l.searchCheques, prefixIcon: const Icon(Icons.search)),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    ChoiceChip(
                      key: const ValueKey('status-all'),
                      label: Text(l.allCheques),
                      selected: _status == null,
                      onSelected: (_) => setState(() => _status = null),
                    ),
                    for (final s in ChequeStatus.values) ...[
                      const SizedBox(width: 8),
                      ChoiceChip(
                        key: ValueKey('status-${s.name}'),
                        label: Text(chequeStatusLabel(s, l)),
                        selected: _status == s,
                        onSelected: (_) => setState(() => _status = _status == s ? null : s),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              DatePresetChips(
                value: _date,
                onChanged: (v) => setState(() => _date = v),
                presets: const [DatePreset.all, DatePreset.thisWeek, DatePreset.thisMonth, DatePreset.custom],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        initialValue: _customerId,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: l.customer, isDense: true),
                        items: [
                          DropdownMenuItem(value: null, child: Text(l.allCustomers)),
                          for (final c in customers) DropdownMenuItem(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: (v) => setState(() => _customerId = v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        initialValue: _bank,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: l.issuingBank, isDense: true),
                        items: [
                          DropdownMenuItem(value: null, child: Text(l.allBanks)),
                          for (final b in banks) DropdownMenuItem(value: b, child: Text(b, overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: (v) => setState(() => _bank = v),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 8, 0),
                child: Row(
                  children: [
                    Expanded(child: Text(context.fmt.digits(l.chequesCount(list.length)), style: theme.textTheme.titleSmall)),
                    ExportMenuButton(
                      buildDocument: () async {
                        final fresh = await ref.read(salesRepositoryProvider).loadLedger();
                        return ExportBuilders(l).chequeList(fresh, _filter());
                      },
                    ),
                  ],
                ),
              ),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: EmptyState(
                    icon: Icons.edit_note,
                    title: snapshot.payments.any((p) => p.cheque != null) ? l.noMatches : l.noChequesYet,
                    message: snapshot.payments.any((p) => p.cheque != null) ? null : l.noChequesYetHelp,
                  ),
                )
              else
                for (final d in list)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ChequeCard(details: d, onTap: () => context.push<void>('/incoming/${d.record.payment.id}')),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _ChequeSummary extends StatelessWidget {
  const _ChequeSummary({required this.totals, required this.outstanding});

  final ChequeTotals totals;
  final int outstanding;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    Widget tile(String label, int amount, Color color, {Key? key}) => Expanded(
      child: Container(
        key: key,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
        child: StatTile(label: label, value: f.money(amount), color: color),
      ),
    );
    return Column(
      children: [
        Row(
          children: [
            tile(l.chequesReceivedTotal, totals.received, AppColors.textMuted, key: const ValueKey('cheque-received')),
            const SizedBox(width: 10),
            tile(l.chequesPendingTotal, totals.pending, AppColors.valueInk, key: const ValueKey('cheque-pending')),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            tile(l.chequesDepositedTotal, totals.deposited, AppColors.valueInk, key: const ValueKey('cheque-deposited')),
            const SizedBox(width: 10),
            tile(l.chequesClearedTotal, totals.cleared, AppColors.inInk, key: const ValueKey('cheque-cleared')),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            tile(l.chequesBouncedTotal, totals.bounced, AppColors.danger, key: const ValueKey('cheque-bounced')),
            const SizedBox(width: 10),
            tile(l.customersOweShort, outstanding, AppColors.danger, key: const ValueKey('cheque-outstanding')),
          ],
        ),
      ],
    );
  }
}
