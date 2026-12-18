import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/ledger.dart';
import '../domain/sales_models.dart';

// ---- labels ----

String chequeStatusLabel(ChequeStatus s, AppLocalizations l) => switch (s) {
  ChequeStatus.received => l.chequeReceived,
  ChequeStatus.deposited => l.chequeDeposited,
  ChequeStatus.cleared => l.chequeCleared,
  ChequeStatus.bounced => l.chequeBounced,
  ChequeStatus.cancelled => l.chequeCancelled,
};

/// Text ink for a cheque in this status (amounts and labels).
Color chequeStatusColor(ChequeStatus s) => switch (s) {
  ChequeStatus.received || ChequeStatus.deposited => AppColors.valueInk,
  ChequeStatus.cleared => AppColors.inInk,
  ChequeStatus.bounced => AppColors.outInk,
  ChequeStatus.cancelled => AppColors.textMuted,
};

/// Marker-bar colour for a cheque row.
Color chequeStatusMarker(ChequeStatus s) => switch (s) {
  ChequeStatus.received || ChequeStatus.deposited => AppColors.valueMarker,
  ChequeStatus.cleared => AppColors.inMarker,
  ChequeStatus.bounced => AppColors.outMarker,
  ChequeStatus.cancelled => AppColors.border,
};

Color chequeStatusBg(ChequeStatus s) => switch (s) {
  ChequeStatus.received => AppColors.valueWash,
  ChequeStatus.deposited => AppColors.surface,
  ChequeStatus.cleared => AppColors.inWash,
  ChequeStatus.bounced => AppColors.outWash,
  ChequeStatus.cancelled => AppColors.neutralWash,
};

IconData chequeStatusIcon(ChequeStatus s) => switch (s) {
  ChequeStatus.received => Icons.hourglass_top_rounded,
  ChequeStatus.deposited => Icons.account_balance_outlined,
  ChequeStatus.cleared => Icons.check_rounded,
  ChequeStatus.bounced => Icons.keyboard_return_rounded,
  ChequeStatus.cancelled => Icons.block_rounded,
};

String methodLabel(IncomingMethod m, AppLocalizations l) => switch (m) {
  IncomingMethod.cheque => l.methodCheque,
  IncomingMethod.cash => l.methodCash,
  IncomingMethod.bankTransfer => l.methodBankTransfer,
  IncomingMethod.other => l.methodOther,
};

IconData methodIcon(IncomingMethod m) => switch (m) {
  IncomingMethod.cheque => Icons.edit_note,
  IncomingMethod.cash => Icons.payments_outlined,
  IncomingMethod.bankTransfer => Icons.account_balance_outlined,
  IncomingMethod.other => Icons.more_horiz,
};

/// The four standard units are shown in the owner's language; custom ones as typed.
String unitLabel(String unit, AppLocalizations l) => switch (unit) {
  'KG' => l.unitKg,
  'Quintal' => l.unitQuintal,
  'Metric Ton' => l.unitMetricTon,
  'Sack' => l.unitSack,
  _ => unit,
};

/// Built-in products are shown in the owner's language until renamed.
String productName(Product p, AppLocalizations l) => switch (p.systemKey) {
  'paddy' => l.productPaddy,
  'maize' => l.productMaize,
  'jute' => l.productJute,
  'wheat' => l.productWheat,
  'rice' => l.productRice,
  _ => p.name,
};

/// "2,000 KG × Rs. 35".
String lineText(SaleItem i, Fmt f, AppLocalizations l) =>
    '${f.digits(Qty.format(i.quantityMilli))} ${unitLabel(i.unit, l)} × ${f.money(i.ratePerUnit)}';

// ---- small pieces ----

/// Pending = gold wash, deposited = gold outline, cleared = green wash,
/// bounced = terracotta wash, cancelled = neutral and struck through.
class ChequeStatusPill extends StatelessWidget {
  const ChequeStatusPill(this.status, {super.key});
  final ChequeStatus status;

  @override
  Widget build(BuildContext context) {
    final label = chequeStatusLabel(status, context.l10n);
    final icon = chequeStatusIcon(status);
    return switch (status) {
      ChequeStatus.received => StatusChip.pending(label, icon: icon),
      ChequeStatus.deposited => StatusChip.deposited(label, icon: icon),
      ChequeStatus.cleared => StatusChip.confirmed(label, icon: icon),
      ChequeStatus.bounced => StatusChip.attention(label, icon: icon),
      ChequeStatus.cancelled => StatusChip.neutral(label, icon: icon, struck: true),
    };
  }
}

