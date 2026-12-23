import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/exports/export_builders.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/ledger.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/export_menu.dart';
import '../domain/sales_models.dart';
import 'collect_widgets.dart';
import 'sales_widgets.dart';

/// A customer's profile and complete ledger: sales, payments, cheques, balance.
class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({super.key, required this.customerId});
  final String customerId;

  Future<void> _archive(BuildContext context, WidgetRef ref, Customer c, bool archive) async {
    final l = context.l10n;
    await ref.read(customersRepositoryProvider).setArchived(c.id, archive);
    if (context.mounted) showSnack(context, archive ? l.customerArchived(c.name) : l.customerActiveAgain(c.name));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Customer c, CustomerSummary s) async {
    final l = context.l10n;
    final repo = ref.read(customersRepositoryProvider);
    if (s.saleCount > 0 || s.totalSales > 0 || s.confirmed > 0 || s.pendingCheques > 0) {
      // Never silently destroy history: offer archiving instead.
      final ok = await confirmDialog(
        context,
        title: l.cannotDeleteCustomerTitle,
        message: l.cannotDeleteCustomerMessage(c.name),
        confirmLabel: l.archiveCustomer,
      );
      if (ok && context.mounted) await _archive(context, ref, c, true);
      return;
    }
    final ok = await confirmDialog(
      context,
      title: l.deleteCustomerTitle(c.name),
      message: l.deleteCustomerMessage,
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    try {
      await repo.deleteCustomer(c.id);
      if (!context.mounted) return;
      showSnack(context, '${l.customerDeleted(c.name)}. ${l.restoreHint}');
      context.pop();
    } catch (e) {
      if (context.mounted) showSnack(context, errorMessage(e, l), error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final ledgerAsync = ref.watch(ledgerProvider);
    final ledger = ledgerAsync.value;
    final customer = ledger?.customers[customerId];
    if (ledger == null || customer == null || customer.deletedAt != null) {
      return Scaffold(
        appBar: AppBar(),
        body: ledgerAsync.isLoading
            ? const Center(child: CircularProgressIndicator())
            : EmptyState(icon: Icons.storefront_outlined, title: l.recordNotFound),
      );
    }
    final summary = ledger.customerSummary(customer);
    final sales = ledger.saleDetails(customerId: customerId);
    final payments = ledger.paymentsOf(customerId);

    return Scaffold(
      appBar: AppBar(
        title: Text(customer.name),
        actions: [
          ExportMenuButton(
            buildDocument: () async {
              final fresh = await ref.read(salesRepositoryProvider).loadLedger();
              return ExportBuilders(l).customerLedger(fresh, customerId);
            },
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'edit':
                  context.push<void>('/customer/$customerId/edit');
                case 'archive':
                  _archive(context, ref, customer, !customer.isArchived);
                case 'delete':
                  _delete(context, ref, customer, summary);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'edit',
                child: ListTile(leading: const Icon(Icons.edit_outlined), title: Text(l.editCustomer)),
              ),
              PopupMenuItem(
                value: 'archive',
                child: ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(customer.isArchived ? l.unarchiveCustomer : l.archiveCustomer),
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: const Icon(Icons.delete_outline, color: AppColors.danger),
                  title: Text(l.deleteCustomer, style: const TextStyle(color: AppColors.danger)),
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          if (customer.isArchived)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InfoBanner(message: l.customerArchivedBanner, icon: Icons.inventory_2_outlined),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (customer.contactPerson != null) _Line(Icons.person_outline, customer.contactPerson!),
                  if (customer.phone != null) _Line(Icons.phone_outlined, customer.phone!),
                  if (customer.address != null) _Line(Icons.place_outlined, customer.address!),
                  if (customer.notes != null) _Line(Icons.notes_outlined, customer.notes!),
                  _Line(Icons.event_outlined, l.customerSince(f.date(customer.createdAt))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (summary.outstanding > 0) ...[CollectCard(summary: summary), const SizedBox(height: 12)],
          MoneyBreakdown(
            total: summary.totalSales,
            paid: summary.confirmed,
            pending: summary.pendingCheques,
            outstanding: summary.outstanding,
            credit: summary.credit,
            totalLabel: l.totalSales,
            showOutstanding: summary.outstanding <= 0,
          ),
          if (!customer.isArchived) ...[
            const SizedBox(height: 12),
            // Stacked, so each label fits on one line in English and Nepali.
            FilledButton.icon(
              key: const ValueKey('customer-record-sale'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: () => context.push<void>('/sale/new?customerId=$customerId'),
              icon: const Icon(Icons.point_of_sale),
              label: Text(l.recordSale),
            ),
            // While money is owed, the card above has the receive button.
            if (summary.outstanding <= 0) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const ValueKey('customer-record-payment'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () => context.push<void>('/incoming/new?customerId=$customerId'),
                icon: const Icon(Icons.payments_outlined),
                label: Text(l.recordIncomingPayment),
              ),
            ],
          ],
          if (summary.products.isNotEmpty) ...[
            SectionHeader(l.productsBought),
            Card(
              child: Column(
                children: [
                  for (final p in summary.products)
                    ListTile(
                      title: Text(p.name),
                      subtitle: Text('${f.digits(Qty.format(p.quantityMilli))} ${unitLabel(p.unit, l)}'),
                      trailing: Text(f.money(p.amount), style: theme.textTheme.titleSmall),
                    ),
                ],
              ),
            ),
          ],
          SectionHeader(l.salesHistory),
          if (sales.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l.noSalesYet, style: theme.textTheme.bodyMedium),
            )
          else
            LedgerGroup(
              margin: const EdgeInsets.symmetric(vertical: 4),
              children: [
                for (final s in sales)
                  SaleCard(sale: s, showCustomer: false, onTap: () => context.push<void>('/sale/${s.sale.id}')),
              ],
            ),
          SectionHeader(l.paymentsReceivedHistory),
          if (payments.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l.noIncomingYet, style: theme.textTheme.bodyMedium),
            )
          else
            LedgerGroup(
              margin: const EdgeInsets.symmetric(vertical: 4),
              separate: true,
              children: [
                for (final p in payments)
                  IncomingPaymentTile(record: p, onTap: () => context.push<void>('/incoming/${p.payment.id}')),
              ],
            ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
      ],
    ),
  );
}

/// One received payment in a list: "+" and green once the money is
/// confirmed, plain while a cheque waits, struck through if not counted.
class IncomingPaymentTile extends StatelessWidget {
  const IncomingPaymentTile({
    super.key,
    required this.record,
    required this.onTap,
    this.showCustomer = false,
    this.customerName,
  });

  final PaymentRecord record;
  final VoidCallback onTap;
  final bool showCustomer;
  final String? customerName;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final p = record.payment;
    final c = record.cheque;
    final direction = switch (record.state) {
      PaymentState.confirmed => MoneyDirection.incoming,
      PaymentState.pending => MoneyDirection.value,
      PaymentState.voided => MoneyDirection.neutral,
    };
    return LedgerRow(
      tint: direction == MoneyDirection.incoming ? AppColors.inTint : null,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showCustomer && customerName != null)
            InitialAvatar(name: customerName!, size: 40)
          else
            CircleAvatar(
              radius: 20,
              backgroundColor: direction == MoneyDirection.incoming ? Colors.white : AppColors.softCream,
              child: Icon(methodIcon(p.method), color: AppColors.text, size: 22),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The amount shares the title line, so the details and the
                // status below have the full width on narrow phones.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        showCustomer && customerName != null ? customerName! : methodLabel(p.method, l),
                        style: theme.textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AmountText(
                      record.amount,
                      direction: direction,
                      signed: direction == MoneyDirection.incoming,
                      struck: record.state == PaymentState.voided,
                    ),
                  ],
                ),
                Text(
                  [
                    if (showCustomer) methodLabel(p.method, l),
                    if (c != null)
                      hasChequeNumber(c.chequeNumber)
                          ? '${c.bankName} · ${l.chequeNo(f.digits(c.chequeNumber))}'
                          : c.bankName,
                    f.date(p.paymentDate),
                  ].join(' · '),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                if (c != null) ChequeStatusPill(c.status) else PaymentStatePill(record.state),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
