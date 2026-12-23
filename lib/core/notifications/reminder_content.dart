import '../../app/localization/generated/app_localizations.dart';
import '../../features/sales/domain/ledger.dart';
import '../database/app_database.dart';
import '../../features/reports/domain/report_models.dart';
import '../../shared/models/enums.dart';

class ReminderContent {
  const ReminderContent(this.title, this.body);
  final String title;
  final String body;
}

/// Builds the evening summary from a single day's report.
ReminderContent buildReminderContent(
  PeriodReport day,
  AppLocalizations l,
  String Function(int paisa) money,
) {
  if (day.isEmpty) return ReminderContent(l.reminderTitle, l.reminderEmpty);
  final p = day.payments;
  final e = day.expenses;
  final lines = <String>[
    l.reminderTotalOutgoing(money(day.outgoing)),
    '',
    l.reminderPayments(money(p.total)),
    '${l.categoryDrivers}: ${money(p.forCategory(PersonCategory.driver))}',
    '${l.categoryLabourers}: ${money(p.forCategory(PersonCategory.labour))}',
    '${l.categoryClients}: ${money(p.forCategory(PersonCategory.client))}',
    '${l.categoryEmployees}: ${money(p.forCategory(PersonCategory.employee))}',
    '${l.typeAdvance}: ${money(p.advance)}',
    '${l.typeNormal}: ${money(p.normal)}',
    '',
    l.reminderExpenses(money(e.total)),
    '',
    l.reminderRecorded(p.count + e.count),
  ];
  return ReminderContent(l.reminderTitle, lines.join('\n'));
}

/// A customer or cheque reminder, ready to be scheduled.
class DueReminder {
  const DueReminder({
    required this.recordId,
    required this.day,
    required this.title,
    required this.body,
    required this.route,
  });

  final String recordId;
  final DateTime day;
  final String title;
  final String body;

  /// The screen to open when it is tapped.
  final String route;
}

/// Turns the stored reminders into notifications. A reminder whose reason has
/// gone is left out: the customer has paid up or was archived, or the cheque
/// has cleared, bounced or been cancelled. [money] is null while amounts are
/// hidden, so they do not appear on the lock screen either.
List<DueReminder> buildDueReminders(
  List<Reminder> reminders,
  LedgerSnapshot ledger,
  AppLocalizations l,
  String Function(int paisa)? money,
) {
  final cheques = {for (final c in ledger.upcomingCheques()) c.cheque.id: c};
  final out = <DueReminder>[];
  for (final r in reminders) {
    switch (r.kind) {
      case ReminderKind.customer:
        final c = ledger.customers[r.recordId];
        if (c == null || c.deletedAt != null || c.isArchived) continue;
        final owed = ledger.customerSummary(c).outstanding;
        if (owed <= 0) continue;
        out.add(
          DueReminder(
            recordId: r.recordId,
            day: r.remindOn,
            title: l.dueNotifyCustomer(c.name),
            body: money == null ? l.dueNotifyHiddenBody : l.dueNotifyCustomerBody(money(owed)),
            route: '/customer/${c.id}',
          ),
        );
      case ReminderKind.cheque:
        final d = cheques[r.recordId];
        if (d == null) continue;
        out.add(
          DueReminder(
            recordId: r.recordId,
            day: r.remindOn,
            title: l.dueNotifyCheque(d.customer.name),
            body: money == null
                ? l.dueNotifyHiddenBody
                : l.dueNotifyChequeBody(money(d.cheque.chequeAmount), d.cheque.bankName),
            route: '/incoming/${d.record.payment.id}',
          ),
        );
    }
  }
  return out;
}
