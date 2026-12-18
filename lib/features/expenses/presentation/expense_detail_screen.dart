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
import '../../../shared/widgets/ledger.dart';
import '../../../shared/widgets/dialogs.dart';
import 'expense_providers.dart';

class ExpenseDetailScreen extends ConsumerWidget {
  const ExpenseDetailScreen({super.key, required this.expenseId});
  final String expenseId;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      title: l.deleteExpenseTitle,
      message: l.deleteExpenseMessage,
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final repo = ref.read(expensesRepositoryProvider);
    await repo.deleteExpense(expenseId);
    if (!context.mounted) return;
    showSnack(
      context,
      l.expenseDeleted,
      action: SnackBarAction(label: l.undo, textColor: Colors.white, onPressed: () => repo.restoreExpense(expenseId)),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final async = ref.watch(expenseProvider(expenseId));
    final row = async.value;

    if (row == null || row.expense.deletedAt != null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.expenseDetails)),
        body: async.isLoading
            ? const Center(child: CircularProgressIndicator())
            : EmptyState(icon: Icons.receipt_long_outlined, title: l.recordNotFound),
      );
    }
    final e = row.expense;

    return Scaffold(
      appBar: AppBar(title: Text(l.expenseDetails)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.softCream,
                    child: Icon(expenseIcon(row.category.iconKey), color: AppColors.text, size: 30),
                  ),
                  const SizedBox(height: 12),
                  AmountText(
                    e.amount,
                    direction: MoneyDirection.outgoing,
                    signed: true,
                    showIcon: true,
                    style: AppText.amountHero,
                    textAlign: TextAlign.center,
                    maxWidthFraction: 0.85,
                  ),
                  const SizedBox(height: 6),
                  Text(expenseCategoryName(row.category, l), style: theme.textTheme.titleMedium),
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
                  DetailRow(label: l.description, value: e.description),
                  const Divider(),
                  DetailRow(label: l.vendor, value: e.vendorName ?? '—'),
                  const Divider(),
                  DetailRow(label: l.remarks, value: e.remarks ?? '—'),
                  const Divider(),
                  DetailRow(label: l.date, value: f.fullDate(e.expenseDate), secondary: f.secondaryDate(e.expenseDate)),
                  const Divider(),
                  DetailRow(label: l.time, value: f.time(e.expenseDate)),
                  const Divider(),
                  ReferenceRow(e.id),
                  const Divider(),
                  DetailRow(label: l.recordedAt, value: f.dateTime(e.createdAt)),
                  if (e.updatedAt.difference(e.createdAt).inSeconds.abs() > 1) ...[
                    const Divider(),
                    DetailRow(label: l.lastEdited, value: f.dateTime(e.updatedAt)),
                  ],
                  const Divider(),
                  DetailRow(
                    label: l.backupStatus,
                    value: '',
                    child: Align(alignment: Alignment.centerLeft, child: SyncBadge(e.syncStatus)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => context.push<void>('/expense/$expenseId/edit'),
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
