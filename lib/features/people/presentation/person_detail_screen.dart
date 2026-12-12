import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/exports/export_builders.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/date_filter.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/export_menu.dart';
import '../../payments/domain/payment_models.dart';
import '../data/people_repository.dart';
import '../../payments/presentation/payment_providers.dart';
import 'people_providers.dart';

/// A person's profile and their own payment ledger.
class PersonDetailScreen extends ConsumerStatefulWidget {
  const PersonDetailScreen({super.key, required this.personId});
  final String personId;

  @override
  ConsumerState<PersonDetailScreen> createState() => _PersonDetailScreenState();
}

class _PersonDetailScreenState extends ConsumerState<PersonDetailScreen> {
  DateSelection _date = const DateSelection.all();
  PaymentType? _type;

  PaymentFilter _filter() => PaymentFilter(
    personId: widget.personId,
    range: _date.resolve(DateTime.now()),
    type: _type,
  );

  Future<void> _archive(Person person, bool archive) async {
    final l = context.l10n;
    await ref.read(peopleRepositoryProvider).setArchived(person.id, archive);
    if (!mounted) return;
    showSnack(context, archive ? l.personArchived(person.name) : l.personUnarchived(person.name));
  }

  Future<void> _delete(Person person) async {
    final l = context.l10n;
    final f = context.fmt;
    final repo = ref.read(peopleRepositoryProvider);
    final all = await ref.read(paymentsRepositoryProvider).getPayments(PaymentFilter(personId: person.id));
    if (!mounted) return;
    final totals = PaymentTotals.from(all);

    if (totals.count == 0) {
      final ok = await confirmDialog(
        context,
        title: l.deletePersonTitle(person.name),
        message: l.deletePersonNoPayments(person.name),
        confirmLabel: l.delete,
        destructive: true,
      );
      if (!ok || !mounted) return;
      await _doDelete(repo, person);
      return;
    }

    final choice = await showDialog<_DeleteChoice>(
      context: context,
      builder: (_) => _DeletePersonDialog(
        person: person,
        message: l.deletePersonHasPayments(person.name, totals.count, f.money(totals.total)),
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case _DeleteChoice.archive:
        await _archive(person, true);
      case _DeleteChoice.delete:
        await _doDelete(repo, person);
      case null:
        break;
    }
  }

  Future<void> _doDelete(PeopleRepository repo, Person person) async {
    final l = context.l10n;
    await repo.deletePerson(person.id);
    if (!mounted) return;
    showSnack(context, '${l.personDeleted(person.name)}. ${l.restoreHint}');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final personAsync = ref.watch(personProvider(widget.personId));
    final person = personAsync.value;
    if (person == null || person.deletedAt != null) {
      return Scaffold(
        appBar: AppBar(),
        body: personAsync.isLoading
            ? const Center(child: CircularProgressIndicator())
            : EmptyState(icon: Icons.person_off_outlined, title: l.recordNotFound),
      );
    }

    final allTime = ref.watch(paymentsProvider(PaymentFilter(personId: person.id)));
    final filtered = ref.watch(paymentsProvider(_filter()));

    return Scaffold(
      appBar: AppBar(
        actions: [
          ExportMenuButton(
            buildDocument: () async {
              final rows = await ref.read(paymentsRepositoryProvider).getPayments(_filter());
              return ExportBuilders(l).personLedger(person, rows, _date.resolve(DateTime.now()));
            },
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'edit':
                  context.push<void>('/people/${person.id}/edit');
                case 'archive':
                  _archive(person, !person.isArchived);
                case 'delete':
                  _delete(person);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: ListTile(leading: const Icon(Icons.edit_outlined), title: Text(l.editPerson))),
              PopupMenuItem(
                value: 'archive',
                child: ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(person.isArchived ? l.unarchivePerson : l.archivePerson),
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: const Icon(Icons.delete_outline, color: AppColors.danger),
                  title: Text(l.deletePerson, style: const TextStyle(color: AppColors.danger)),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: person.isArchived
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push<void>('/payment/new?personId=${person.id}'),
              icon: const Icon(Icons.add),
              label: Text(l.addPayment),
            ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: _Overview(person: person, totals: PaymentTotals.from(allTime.value ?? const [])),
          ),
          if (person.isArchived)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: InfoBanner(message: l.archivedBanner, icon: Icons.inventory_2_outlined),
            ),
          DatePresetChips(value: _date, onChanged: (v) => setState(() => _date = v)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ChoiceChip(label: Text(l.allTypes), selected: _type == null, onSelected: (_) => setState(() => _type = null)),
                const SizedBox(width: 8),
                for (final t in PaymentType.values) ...[
                  ChoiceChip(
                    label: Text(t.label(l)),
                    selected: _type == t,
                    onSelected: (_) => setState(() => _type = _type == t ? null : t),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          filtered.when(
            loading: () => const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator())),
            error: (e, _) => ErrorView(e),
            data: (rows) {
              if (rows.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: EmptyState(icon: Icons.receipt_long_outlined, title: l.noPaymentsInPeriod),
                );
              }
              final totals = PaymentTotals.from(rows);
              final children = <Widget>[];
              DateTime? currentDay;
              for (var i = 0; i < rows.length; i++) {
                final r = rows[i];
                final day = dateOnly(r.payment.paymentDate);
                if (currentDay != day) {
                  currentDay = day;
                  final dayTotal = rows
                      .where((x) => dateOnly(x.payment.paymentDate) == day)
                      .fold<int>(0, (s, x) => s + x.payment.amount);
                  children.add(DateGroupHeader(day: day, total: dayTotal));
                }
                children.add(
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: PaymentCard(
                      row: r,
                      showPerson: false,
                      onTap: () => context.push<void>('/payment/${r.payment.id}'),
                    ),
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: Text(
                      l.filteredTotal(f.money(totals.total)),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.seed),
                    ),
                  ),
                  ...children,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.person, required this.totals});
  final Person person;
  final PaymentTotals totals;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InitialAvatar(
                  name: person.name,
                  color: AppColors.category(person.category),
                  background: AppColors.categoryBg(person.category),
                  size: 60,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(person.name, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 4),
                      CategoryPill(person.category),
                    ],
                  ),
                ),
              ],
            ),
            if (person.phone != null || person.address != null || person.notes != null) ...[
              const SizedBox(height: 12),
              if (person.phone != null) _info(context, Icons.phone_outlined, person.phone!),
              if (person.address != null) _info(context, Icons.place_outlined, person.address!),
              if (person.notes != null) _info(context, Icons.notes_outlined, person.notes!),
            ],
            const Divider(height: 28),
            Row(
              children: [
                Expanded(child: StatTile(label: l.totalPaid, value: f.money(totals.total), color: AppColors.seed)),
                Expanded(child: StatTile(label: l.transactions, value: '${totals.count}')),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: StatTile(label: l.totalAdvance, value: f.money(totals.advance), color: AppColors.advance)),
                Expanded(child: StatTile(label: l.totalNormal, value: f.money(totals.normal), color: AppColors.normal)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(BuildContext context, IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
      ],
    ),
  );
}

