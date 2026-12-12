import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/backup/cloud_sync_service.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../expenses/presentation/expense_providers.dart';
import '../../payments/presentation/payment_providers.dart';
import '../../reports/domain/report_models.dart';
import '../../reports/presentation/report_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WidgetsBindingObserver {
  late DateTime _today = dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The date may have changed while the app was in the background.
    if (state == AppLifecycleState.resumed) {
      final now = dateOnly(DateTime.now());
      if (now != _today) setState(() => _today = now);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final report = ref.watch(periodReportProvider(DateRange.day(_today)));
    final recentPayments = ref.watch(recentPaymentsProvider);
    final recentExpenses = ref.watch(recentExpensesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.appShortTitle),
        actions: [
          IconButton(
            key: const ValueKey('open-settings'),
            tooltip: l.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push<void>('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          const _BackupBanner(),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(f.fullDate(_today), style: theme.textTheme.bodyMedium),
          ),
          report.when(
            loading: () => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
            error: (e, _) => ErrorView(e, onRetry: () => ref.invalidate(periodReportProvider(DateRange.day(_today)))),
            data: (r) => _TodaySummary(report: r),
          ),
          const SizedBox(height: 16),
          const _QuickActions(),
          report.maybeWhen(
            data: (r) => _CategorySummary(report: r),
            orElse: () => const SizedBox.shrink(),
          ),
          SectionHeader(
            l.recentPayments,
            trailing: TextButton(onPressed: () => context.go('/history'), child: Text(l.seeAll)),
          ),
          recentPayments.when(
            loading: () => const SizedBox.shrink(),
            error: (e, _) => const SizedBox.shrink(),
            data: (rows) => rows.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(l.noPaymentsToday, style: theme.textTheme.bodyMedium),
                  )
                : Column(
                    children: [
                      for (final r in rows)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: PaymentCard(
                            row: r,
                            showDate: !isSameDay(r.payment.paymentDate, _today),
                            onTap: () => context.push<void>('/payment/${r.payment.id}'),
                          ),
                        ),
                    ],
                  ),
          ),
          if ((recentExpenses.value ?? const []).isNotEmpty) ...[
            SectionHeader(l.recentExpenses),
            for (final r in recentExpenses.value!)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ExpenseCard(
                  row: r,
                  showDate: !isSameDay(r.expense.expenseDate, _today),
                  onTap: () => context.push<void>('/expense/${r.expense.id}'),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({required this.report});
  final PeriodReport report;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final p = report.payments;
    final e = report.expenses;
    return Card(
      color: AppColors.seed,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.todaysOutgoing, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                f.money(report.outgoing),
                key: const ValueKey('today-total'),
                style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l.transactionsCount(p.count + e.count),
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _SubTotal(
                    key: const ValueKey('today-payments'),
                    icon: Icons.groups_outlined,
                    label: l.personPayments,
                    amount: f.money(p.total),
                    detail: l.paymentsCount(p.count),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SubTotal(
                    key: const ValueKey('today-expenses'),
                    icon: Icons.shopping_bag_outlined,
                    label: l.businessExpenses,
                    amount: f.money(e.total),
                    detail: l.expensesCount(e.count),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _SubTotal(
                    key: const ValueKey('today-advance'),
                    label: l.totalAdvance,
                    amount: f.money(p.advance),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SubTotal(
                    key: const ValueKey('today-normal'),
                    label: l.totalNormal,
                    amount: f.money(p.normal),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SubTotal extends StatelessWidget {
  const _SubTotal({super.key, required this.label, required this.amount, this.detail, this.icon});

  final String label;
  final String amount;
  final String? detail;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[Icon(icon, size: 16, color: Colors.white70), const SizedBox(width: 4)],
              Flexible(
                child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(amount, style: theme.textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          if (detail != null) Text(detail!, style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const ValueKey('add-payment'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(66)),
                onPressed: () => context.push<void>('/payment/new'),
                icon: const Icon(Icons.add_circle_outline, size: 26),
                label: Text(l.addPayment, textAlign: TextAlign.center),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                key: const ValueKey('add-expense'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(66), backgroundColor: AppColors.expense),
                onPressed: () => context.push<void>('/expense/new'),
                icon: const Icon(Icons.shopping_cart_outlined, size: 24),
                label: Text(l.addExpense, textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('add-person'),
                onPressed: () => context.push<void>('/people/new'),
                icon: const Icon(Icons.person_add_alt_1),
                label: Text(l.addPerson, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.go('/people'),
                icon: const Icon(Icons.groups_outlined),
                label: Text(l.viewPeople, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.go('/history'),
                icon: const Icon(Icons.history),
                label: Text(l.viewHistory, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CategorySummary extends StatelessWidget {
  const _CategorySummary({required this.report});
  final PeriodReport report;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l.paymentsByCategory),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.1,
          children: [
            for (final c in PersonCategory.values)
              Card(
                key: ValueKey('cat-summary-${c.name}'),
                color: AppColors.categoryBg(c),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Icon(personCategoryIcon(c), color: AppColors.category(c), size: 28),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatTile(
                          label: c.pluralLabel(l),
                          value: f.money(report.payments.forCategory(c)),
                          color: AppColors.category(c),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Tells the owner clearly when records are not safely backed up.
class _BackupBanner extends ConsumerWidget {
  const _BackupBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final pending = ref.watch(pendingBackupCountProvider).value ?? 0;
    final meta = ref.watch(syncMetadataProvider).value;
    final user = ref.watch(cloudUserProvider).value;
    if (meta == null) return const SizedBox.shrink();

    final failed = SyncException.decode(meta.lastError) != null && user != null;
    final signedIn = user != null;
    String? message;
    var error = false;
    if (failed) {
      message = l.backupFailedShort;
      error = true;
    } else if (pending > 0 && meta.lastSuccessfulBackupAt == null && meta.lastLocalExportAt == null) {
      message = l.backupNever;
    } else if (pending > 0 && signedIn) {
      message = l.backupPendingShort(pending);
    }
    if (message == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InfoBanner(
        message: message,
        icon: error ? Icons.cloud_off_outlined : Icons.cloud_upload_outlined,
        color: error ? AppColors.danger : AppColors.warning,
        background: error ? AppColors.dangerBg : AppColors.warningBg,
        action: const Icon(Icons.chevron_right),
        onTap: () => context.push<void>('/settings/backup'),
      ),
    );
  }
}
