import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/exports/export_builders.dart';
import '../../../core/exports/export_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/ledger.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/export_menu.dart';
import '../domain/sales_models.dart';
import 'audit_trail.dart';
import 'customer_detail_screen.dart';
import 'sales_widgets.dart';
import '../../../core/utils/ref_code.dart';

class SaleDetailScreen extends ConsumerWidget {
  const SaleDetailScreen({super.key, required this.saleId});
  final String saleId;

  Future<void> _delete(BuildContext context, WidgetRef ref, SaleWithDetails d) async {
    final l = context.l10n;
    final f = context.fmt;
    final ok = await confirmDialog(
      context,
      title: l.deleteSaleTitle,
      message: l.deleteSaleMessage(d.customer.name, f.money(d.sale.totalAmount)),
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(salesRepositoryProvider).deleteSale(saleId);
      if (!context.mounted) return;
      showSnack(context, '${l.saleDeleted}. ${l.restoreHint}');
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
    final d = ledger?.sale(saleId);
    if (ledger == null || d == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ledgerAsync.isLoading
            ? const Center(child: CircularProgressIndicator())
            : EmptyState(icon: Icons.point_of_sale, title: l.recordNotFound),
      );
    }
    final m = d.money;
    final payments = [
      for (final p in ledger.paymentsOf(d.customer.id))
        if (p.allocations.any((a) => a.saleId == saleId)) p,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(l.saleDetails),
        actions: [
          IconButton(
            key: const ValueKey('edit-sale'),
            tooltip: l.editSale,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push<void>('/sale/$saleId/edit'),
          ),
          IconButton(
            key: const ValueKey('delete-sale'),
            tooltip: l.deleteSale,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, ref, d),
          ),
        ],
      ),
      floatingActionButton: m.open > 0
          ? SolidFab(
              key: const ValueKey('sale-record-payment'),
              onPressed: () => context.push<void>('/incoming/new?customerId=${d.customer.id}&saleId=$saleId'),
              icon: Icons.arrow_downward_rounded,
              label: l.recordPaymentOrCheque,
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          Card(
            child: ListTile(
              leading: InitialAvatar(name: d.customer.name),
              title: Text(d.customer.name, style: theme.textTheme.titleMedium),
              subtitle: Text('${f.fullDateBoth(d.sale.saleDate)}\n${l.referenceNo} ${refCode(d.sale.id)}'),
              isThreeLine: true,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push<void>('/customer/${d.customer.id}'),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (final i in d.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(i.productNameSnapshot, style: theme.textTheme.titleMedium),
                                Text(lineText(i, f, l), style: theme.textTheme.bodyMedium),
                              ],
                            ),
                          ),
                          Text(f.money(i.lineTotal), style: theme.textTheme.titleMedium),
                        ],
                      ),
                    ),
                  const Divider(),
                  Row(
                    children: [
                      Expanded(child: Text(l.grandTotal, style: theme.textTheme.titleMedium)),
                      Text(
                        f.money(d.sale.totalAmount),
                        key: const ValueKey('sale-total'),
                        style: AppText.amountTile.copyWith(color: AppColors.text, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  if (d.sale.remarks != null) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(d.sale.remarks!, style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          PaidProgress(money: m),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const ValueKey('share-receipt'),
            onPressed: () => runExport(
              context,
              ref,
              build: () async => ExportBuilders(l).saleReceipt(d, payments),
              format: ExportFormat.pdf,
            ),
            icon: const Icon(Icons.ios_share),
            label: Text(l.shareReceipt),
          ),
          SectionHeader(l.paymentsForThisSale),
          if (payments.isEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(l.noPaymentsForSale, style: theme.textTheme.bodyMedium),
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
          AuditTrail(recordIds: [saleId]),
        ],
      ),
    );
  }
}