enum _DeleteChoice { archive, delete }

/// Explains the consequences, offers archiving first, and requires the name
/// to be typed before a permanent delete.
class _DeletePersonDialog extends StatefulWidget {
  const _DeletePersonDialog({required this.person, required this.message});
  final Person person;
  final String message;

  @override
  State<_DeletePersonDialog> createState() => _DeletePersonDialogState();
}

class _DeletePersonDialogState extends State<_DeletePersonDialog> {
  final _controller = TextEditingController();
  bool _confirming = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _matches => _controller.text.trim().toLowerCase() == widget.person.name.trim().toLowerCase();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.deletePersonTitle(widget.person.name)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.message, style: Theme.of(context).textTheme.bodyLarge),
            if (_confirming) ...[
              const SizedBox(height: 16),
              Text(l.typeNameToConfirm(widget.person.name), style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 8),
              TextField(
                key: const ValueKey('confirm-name'),
                controller: _controller,
                autofocus: true,
                onChanged: (_) => setState(() {}),
              ),
            ],
          ],
        ),
      ),
      actionsOverflowDirection: VerticalDirection.down,
      actionsAlignment: MainAxisAlignment.end,
      actions: [
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, _DeleteChoice.archive),
          icon: const Icon(Icons.inventory_2_outlined),
          label: Text(l.archiveInstead),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: _confirming
              ? (_matches ? () => Navigator.pop(context, _DeleteChoice.delete) : null)
              : () => setState(() => _confirming = true),
          child: Text(l.deleteWithPayments),
        ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
      ],
    );
  }
}
