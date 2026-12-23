import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/ledger.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/models/enums.dart';
import '../../sales/domain/sales_models.dart' show Qty;
import '../../sales/presentation/sales_widgets.dart' show unitLabel;
import '../domain/payment_models.dart';
import 'payment_providers.dart';

/// "2,000 KG × NPR 35" with the product name first when there is one.
String _goodsText(Payment p, Fmt f, AppLocalizations l) {
  final line =
      '${f.digits(Qty.format(p.goodsQuantityMilli!))} ${unitLabel(p.goodsUnit!, l)} × ${f.money(p.goodsRate!)}';
  return p.goodsName == null ? line : '${p.goodsName}: $line';
}

class PaymentDetailScreen extends ConsumerWidget {
  const PaymentDetailScreen({super.key, required this.paymentId});
  final String paymentId;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      title: l.deletePaymentTitle,
      message: l.deletePaymentMessage,
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final repo = ref.read(paymentsRepositoryProvider);
    await repo.deletePayment(paymentId);
    if (!context.mounted) return;
    showSnack(
      context,
      l.paymentDeleted,
      action: SnackBarAction(
        label: l.undo,
        textColor: AppColors.surface,
        onPressed: () => repo.restorePayment(paymentId),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final async = ref.watch(paymentProvider(paymentId));
    final row = async.value;

    if (row == null || row.payment.deletedAt != null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.paymentDetails)),
        body: async.isLoading
            ? const Center(child: CircularProgressIndicator())
            : EmptyState(icon: Icons.receipt_long_outlined, title: l.recordNotFound),
      );
    }
    final p = row.payment;
    final person = row.person;

    return Scaffold(
      appBar: AppBar(title: Text(l.paymentDetails)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Money paid out: terracotta and "−", as in every list.
                  AmountText(
                    p.amount,
                    key: const ValueKey('payment-amount'),
                    direction: MoneyDirection.outgoing,
                    signed: true,
                    style: AppText.amountHero,
                    textAlign: TextAlign.center,
                    maxWidthFraction: 0.8,
                  ),
                  const SizedBox(height: 10),
                  TypePill(p.paymentType),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  DetailRow(
                    label: l.paidTo,
                    value: person.name,
                    child: InkWell(
                      onTap: () => context.push<void>('/people/${person.id}'),
                      // The type sits under the name, so a long name keeps the full width.
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(person.name, style: theme.textTheme.titleMedium?.copyWith(color: AppColors.seed)),
                          const SizedBox(height: 6),
                          CategoryPill(person.category),
                        ],
                      ),
                    ),
                  ),
                  const Divider(),
                  DetailRow(label: l.purpose, value: p.purpose),
                  if (p.hasGoods) ...[
                    const Divider(),
                    DetailRow(
                      label: p.paymentType == PaymentType.advance ? l.goodsPromisedTitle : l.goodsBoughtTitle,
                      value: _goodsText(p, f, l),
                    ),
                    const Divider(),
                    DetailRow(
                      label: p.paymentType == PaymentType.advance ? l.goodsAgreedValue : l.goodsValue,
                      value: f.money(p.goodsValue ?? 0),
                    ),
                    if (p.paymentType == PaymentType.advance && (p.goodsValue ?? 0) > p.amount) ...[
                      const Divider(),
                      DetailRow(label: l.goodsAdvanceLeftLabel, value: f.money((p.goodsValue ?? 0) - p.amount)),
                    ],
                  ],
                  const Divider(),
                  DetailRow(label: l.remarks, value: p.remarks ?? '—'),
                  const Divider(),
                  DetailRow(label: l.date, value: f.fullDate(p.paymentDate), secondary: f.secondaryDate(p.paymentDate)),
                  const Divider(),
                  DetailRow(label: l.time, value: f.time(p.paymentDate)),
                  const Divider(),
                  ReferenceRow(p.id),
                  const Divider(),
                  DetailRow(label: l.recordedAt, value: f.dateTime(p.createdAt)),
                  if (p.updatedAt.difference(p.createdAt).inSeconds.abs() > 1) ...[
                    const Divider(),
                    DetailRow(label: l.lastEdited, value: f.dateTime(p.updatedAt)),
                  ],
                  const Divider(),
                  DetailRow(
                    label: l.backupStatus,
                    value: '',
                    child: Align(alignment: Alignment.centerLeft, child: SyncBadge(p.syncStatus)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => context.push<void>('/payment/$paymentId/edit'),
            icon: const Icon(Icons.edit_outlined),
            label: Text(l.edit),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
            ),
            onPressed: () => _delete(context, ref),
            icon: const Icon(Icons.delete_outline),
            label: Text(l.delete),
          ),
        ],
      ),
    );
  }
}
