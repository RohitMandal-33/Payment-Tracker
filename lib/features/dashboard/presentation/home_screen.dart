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

/// Side margin, the same as on every other screen.
const double _margin = 16;

/// आज: where the money stands first, then the main actions, then the detail
/// of the day and recent entries.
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
    final sales = ref.watch(ledgerProvider);
    final ledger = sales.value;
    final recentPayments = ref.watch(recentPaymentsProvider);
    final recentExpenses = ref.watch(recentExpensesProvider);

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            _HomeHeader(
              today: _today,
              alerts: _AttentionRow(ledger: ledger, day: _today),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(_margin, 16, _margin, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  report.when(
                    loading: () => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
                    error: (e, _) =>
                        ErrorView(e, onRetry: () => ref.invalidate(periodReportProvider(DateRange.day(_today)))),
                    // Without the sales records the net would be wrong, so wait.
                    data: (r) => ledger != null
                        ? _MoneyCard(report: r, ledger: ledger, day: _today)
                        : sales.hasError
                        ? ErrorView(sales.error!, onRetry: () => ref.invalidate(ledgerProvider))
                        : const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
                  ),
                  const SizedBox(height: 16),
                  const _QuickActions(),
                  if (report.value case final r? when ledger != null)
                    _TodayDetail(report: r, ledger: ledger, day: _today),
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
                      padding: const EdgeInsets.fromLTRB(_margin, 4, _margin, 8),
                      child: Text(l.noPaymentsToday, style: theme.textTheme.bodyMedium),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: _margin),
                      child: LedgerGroup(
                        margin: EdgeInsets.zero,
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
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _margin),
                child: SectionHeader(
                  l.recentExpenses,
                  trailing: TextButton(onPressed: () => context.go('/history?tab=expenses'), child: Text(l.seeAll)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _margin),
                child: LedgerGroup(
                  margin: EdgeInsets.zero,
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

/// A solid darker-teal inset on the header: settings and the alerts.
class _Inset extends StatelessWidget {
  const _Inset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: LedgerTokens.tealDeep,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

/// Deep teal band with rounded lower corners: the wordmark, today's date
/// in Bikram Sambat with the AD date beneath, settings, and any alerts.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.today, required this.alerts});

  final DateTime today;
  final Widget alerts;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    const cream = LedgerTokens.ledgerCream;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: AppRadius.card),
      child: ColoredBox(
        color: LedgerTokens.forestGreen,
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(_margin, 12, _margin, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.appShortTitle, style: theme.textTheme.headlineSmall?.copyWith(color: cream)),
                              const SizedBox(height: 4),
                              Text(
                                f.fullDate(today),
                                key: const ValueKey('home-date'),
                                style: theme.textTheme.titleMedium?.copyWith(color: cream),
                              ),
                              if (f.secondaryDate(today).isNotEmpty)
                                Text(
                                  f.secondaryDate(today),
                                  style: theme.textTheme.bodyMedium?.copyWith(color: cream.withValues(alpha: 0.85)),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _Inset(
                          child: SizedBox.square(
                            dimension: 48,
                            child: IconButton(
                              key: const ValueKey('open-settings'),
                              tooltip: l.settingsTitle,
                              color: cream,
                              icon: const Icon(Icons.settings_outlined),
                              onPressed: () => context.push<void>('/settings'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    alerts,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Today's net as one large figure, with money in, money out and what
/// customers still owe under it. Only confirmed money enters the net. The eye
/// hides every amount in the app.
class _MoneyCard extends ConsumerWidget {
  const _MoneyCard({required this.report, required this.ledger, required this.day});

  final PeriodReport report;
  final LedgerSnapshot ledger;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final s = ledger.incomingSummary(DateRange.day(day));
    final incoming = s.confirmedIncoming;
    final outgoing = report.outgoing;
    final net = incoming - outgoing;
    final owing = ledger.customerSummaries().where((c) => c.outstanding > 0).length;

    return Container(
      key: const ValueKey('incoming-card'),
      decoration: softSurface(context),
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.netToday, style: theme.textTheme.bodyMedium)),
              IconButton(
                key: const ValueKey('toggle-amounts'),
                tooltip: f.hideAmounts ? l.showAmounts : l.hideAmounts,
                icon: Icon(f.hideAmounts ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 22),
                color: AppColors.seed,
                onPressed: () => ref.read(settingsRepositoryProvider).setHideAmounts(!f.hideAmounts),
              ),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AmountText(
              net.abs(),
              key: const ValueKey('home-net-cash'),
              direction: net >= 0 ? MoneyDirection.incoming : MoneyDirection.outgoing,
              signed: true,
              // The colour would give away the sign of a hidden amount.
              color: f.hideAmounts ? AppColors.text : null,
              style: AppText.amountHero,
              textAlign: TextAlign.start,
              maxWidthFraction: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _MoneyTile(
                      key: const ValueKey('home-confirmed-incoming'),
                      wash: AppColors.inWash,
                      label: l.moneyCameIn,
                      paisa: incoming,
                      direction: MoneyDirection.incoming,
                      onTap: () => context.go('/history?tab=received'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MoneyTile(
                      key: const ValueKey('today-total'),
                      wash: AppColors.outWash,
                      label: l.moneyWentOut,
                      paisa: outgoing,
                      direction: MoneyDirection.outgoing,
                      onTap: () => context.go('/history?tab=payments'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: _PlainLine(
              key: const ValueKey('home-outstanding'),
              icon: Icons.account_balance_wallet_outlined,
              label: f.digits(l.customersOweCount(owing)),
              amount: AmountText(s.outstanding, color: s.outstanding > 0 ? AppColors.outInk : null),
              onTap: () => context.go('/sales'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Money in or out as a small tinted tile. Tapping opens the entries.
class _MoneyTile extends StatelessWidget {
  const _MoneyTile({
    super.key,
    required this.wash,
    required this.label,
    required this.paisa,
    required this.direction,
    required this.onTap,
  });

  final Color wash;
  final String label;
  final int paisa;
  final MoneyDirection direction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: wash,
    borderRadius: AppRadius.controlAll,
    child: InkWell(
      borderRadius: AppRadius.controlAll,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: AmountText(paisa, direction: direction, signed: true, textAlign: TextAlign.start),
            ),
          ],
        ),
      ),
    ),
  );
}

/// What the day's figures are made of, and what is not money yet: the value
/// of goods sold and cheques still waiting.
class _TodayDetail extends StatelessWidget {
  const _TodayDetail({required this.report, required this.ledger, required this.day});

  final PeriodReport report;
  final LedgerSnapshot ledger;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final s = ledger.incomingSummary(DateRange.day(day));
    final pendingCount = ledger.upcomingCheques().length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.todayDetail),
        Container(
          decoration: softSurface(context),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PlainLine(
                key: const ValueKey('today-payments'),
                icon: Icons.groups_outlined,
                label: l.personPayments,
                amount: AmountText(report.payments.total),
                onTap: () => context.go('/history?tab=payments'),
              ),
              _PlainLine(
                key: const ValueKey('today-expenses'),
                icon: Icons.receipt_long_outlined,
                label: l.businessExpenses,
                amount: AmountText(report.expenses.total),
                onTap: () => context.go('/history?tab=expenses'),
              ),
              _PlainLine(
                key: const ValueKey('home-sales-recorded'),
                icon: Icons.point_of_sale_outlined,
                label: l.salesValueLabel,
                amount: AmountText(s.salesRecorded),
                onTap: () => context.go('/history?tab=sales'),
              ),
              _PlainLine(
                key: const ValueKey('home-pending-cheques'),
                icon: Icons.hourglass_top_rounded,
                label: f.digits(l.pendingChequesCount(pendingCount)),
                amount: AmountText(s.pendingCheques),
                onTap: () => context.go('/sales'),
              ),
              const SizedBox(height: 4),
              Text(l.netCashNote, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ],
    );
  }
}

/// A quiet line: an icon, a label and the amount.
class _PlainLine extends StatelessWidget {
  const _PlainLine({super.key, required this.icon, required this.label, required this.amount, this.onTap});

  final IconData icon;
  final String label;
  final Widget amount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: AppRadius.controlAll,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: LedgerStyle.of(context).secondaryText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 8),
          amount,
        ],
      ),
    ),
  );
}

/// The four everyday entries as compact white tiles, two by two. The icon's
/// colour tells them apart: gold sale, green money in, red money out, slate
/// business cost.
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget pair(Widget a, Widget b) => Row(
      children: [
        Expanded(child: a),
        const SizedBox(width: 10),
        Expanded(child: b),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            l.quickActionsTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        pair(
          _ActionButton(
            keyName: 'add-sale-home',
            icon: Icons.point_of_sale_rounded,
            label: l.quickSale,
            hint: l.quickSaleHint,
            color: LedgerTokens.actionGold,
            iconColor: LedgerTokens.ledgerInk,
            route: '/sale/new',
          ),
          _ActionButton(
            keyName: 'add-incoming-home',
            icon: Icons.arrow_downward_rounded,
            label: l.quickReceive,
            hint: l.quickReceiveHint,
            color: AppColors.inMarker,
            route: '/incoming/new',
          ),
        ),
        const SizedBox(height: 10),
        pair(
          _ActionButton(
            keyName: 'add-payment',
            icon: Icons.arrow_upward_rounded,
            label: l.quickPersonPayment,
            hint: l.quickPersonPaymentHint,
            color: AppColors.outInk,
            route: '/payment/new',
          ),
          _ActionButton(
            keyName: 'add-expense',
            icon: Icons.receipt_long_rounded,
            label: l.quickExpense,
            hint: l.quickExpenseHint,
            color: LedgerTokens.actionSlate,
            route: '/expense/new',
          ),
        ),
      ],
    );
  }
}

/// A white tile: a solid round icon and a short name. The longer [hint] is
/// read out by TalkBack and shown on a long press.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.keyName,
    required this.icon,
    required this.label,
    required this.hint,
    required this.color,
    required this.route,
    this.iconColor = Colors.white,
  });

  final String keyName;
  final IconData icon;
  final String label;
  final String hint;
  final Color color;
  final Color iconColor;
  final String route;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: hint,
    excludeFromSemantics: true,
    child: Semantics(
      button: true,
      label: '$label. $hint',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: softSurface(context),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: ValueKey(keyName),
            borderRadius: AppRadius.cardAll,
            onTap: () => context.push<void>(route),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: color,
                    child: Icon(icon, color: iconColor, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(label, style: Theme.of(context).textTheme.titleMedium),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// What needs the owner's attention (backup, cheques due) as a solid
/// inset bar inside the header, so the page below stays calm.
/// Each pill opens the screen where it can be dealt with.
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
            semantics: f.digits(
              failed
                  ? l.backupFailedShort
                  : never
                  ? l.backupNever
                  : l.backupPendingShort(pending),
            ),
            tone: failed ? AppColors.outMarker : LedgerTokens.mint,
            iconColor: failed ? Colors.white : LedgerTokens.mintInk,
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
            tone: LedgerTokens.paperWhite,
            iconColor: LedgerTokens.forestGreen,
            onTap: () => context.go('/sales'),
          ),
        );
      }
    }

    if (chips.isEmpty) return const SizedBox.shrink();
    // One bar: a single alert keeps its own width; two share the
    // bar in halves, split by a hairline.
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: chips.length == 1
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: _Inset(child: chips.single),
            )
          : _Inset(
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < chips.length; i++) ...[
                      if (i > 0)
                        Container(
                          width: 1,
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          color: LedgerTokens.forestGreen,
                        ),
                      Expanded(child: chips[i]),
                    ],
                  ],
                ),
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
    required this.tone,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;

  /// The full sentence, read out by TalkBack.
  final String semantics;
  final Color tone;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semantics,
      button: true,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 7, 10, 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
                  child: Icon(icon, size: 17, color: iconColor),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      label,
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
