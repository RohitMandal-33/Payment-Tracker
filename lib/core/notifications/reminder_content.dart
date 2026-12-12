import '../../app/localization/generated/app_localizations.dart';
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