/// The state of a payment in plain words: "Received" or "Waiting for bank".
class PaymentStatePill extends StatelessWidget {
  const PaymentStatePill(this.state, {super.key});
  final PaymentState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return switch (state) {
      PaymentState.confirmed => StatusChip.confirmed(l.stateConfirmed),
      PaymentState.pending => StatusChip.pending(l.statePending),
      PaymentState.voided => StatusChip.neutral(l.stateNotCounted, icon: Icons.block_rounded),
    };
  }
}

/// Total / paid / waiting cheques / still owed, for a sale or a customer.
class MoneyBreakdown extends StatelessWidget {
  const MoneyBreakdown({
    super.key,
    required this.total,
    required this.paid,
    required this.pending,
    required this.outstanding,
    this.credit = 0,
    this.totalLabel,
  });

  final int total;
  final int paid;
  final int pending;
  final int outstanding;
  final int credit;
  final String? totalLabel;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: StatTile(label: totalLabel ?? l.saleTotal, value: f.money(total), color: AppColors.valueInk),
                ),
                Expanded(
                  child: StatTile(
                    label: l.paidConfirmed,
                    value: f.money(paid),
                    color: AppColors.inInk,
                    icon: Icons.arrow_downward_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    label: l.pendingCheques,
                    value: f.money(pending),
                    color: AppColors.valueInk,
                    icon: Icons.hourglass_top_rounded,
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: l.stillOwed,
                    value: f.money(outstanding),
                    color: outstanding > 0 ? AppColors.outInk : AppColors.inInk,
                    icon: outstanding > 0 ? Icons.priority_high_rounded : Icons.check_rounded,
                  ),
                ),
              ],
            ),
            if (credit > 0) ...[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: StatTile(label: l.customerCredit, value: f.money(credit), color: AppColors.inInk),
              ),
            ],
            if (pending > 0) ...[
              const SizedBox(height: 12),
              Text(l.pendingNotMoneyNote, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

/// A sale: its value is not money yet, so a gold marker and Gold Ink.
class SaleCard extends StatelessWidget {
  const SaleCard({super.key, required this.sale, required this.onTap, this.showCustomer = true});

  final SaleWithDetails sale;
  final VoidCallback onTap;
  final bool showCustomer;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final m = sale.money;
    final paidUp = m.outstanding <= 0;
    return LedgerRow(
      marker: MoneyDirection.value.marker,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  showCustomer ? sale.customer.name : f.date(sale.sale.saleDate),
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              AmountText(sale.sale.totalAmount, direction: MoneyDirection.value),
            ],
          ),
          if (showCustomer) Text(f.date(sale.sale.saleDate), style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          for (final i in sale.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text('${i.productNameSnapshot} · ${lineText(i, f, l)}', style: theme.textTheme.bodyMedium),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (paidUp) StatusChip.confirmed(l.fullyPaid) else StatusChip.owed(l.owedAmount(f.money(m.outstanding))),
              if (m.pending > 0) StatusChip.pending(l.chequeWaitingAmount(f.money(m.pending))),
            ],
          ),
        ],
      ),
    );
  }
}

/// A customer with what they still owe ("लिन बाँकी"), their advance, or a
/// settled mark.
class CustomerCard extends StatelessWidget {
  const CustomerCard({super.key, required this.summary, required this.onTap});

  final CustomerSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final c = summary.customer;
    final owes = summary.outstanding > 0;
    return LedgerRow(
      marker: owes ? MoneyDirection.outgoing.marker : null,
      onTap: onTap,
      child: Row(
        children: [
          InitialAvatar(name: c.name),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.name, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                Text(
                  [f.digits(l.salesCount(summary.saleCount)), if (c.phone != null) c.phone!].join(' · '),
                  style: theme.textTheme.bodySmall,
                ),
                if (c.isArchived || summary.pendingCheques > 0) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (c.isArchived) StatusChip.neutral(l.archived, icon: Icons.inventory_2_outlined),
                      if (summary.pendingCheques > 0)
                        StatusChip.pending(l.chequeWaitingAmount(f.money(summary.pendingCheques))),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (owes) ...[
                Text(l.stillOwed, style: theme.textTheme.bodySmall),
                AmountText(summary.outstanding, color: AppColors.outInk, maxWidthFraction: 0.4),
              ] else if (summary.credit > 0)
                StatusChip.confirmed(l.creditAmount(f.money(summary.credit)), icon: Icons.savings_outlined)
              else
                StatusChip.confirmed(l.settledShort),
            ],
          ),
        ],
      ),
    );
  }
}

/// A cheque: gold while waiting, green once cleared, terracotta if bounced.
class ChequeCard extends StatelessWidget {
  const ChequeCard({super.key, required this.details, required this.onTap});

