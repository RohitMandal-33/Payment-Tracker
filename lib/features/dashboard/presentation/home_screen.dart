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

/// Side margin of the Home screen.
const double _margin = 20;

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
            _HomeHeader(
              today: _today,
              alerts: _AttentionRow(ledger: ledger, day: _today),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(_margin, 24, _margin, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The everyday actions come first, where the thumb finds them.
                  const _QuickActions(),
                  const SizedBox(height: 28),
                  report.when(
                    loading: () => const SizedBox(height: 240, child: Center(child: CircularProgressIndicator())),
                    error: (e, _) =>
                        ErrorView(e, onRetry: () => ref.invalidate(periodReportProvider(DateRange.day(_today)))),
                    data: (r) => _TodayLedgerCard(report: r, ledger: ledger, day: _today),
                  ),
                  const SizedBox(height: 8),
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
                      padding: const EdgeInsets.fromLTRB(_margin + 4, 4, _margin, 8),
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
  const _Inset({required this.child, this.radius = 22});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => Material(
    color: LedgerTokens.tealDeep,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(radius))),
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
    final english = Localizations.localeOf(context).languageCode == 'en';
    const cream = LedgerTokens.ledgerCream;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: ColoredBox(
        color: LedgerTokens.forestGreen,
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(_margin, 12, 16, 22),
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
                              Text(
                                l.appShortTitle,
                                style: english
                                    ? const TextStyle(
                                        fontFamily: AppFonts.display,
                                        fontSize: 28,
                                        height: 36 / 28,
                                        color: cream,
                                      )
                                    : theme.textTheme.displaySmall?.copyWith(color: cream),
                              ),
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
                          radius: 24,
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

/// आजको हिसाब: one hero figure (the net of confirmed money), then soft
/// tiles for what came in, what went out and the value of goods sold.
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
    final style = LedgerStyle.of(context);
    final s = ledger?.incomingSummary(DateRange.day(day));
    final incoming = s?.confirmedIncoming ?? 0;
    final outgoing = report.outgoing;
    final net = incoming - outgoing;
    final owingCustomers = ledger == null ? 0 : ledger!.customerSummaries().where((c) => c.outstanding > 0).length;
    final pendingCount = ledger?.upcomingCheques().length ?? 0;

    return Container(
      key: const ValueKey('incoming-card'),
      decoration: softSurface(context, radius: 24),
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.todaysAccount, style: theme.textTheme.titleLarge)),
              _ScopeTag(l.today),
            ],
          ),
          const SizedBox(height: 16),
          Text(l.netInMinusOut, style: theme.textTheme.bodyMedium?.copyWith(color: style.secondaryText)),
          const SizedBox(height: 2),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AmountText(
              net.abs(),
              key: const ValueKey('home-net-cash'),
              direction: net >= 0 ? MoneyDirection.incoming : MoneyDirection.outgoing,
              signed: net != 0,
              style: AppText.amountHero,
              textAlign: TextAlign.start,
              maxWidthFraction: 0.8,
            ),
          ),
          const SizedBox(height: 16),
          _MoneyTile(
            key: const ValueKey('home-confirmed-incoming'),
            wash: AppColors.inWash,
            accent: AppColors.inMarker,
            icon: Icons.arrow_downward_rounded,
            label: l.moneyCameIn,
            amount: AmountText(incoming, direction: MoneyDirection.incoming, signed: true),
            onTap: () => context.go('/history?tab=received'),
          ),
          const SizedBox(height: 8),
          _MoneyTile(
            key: const ValueKey('today-total'),
            wash: AppColors.outWash,
            accent: AppColors.outMarker,
            icon: Icons.arrow_upward_rounded,
            label: l.moneyWentOut,
            amount: AmountText(outgoing, direction: MoneyDirection.outgoing, signed: true),
            onTap: () => context.go('/history?tab=payments'),
            details: [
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
            ],
          ),
          const SizedBox(height: 8),
          _MoneyTile(
            key: const ValueKey('home-sales-recorded'),
            wash: AppColors.valueWash,
            accent: AppColors.valueMarker,
            iconColor: LedgerTokens.ledgerInk,
            icon: Icons.point_of_sale_rounded,
            label: l.salesValueLabel,
            note: l.salesValueNote,
            amount: AmountText(s?.salesRecorded ?? 0, direction: MoneyDirection.value),
            onTap: () => context.go('/history?tab=sales'),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(child: Text(l.stillToCome, style: theme.textTheme.titleSmall)),
              _ScopeTag(l.soFar),
            ],
          ),
          const SizedBox(height: 6),
          _PlainLine(
            key: const ValueKey('home-outstanding'),
            dot: AppColors.outMarker,
            label: f.digits(l.customersOweCount(owingCustomers)),
            amount: AmountText(s?.outstanding ?? 0, color: AppColors.outInk),
            onTap: () => context.go('/sales'),
          ),
          _PlainLine(
            key: const ValueKey('home-pending-cheques'),
            dot: AppColors.valueMarker,
            label: f.digits(l.pendingChequesCount(pendingCount)),
            amount: AmountText(s?.pendingCheques ?? 0, direction: MoneyDirection.value),
            onTap: () => context.go('/sales'),
          ),
          const SizedBox(height: 10),
          Text(l.netCashNote, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// A small rounded tag naming the period a block covers.
class _ScopeTag extends StatelessWidget {
  const _ScopeTag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: const BoxDecoration(
      color: LedgerTokens.neutralWash,
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
    child: Text(text, style: Theme.of(context).textTheme.labelMedium),
  );
}

/// One figure as a soft tinted tile: a round icon, a label and the amount.
/// Tapping opens the entries behind the figure.
class _MoneyTile extends StatelessWidget {
  const _MoneyTile({
    super.key,
    required this.wash,
    required this.accent,
    required this.icon,
    required this.label,
    required this.amount,
    this.iconColor = Colors.white,
    this.note,
    this.details = const [],
    this.onTap,
  });

  final Color wash;
  final Color accent;
  final IconData icon;
  final Color iconColor;
  final String label;
  final String? note;
  final Widget amount;
  final List<Widget> details;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const r = BorderRadius.all(Radius.circular(16));
    return Material(
      color: wash.withValues(alpha: 0.7),
      borderRadius: r,
      child: InkWell(
        borderRadius: r,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                    child: Icon(icon, size: 19, color: iconColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text(label, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600))],
                    ),
                  ),
                  const SizedBox(width: 8),
                  amount,
                ],
              ),
              if (note != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(note!, style: theme.textTheme.bodySmall),
                ),
              if (details.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 4),
                  child: Divider(height: 1, color: accent.withValues(alpha: 0.25)),
                ),
                ...details,
              ],
            ],
          ),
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
        padding: const EdgeInsets.symmetric(vertical: 4),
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

