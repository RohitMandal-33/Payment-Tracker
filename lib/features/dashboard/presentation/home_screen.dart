import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/ledger_style.dart';
import '../../../app/theme/ledger_tokens.dart';
import '../../../core/backup/cloud_sync_service.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/ledger.dart';
import '../../expenses/presentation/expense_providers.dart';
import '../../payments/presentation/payment_providers.dart';
import '../../reports/domain/report_models.dart';
import '../../reports/presentation/report_providers.dart';
import '../../sales/domain/ledger.dart';

/// आज: today's account in ledger form, the main actions, and recent entries.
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
    final theme = Theme.of(context);
    final report = ref.watch(periodReportProvider(DateRange.day(_today)));
    final ledger = ref.watch(ledgerProvider).value;
    final recentPayments = ref.watch(recentPaymentsProvider);
    final recentExpenses = ref.watch(recentExpensesProvider);

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            _HomeHeader(today: _today),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AttentionRow(ledger: ledger, day: _today),
                  report.when(
                    loading: () => const SizedBox(height: 240, child: Center(child: CircularProgressIndicator())),
                    error: (e, _) => ErrorView(e, onRetry: () => ref.invalidate(periodReportProvider(DateRange.day(_today)))),
                    data: (r) => _TodayLedgerCard(report: r, ledger: ledger, day: _today),
                  ),
                  const SizedBox(height: 16),
                  const _QuickActions(),
                  SectionHeader(
                    l.recentPayments,
                    trailing: TextButton(onPressed: () => context.go('/history?tab=payments'), child: Text(l.seeAll)),
                  ),
                ],
              ),
            ),
            recentPayments.when(
              loading: () => const SizedBox.shrink(),
              error: (e, _) => const SizedBox.shrink(),
              data: (rows) => rows.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                      child: Text(l.noPaymentsToday, style: theme.textTheme.bodyMedium),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          for (final r in rows)
                            PaymentCard(
                              row: r,
                              showDate: !isSameDay(r.payment.paymentDate, _today),
                              onTap: () => context.push<void>('/payment/${r.payment.id}'),
                            ),
                        ],
                      ),
                    ),
            ),
            if ((recentExpenses.value ?? const []).isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SectionHeader(
                  l.recentExpenses,
                  trailing: TextButton(onPressed: () => context.go('/history?tab=expenses'), child: Text(l.seeAll)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    for (final r in recentExpenses.value!)
                      ExpenseCard(
                        row: r,
                        showDate: !isSameDay(r.expense.expenseDate, _today),
                        onTap: () => context.push<void>('/expense/${r.expense.id}'),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Forest Green band: the wordmark, today's date in Bikram Sambat with the
/// AD date beneath, and settings. A double rule closes the band.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final english = Localizations.localeOf(context).languageCode == 'en';
    const cream = LedgerTokens.ledgerCream;
    return Container(
      decoration: const BoxDecoration(
        color: LedgerTokens.forestGreen,
        border: Border(bottom: BorderSide(color: LedgerTokens.harvestGold, width: 3)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 8, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.appShortTitle,
                      style: english
                          ? const TextStyle(fontFamily: AppFonts.display, fontSize: 28, height: 36 / 28, color: cream)
                          : theme.textTheme.displaySmall?.copyWith(color: cream),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      f.fullDate(today),
                      key: const ValueKey('home-date'),
                      style: theme.textTheme.titleMedium?.copyWith(color: cream),
                    ),
                    if (f.secondaryDate(today).isNotEmpty)
                      Text(f.secondaryDate(today), style: theme.textTheme.bodyMedium?.copyWith(color: cream)),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('open-settings'),
                tooltip: l.settingsTitle,
                color: cream,
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push<void>('/settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// आजको हिसाब: today's figures as a small ledger with the arithmetic shown.
/// Sales value is not money; only confirmed money enters the net.
class _TodayLedgerCard extends StatelessWidget {
  const _TodayLedgerCard({required this.report, required this.ledger, required this.day});

  final PeriodReport report;
  final LedgerSnapshot? ledger;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final s = ledger?.incomingSummary(DateRange.day(day));
    final incoming = s?.confirmedIncoming ?? 0;
    final outgoing = report.outgoing;
    final net = incoming - outgoing;
    final owingCustomers = ledger == null
        ? 0
        : ledger!.customerSummaries().where((c) => c.outstanding > 0).length;
    final pendingCount = ledger?.upcomingCheques().length ?? 0;

    Widget scope(String title, String scopeLabel) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Row(
        children: [
          Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
          Text(scopeLabel, style: theme.textTheme.labelSmall),
        ],
      ),
    );

    return Card(
      key: const ValueKey('incoming-card'),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Text(l.todaysAccount, style: theme.textTheme.titleLarge),
          ),
          _LedgerLine(
            key: const ValueKey('home-sales-recorded'),
            marker: AppColors.valueMarker,
            label: l.salesValueLabel,
            note: l.salesValueNote,
            amount: AmountText(s?.salesRecorded ?? 0, direction: MoneyDirection.value),
            onTap: () => context.go('/history?tab=sales'),
          ),
          scope(l.moneyMovementTitle, l.today),
          _LedgerLine(
            key: const ValueKey('home-confirmed-incoming'),
            marker: AppColors.inMarker,
            icon: Icons.arrow_downward_rounded,
            iconColor: AppColors.inInk,
            label: l.moneyCameIn,
            amount: AmountText(incoming, direction: MoneyDirection.incoming, signed: true),
            onTap: () => context.go('/history?tab=received'),
          ),
          _LedgerLine(
            key: const ValueKey('today-total'),
            marker: AppColors.outMarker,
            icon: Icons.arrow_upward_rounded,
            iconColor: AppColors.outInk,
            label: l.moneyWentOut,
            amount: AmountText(outgoing, direction: MoneyDirection.outgoing, signed: true),
            onTap: () => context.go('/history?tab=payments'),
          ),
          _SubLine(
            key: const ValueKey('today-payments'),
            label: l.personPayments,
            value: f.money(report.payments.total),
            onTap: () => context.go('/history?tab=payments'),
          ),
          _SubLine(
            key: const ValueKey('today-expenses'),
            label: l.businessExpenses,
            value: f.money(report.expenses.total),
            onTap: () => context.go('/history?tab=expenses'),
          ),
          const Divider(indent: 16, endIndent: 16, color: AppColors.fieldBorder),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: Text(l.netInMinusOut, style: theme.textTheme.titleMedium)),
                AmountText(
                  net.abs(),
                  key: const ValueKey('home-net-cash'),
                  direction: net >= 0 ? MoneyDirection.incoming : MoneyDirection.outgoing,
                  signed: net != 0,
                  style: AppText.amountTile,
                  maxWidthFraction: 0.6,
                ),
              ],
            ),
          ),
          Container(height: 1, color: AppColors.border),
          scope(l.stillToCome, l.soFar),
          _LedgerLine(
            key: const ValueKey('home-outstanding'),
            marker: AppColors.outMarker,
            label: f.digits(l.customersOweCount(owingCustomers)),
            amount: AmountText(s?.outstanding ?? 0, color: AppColors.outInk),
            onTap: () => context.go('/sales'),
          ),
          _LedgerLine(
            key: const ValueKey('home-pending-cheques'),
            marker: AppColors.valueMarker,
            label: f.digits(l.pendingChequesCount(pendingCount)),
            amount: AmountText(s?.pendingCheques ?? 0, direction: MoneyDirection.value),
            onTap: () => context.go('/sales'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Text(l.netCashNote, style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

/// One figure in the ledger card: a marker bar, an optional direction icon,
/// a label and the amount. Tapping opens the entries behind the figure.
class _LedgerLine extends StatelessWidget {
  const _LedgerLine({
    super.key,
    required this.marker,
    required this.label,
    required this.amount,
    this.icon,
    this.iconColor,
    this.note,
    this.onTap,
  });

  final Color marker;
  final String label;
  final Widget amount;
  final IconData? icon;
  final Color? iconColor;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = LedgerStyle.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 2, 16, 2),
        padding: const EdgeInsets.fromLTRB(10, 8, 0, 8),
        decoration: BoxDecoration(border: Border(left: BorderSide(color: marker, width: style.markerWidth))),
        child: Row(
          children: [
            if (icon != null) ...[Icon(icon, size: 20, color: iconColor), const SizedBox(width: 6)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  if (note != null) Text(note!, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            amount,
          ],
        ),
      ),
    );
  }
}

/// An indented line under "Went out": person payments and expenses.
class _SubLine extends StatelessWidget {
  const _SubLine({super.key, required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(56, 2, 16, 4),
        child: Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
            Text(value, style: AppText.amountRow.copyWith(fontSize: 15, color: AppColors.text)),
          ],
        ),
      ),
    );
  }
}

/// The four everyday entries as large tiles, each opening its form directly.
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget tile(String key, IconData icon, String label, String route) => Expanded(
      child: Material(
        color: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          side: BorderSide(color: AppColors.fieldBorder),
        ),
        child: InkWell(
          key: ValueKey(key),
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          onTap: () => context.push<void>(route),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 76),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.seed,
                    child: Icon(icon, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(height: 1.3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Column(
      children: [
        Row(
          children: [
            tile('add-sale-home', Icons.point_of_sale_rounded, l.quickSale, '/sale/new'),
            const SizedBox(width: 10),
            tile('add-incoming-home', Icons.south_west_rounded, l.quickReceive, '/incoming/new'),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            tile('add-expense', Icons.shopping_bag_outlined, l.quickExpense, '/expense/new'),
            const SizedBox(width: 10),
            tile('add-payment', Icons.north_east_rounded, l.quickPersonPayment, '/payment/new'),
          ],
        ),
      ],
    );
  }
}

/// What needs the owner's attention (backup, cheques due) as small chips
/// on one line, so the day's figures stay near the top of the screen.
/// Each chip opens the screen where it can be dealt with.
class _AttentionRow extends ConsumerWidget {
  const _AttentionRow({required this.ledger, required this.day});

  final LedgerSnapshot? ledger;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = context.fmt;
    final chips = <Widget>[];

    // Backup: failed, never done, or changes waiting while signed in.
    final pending = ref.watch(pendingBackupCountProvider).value ?? 0;
    final meta = ref.watch(syncMetadataProvider).value;
    final user = ref.watch(cloudUserProvider).value;
    if (meta != null) {
      final failed = SyncException.decode(meta.lastError) != null && user != null;
      final never = pending > 0 && meta.lastSuccessfulBackupAt == null && meta.lastLocalExportAt == null;
      final waiting = pending > 0 && user != null;
      if (failed || never || waiting) {
        chips.add(
          _AttentionChip(
            key: const ValueKey('backup-attention'),
            icon: failed ? Icons.cloud_off_outlined : Icons.cloud_upload_outlined,
            label: f.digits(
              failed
                  ? l.attentionBackupFailed
                  : never
                  ? l.attentionNotBackedUp
                  : l.attentionBackupPending(pending),
            ),
            semantics: f.digits(failed ? l.backupFailedShort : never ? l.backupNever : l.backupPendingShort(pending)),
            ink: failed ? AppColors.danger : AppColors.warning,
            wash: failed ? AppColors.dangerBg : AppColors.warningBg,
            onTap: () => context.push<void>('/settings/backup'),
          ),
        );
      }
    }

    // Cheques whose date has arrived can be taken to the bank.
    final snapshot = ledger;
    if (snapshot != null) {
      final endOfDay = DateTime(day.year, day.month, day.day, 23, 59, 59);
      final due = snapshot.upcomingCheques().where((c) => !c.cheque.chequeDate.isAfter(endOfDay)).length;
      if (due > 0) {
        chips.add(
          _AttentionChip(
            key: const ValueKey('cheques-due-banner'),
            icon: Icons.event_available_rounded,
            label: f.digits(l.attentionChequesDue(due)),
            semantics: f.digits(l.chequesReachedDate(due)),
            ink: AppColors.valueInk,
            wash: AppColors.valueWash,
            onTap: () => context.go('/sales'),
          ),
        );
      }
    }

    if (chips.isEmpty) return const SizedBox.shrink();
    // Always one line: a single chip keeps its own width; two share the
    // width equally, and a long label wraps inside its chip.
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: chips.length == 1
          ? Align(alignment: AlignmentDirectional.centerStart, child: chips.single)
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < chips.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: chips[i]),
                  ],
                ],
              ),
            ),
    );
  }
}

class _AttentionChip extends StatelessWidget {
  const _AttentionChip({
    super.key,
    required this.icon,
    required this.label,
    required this.semantics,
    required this.ink,
    required this.wash,
    required this.onTap,
  });

  final IconData icon;
  final String label;

  /// The full sentence, read out by TalkBack.
  final String semantics;
  final Color ink;
  final Color wash;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semantics,
      button: true,
      excludeSemantics: true,
      child: Material(
        color: wash,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: ink),
                  const SizedBox(width: 6),
                  Flexible(
                    fit: FlexFit.tight,
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(color: ink, fontWeight: FontWeight.w600),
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
}
