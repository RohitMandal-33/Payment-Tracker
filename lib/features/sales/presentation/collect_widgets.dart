import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/exports/export_builders.dart';
import '../../../core/exports/export_service.dart';
import '../../../core/utils/contact_launcher.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/export_menu.dart';
import '../../../shared/widgets/ledger.dart';
import '../domain/sales_models.dart';

/// Asks for a day and sets the reminder on [recordId]. [suggested] is the day
/// shown first; a day that has passed becomes tomorrow.
Future<void> pickReminder(
  BuildContext context,
  WidgetRef ref, {
  required String recordId,
  required ReminderKind kind,
  DateTime? suggested,
}) async {
  final l = context.l10n;
  final f = context.fmt;
  final today = dateOnly(DateTime.now());
  // Reminders are shown at 9 in the morning, so today's has already gone.
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  final last = DateTime(today.year + 2, today.month, today.day);
  var first = suggested ?? tomorrow;
  if (first.isBefore(tomorrow)) first = tomorrow;
  if (first.isAfter(last)) first = last;
  final day = await showDatePicker(
    context: context,
    initialDate: dateOnly(first),
    firstDate: tomorrow,
    lastDate: last,
    helpText: l.reminderPickDate,
  );
  if (day == null || !context.mounted) return;
  await ref.read(remindersRepositoryProvider).set(recordId, kind, day);
  final allowed = await ref.read(reminderServiceProvider).requestPermissionOrOpenSettings();
  if (!context.mounted) return;
  if (allowed) {
    showSnack(context, l.reminderSaved(f.date(day)));
  } else {
    showSnack(context, l.notificationsBlocked, error: true);
  }
}

/// "Reminder: 29 Mangsir 2083, 9 AM ×". Nothing when no reminder is set.
class ReminderLine extends ConsumerWidget {
  const ReminderLine({super.key, required this.recordId, this.onTap});

  final String recordId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminder = ref.watch(remindersProvider).value?[recordId];
    if (reminder == null) return const SizedBox.shrink();
    final l = context.l10n;
    return Row(
      key: const ValueKey('reminder-line'),
      children: [
        const Icon(Icons.notifications_active_outlined, size: 20, color: AppColors.seed),
        const SizedBox(width: 8),
        Expanded(
          child: InkWell(
            onTap: onTap,
            child: Text(
              l.reminderFor(context.fmt.date(reminder.remindOn)),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('reminder-remove'),
          tooltip: l.reminderRemove,
          icon: const Icon(Icons.close_rounded, size: 20),
          onPressed: () async {
            await ref.read(remindersRepositoryProvider).clear(recordId);
            if (context.mounted) showSnack(context, l.reminderRemoved);
          },
        ),
      ],
    );
  }
}

/// What a customer still owes, with every way to collect it: call, message,
/// send the statement, set a reminder, or record the payment.
class CollectCard extends ConsumerWidget {
  const CollectCard({super.key, required this.summary});

  final CustomerSummary summary;

  /// The customer's number, or a prompt to add one.
  String? _number(BuildContext context) {
    final c = summary.customer;
    final number = ContactLauncher.firstNumber(c.phone);
    if (number == null) {
      final router = GoRouter.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(context.l10n.phoneNeeded(c.name)),
            action: SnackBarAction(
              label: context.l10n.add,
              onPressed: () => router.push<void>('/customer/${c.id}/edit'),
            ),
          ),
        );
    }
    return number;
  }

  Future<void> _contact(BuildContext context, Future<bool> Function(String number) open) async {
    final number = _number(context);
    if (number == null) return;
    final opened = await open(number);
    if (!opened && context.mounted) showSnack(context, context.l10n.noAppForThat, error: true);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = summary.customer;
    final launcher = ref.read(contactLauncherProvider);
    void remind() => pickReminder(
      context,
      ref,
      recordId: c.id,
      kind: ReminderKind.customer,
      suggested: ref.read(remindersProvider).value?[c.id]?.remindOn,
    );
    return Card(
      key: const ValueKey('collect-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.stillOwed, style: Theme.of(context).textTheme.bodyMedium),
            AmountText(
              summary.outstanding,
              style: AppText.amountHero,
              color: AppColors.outInk,
              textAlign: TextAlign.start,
              maxWidthFraction: 0.8,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: RoundAction(
                    key: const ValueKey('collect-call'),
                    icon: Icons.phone_outlined,
                    label: l.callAction,
                    onTap: () => _contact(context, launcher.dial),
                  ),
                ),
                Expanded(
                  child: RoundAction(
                    key: const ValueKey('collect-message'),
                    icon: Icons.sms_outlined,
                    label: l.messageAction,
                    // The customer must see the amount, even while it is hidden here.
                    onTap: () => _contact(
                      context,
                      (number) => launcher.message(
                        number,
                        l.dueMessage(c.name, context.fmt.revealed.money(summary.outstanding)),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: RoundAction(
                    key: const ValueKey('collect-statement'),
                    icon: Icons.description_outlined,
                    label: l.statementAction,
                    onTap: () => runExport(
                      context,
                      ref,
                      build: () async =>
                          ExportBuilders(l).customerLedger(await ref.read(salesRepositoryProvider).loadLedger(), c.id),
                      format: ExportFormat.pdf,
                    ),
                  ),
                ),
                Expanded(
                  child: RoundAction(
                    key: const ValueKey('collect-remind'),
                    icon: Icons.notifications_none_rounded,
                    label: l.remindAction,
                    onTap: remind,
                  ),
                ),
              ],
            ),
            ReminderLine(recordId: c.id, onTap: remind),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const ValueKey('customer-record-payment'),
              onPressed: () => context.push<void>('/incoming/new?customerId=${c.id}'),
              icon: const Icon(Icons.arrow_downward_rounded),
              label: Text(l.receivePayment),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Remind me" for a cheque still waiting to reach the bank.
class ChequeReminderCard extends ConsumerWidget {
  const ChequeReminderCard({super.key, required this.chequeId, required this.chequeDate});

  final String chequeId;
  final DateTime chequeDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final set = ref.watch(remindersProvider).value?[chequeId];
    void remind() => pickReminder(
      context,
      ref,
      recordId: chequeId,
      kind: ReminderKind.cheque,
      suggested: set?.remindOn ?? chequeDate,
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: set == null
          ? ListTile(
              key: const ValueKey('cheque-remind'),
              leading: const Icon(Icons.notifications_none_rounded, color: AppColors.seed),
              title: Text(l.remindAction),
              subtitle: Text(l.chequeRemindHelp),
              trailing: const Icon(Icons.chevron_right),
              onTap: remind,
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
              child: ReminderLine(recordId: chequeId, onTap: remind),
            ),
    );
  }
}
