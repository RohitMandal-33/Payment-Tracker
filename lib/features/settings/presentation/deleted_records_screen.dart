import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../expenses/presentation/expense_providers.dart';
import '../../payments/presentation/payment_providers.dart';
import '../../people/presentation/people_providers.dart';
import '../../sales/presentation/sales_widgets.dart';

/// Deleted people, payments and expenses. Nothing here counts in any total,
/// and everything can be restored.
class DeletedRecordsScreen extends ConsumerWidget {
  const DeletedRecordsScreen({super.key});

  Future<void> _run(BuildContext context, Future<void> Function() action) async {
    final l = context.l10n;
    try {
      await action();
      if (context.mounted) showSnack(context, l.restored);
    } catch (e) {
      if (context.mounted) showSnack(context, errorMessage(e, l), error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final people = ref.watch(deletedPeopleProvider).value ?? const [];
    final payments = ref.watch(deletedPaymentsProvider).value ?? const [];
    final expenses = ref.watch(deletedExpensesProvider).value ?? const [];
    final sales = ref.watch(_deletedSalesProvider).value ?? const [];
    final incoming = ref.watch(_deletedIncomingProvider).value ?? const [];
    final customers = ref.watch(_deletedCustomersProvider).value ?? const [];
    final empty = people.isEmpty &&
        payments.isEmpty &&
        expenses.isEmpty &&
        sales.isEmpty &&
        incoming.isEmpty &&
        customers.isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l.deletedRecordsTitle)),
      body: empty
          ? EmptyState(icon: Icons.delete_sweep_outlined, title: l.nothingDeleted, message: l.deletedRecordsHint)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              children: [
                Text(l.deletedRecordsHint, style: theme.textTheme.bodyMedium),
                if (people.isNotEmpty) SectionHeader(l.peopleTitle),
                for (final p in people)
                  Card(
                    child: ListTile(
                      leading: InitialAvatar(
                        name: p.name,
                        color: theme.colorScheme.primary,
                        background: theme.colorScheme.primaryContainer,
                      ),
                      title: Text(p.name),
                      subtitle: Text('${p.category.label(l)} · ${l.deletedOn(f.date(p.deletedAt!))}'),
                      trailing: TextButton(
                        onPressed: () => _run(context, () => ref.read(peopleRepositoryProvider).restorePerson(p.id)),
                        child: Text(l.restore),
                      ),
                    ),
                  ),
                if (payments.isNotEmpty) SectionHeader(l.tabPayments),
                for (final r in payments)
                  Card(
                    child: ListTile(
                      title: Text('${r.person.name} · ${f.money(r.payment.amount)}'),
                      subtitle: Text('${r.payment.purpose}\n${l.deletedOn(f.date(r.payment.deletedAt!))}'),
                      isThreeLine: true,
                      trailing: TextButton(
                        onPressed: () => _run(context, () => ref.read(paymentsRepositoryProvider).restorePayment(r.payment.id)),
                        child: Text(l.restore),
                      ),
                    ),
                  ),
                if (expenses.isNotEmpty) SectionHeader(l.tabExpenses),
                for (final r in expenses)
                  Card(
                    child: ListTile(
                      title: Text('${r.expense.description} · ${f.money(r.expense.amount)}'),
                      subtitle: Text('${expenseCategoryName(r.category, l)}\n${l.deletedOn(f.date(r.expense.deletedAt!))}'),
                      isThreeLine: true,
                      trailing: TextButton(
                        onPressed: () => _run(context, () => ref.read(expensesRepositoryProvider).restoreExpense(r.expense.id)),
                        child: Text(l.restore),
                      ),
                    ),
                  ),
                if (customers.isNotEmpty) SectionHeader(l.tabCustomers),
                for (final c in customers)
                  Card(
                    child: ListTile(
                      title: Text(c.name),
                      subtitle: Text(l.deletedOn(f.date(c.deletedAt!))),
                      trailing: TextButton(
                        onPressed: () => _run(context, () => ref.read(customersRepositoryProvider).restoreCustomer(c.id)),
                        child: Text(l.restore),
                      ),
                    ),
                  ),
                if (sales.isNotEmpty) SectionHeader(l.tabSales),
                for (final (sale, customer) in sales)
                  Card(
                    child: ListTile(
                      title: Text('${customer.name} · ${f.money(sale.totalAmount)}'),
                      subtitle: Text('${f.date(sale.saleDate)}\n${l.deletedOn(f.date(sale.deletedAt!))}'),
                      isThreeLine: true,
                      trailing: TextButton(
                        onPressed: () => _run(context, () => ref.read(salesRepositoryProvider).restoreSale(sale.id)),
                        child: Text(l.restore),
                      ),
                    ),
                  ),
                if (incoming.isNotEmpty) SectionHeader(l.paymentsReceivedHistory),
                for (final (payment, customer) in incoming)
                  Card(
                    child: ListTile(
                      title: Text('${customer.name} · ${f.money(payment.amount)}'),
                      subtitle: Text('${methodLabel(payment.method, l)}\n${l.deletedOn(f.date(payment.deletedAt!))}'),
                      isThreeLine: true,
                      trailing: TextButton(
                        onPressed: () => _run(context, () => ref.read(salesRepositoryProvider).restorePayment(payment.id)),
                        child: Text(l.restore),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

final _deletedSalesProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(salesRepositoryProvider).watchDeletedSales(),
);
final _deletedIncomingProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(salesRepositoryProvider).watchDeletedPayments(),
);
final _deletedCustomersProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(customersRepositoryProvider).watchDeleted(),
);