  final ChequeDetails details;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final c = details.cheque;
    final waiting = c.status == ChequeStatus.received || c.status == ChequeStatus.deposited;
    final today = DateTime.now();
    final due = waiting && !c.chequeDate.isAfter(DateTime(today.year, today.month, today.day, 23, 59, 59));
    return LedgerRow(
      marker: chequeStatusMarker(c.status),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  details.customer.name,
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              AmountText(
                c.chequeAmount,
                color: chequeStatusColor(c.status),
                struck: c.status == ChequeStatus.cancelled,
              ),
            ],
          ),
          Text(
            hasChequeNumber(c.chequeNumber) ? '${c.bankName} · ${l.chequeNo(f.digits(c.chequeNumber))}' : c.bankName,
            style: theme.textTheme.bodyMedium,
          ),
          Text(
            '${l.chequeDateLabel}: ${f.date(c.chequeDate)}  ·  ${l.receivedOn}: ${f.date(c.receivedDate)}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ChequeStatusPill(c.status),
              if (due) StatusChip.attention(l.dateReached, icon: Icons.event_available_rounded),
              if (c.status == ChequeStatus.cleared && c.clearanceDate != null)
                StatusChip.confirmed(l.clearedOn(f.date(c.clearanceDate!)), icon: Icons.event_rounded),
            ],
          ),
        ],
      ),
    );
  }
}

// ---- customer picker ----

/// Bottom sheet to choose a customer; returns the customer ID.
Future<String?> showCustomerPicker(BuildContext context, {String? selectedId, bool includeArchived = false}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, controller) =>
          _CustomerPicker(scroll: controller, selectedId: selectedId, includeArchived: includeArchived),
    ),
  );
}

class _CustomerPicker extends ConsumerStatefulWidget {
  const _CustomerPicker({required this.scroll, this.selectedId, required this.includeArchived});

  final ScrollController scroll;
  final String? selectedId;
  final bool includeArchived;

  @override
  ConsumerState<_CustomerPicker> createState() => _CustomerPickerState();
}

class _CustomerPickerState extends ConsumerState<_CustomerPicker> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _addNew() async {
    final id = await context.push<String>('/customer/new');
    if (id != null && mounted) Navigator.of(context).pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ledger = ref.watch(ledgerProvider);
    final q = _search.text.trim().toLowerCase();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              Expanded(child: Text(l.chooseCustomer, style: Theme.of(context).textTheme.titleLarge)),
              TextButton.icon(
                key: const ValueKey('add-customer-from-picker'),
                onPressed: _addNew,
                icon: const Icon(Icons.person_add_alt_1),
                label: Text(l.addNewCustomer),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: l.searchCustomers, prefixIcon: const Icon(Icons.search)),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ledger.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorView(e),
            data: (snapshot) {
              final list = [
                for (final s in snapshot.customerSummaries())
                  if ((widget.includeArchived || !s.customer.isArchived) &&
                      (q.isEmpty ||
                          s.customer.name.toLowerCase().contains(q) ||
                          (s.customer.phone ?? '').contains(q) ||
                          (s.customer.contactPerson ?? '').toLowerCase().contains(q)))
                    s,
              ];
              if (list.isEmpty) {
                return EmptyState(
                  icon: Icons.storefront_outlined,
                  title: l.noCustomersYet,
                  action: FilledButton.icon(
                    onPressed: _addNew,
                    icon: const Icon(Icons.person_add_alt_1),
                    label: Text(l.addNewCustomer),
                  ),
                );
              }
              return ListView.builder(
                controller: widget.scroll,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final s = list[i];
                  return CustomerCard(summary: s, onTap: () => Navigator.of(context).pop(s.customer.id));
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A tappable box that shows the chosen customer.
class CustomerSelector extends StatelessWidget {
  const CustomerSelector({
    super.key,
    required this.customer,
    required this.onTap,
    this.error = false,
    this.locked = false,
  });

  final Customer? customer;
  final VoidCallback onTap;
  final bool error;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: error ? AppColors.danger : AppColors.fieldBorder, width: error ? 2 : 1),
      ),
      child: InkWell(
        key: const ValueKey('choose-customer'),
        borderRadius: BorderRadius.circular(14),
        onTap: locked ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              if (customer == null)
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.softCream,
                  child: Icon(Icons.storefront_outlined, color: AppColors.text),
                )
              else
                InitialAvatar(name: customer!.name),
              const SizedBox(width: 14),
              Expanded(
                child: customer == null
                    ? Text(
                        l.tapToChooseCustomer,
                        style: theme.textTheme.titleMedium?.copyWith(color: AppColors.textMuted),
                      )
                    : Text(customer!.name, style: theme.textTheme.titleMedium),
              ),
              if (!locked) ...[
                Text(
                  customer == null ? '' : l.change,
                  style: theme.textTheme.labelLarge?.copyWith(color: AppColors.seed),
                ),
                const Icon(Icons.chevron_right),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