/// A quiet line in "Still to come": a coloured dot, a label and the amount.
class _PlainLine extends StatelessWidget {
  const _PlainLine({super.key, required this.dot, required this.label, required this.amount, this.onTap});

  final Color dot;
  final String label;
  final Widget amount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: const BorderRadius.all(Radius.circular(10)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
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

/// The four everyday entries as large solid buttons. Each colour says how
/// its money reads in the ledger: gold sales value, teal money in,
/// terracotta money paid out, slate business costs.
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget pair(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: a),
          const SizedBox(width: 12),
          Expanded(child: b),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12, left: 4),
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
            background: LedgerTokens.actionGold,
            foreground: LedgerTokens.ledgerInk,
            route: '/sale/new',
          ),
          _ActionButton(
            keyName: 'add-incoming-home',
            icon: Icons.arrow_downward_rounded,
            label: l.quickReceive,
            hint: l.quickReceiveHint,
            background: LedgerTokens.forestGreen,
            foreground: Colors.white,
            route: '/incoming/new',
          ),
        ),
        const SizedBox(height: 12),
        pair(
          _ActionButton(
            keyName: 'add-payment',
            icon: Icons.arrow_upward_rounded,
            label: l.quickPersonPayment,
            hint: l.quickPersonPaymentHint,
            background: LedgerTokens.actionTerracotta,
            foreground: Colors.white,
            route: '/payment/new',
          ),
          _ActionButton(
            keyName: 'add-expense',
            icon: Icons.receipt_long_rounded,
            label: l.quickExpense,
            hint: l.quickExpenseHint,
            background: LedgerTokens.actionSlate,
            foreground: Colors.white,
            route: '/expense/new',
          ),
        ),
      ],
    );
  }
}

/// A solid button: one flat fill, a round icon, a bold name and a hint.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.keyName,
    required this.icon,
    required this.label,
    required this.hint,
    required this.background,
    required this.foreground,
    required this.route,
  });

  final String keyName;
  final IconData icon;
  final String label;
  final String hint;
  final Color background;
  final Color foreground;
  final String route;

  static const _radius = BorderRadius.all(Radius.circular(22));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = background == LedgerTokens.paperWhite;
    return Semantics(
      button: true,
      label: '$label. $hint',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: _radius, boxShadow: softShadow),
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: _radius,
            side: light ? const BorderSide(color: LedgerTokens.paperLines) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey(keyName),
            onTap: () => context.push<void>(route),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 112),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: light ? LedgerTokens.softCream : foreground.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: foreground, size: 20),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(hint, style: theme.textTheme.bodySmall?.copyWith(color: foreground, height: 1.35)),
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
              radius: 18,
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
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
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
