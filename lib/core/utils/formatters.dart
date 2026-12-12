import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../app/localization/generated/app_localizations.dart';
import 'date_ranges.dart';
import 'money.dart';

/// Formatting in the owner's chosen language.
class Fmt {
  Fmt(this.locale, this.l);

  final String locale;
  final AppLocalizations l;

  String money(int paisa) => Money.format(paisa, symbol: l.currencySymbol);

  String date(DateTime d) => DateFormat.yMMMd(locale).format(d);
  String shortDate(DateTime d) => DateFormat.MMMd(locale).format(d);
  String weekdayDate(DateTime d) => DateFormat.MMMEd(locale).format(d);
  String fullDate(DateTime d) => DateFormat.yMMMMEEEEd(locale).format(d);
  String monthYear(DateTime d) => DateFormat.yMMMM(locale).format(d);
  String time(DateTime d) => DateFormat.jm(locale).format(d);
  String dateTime(DateTime d) => '${date(d)}, ${time(d)}';

  /// "Today", "Yesterday" or a weekday + date.
  String relativeDay(DateTime d, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final day = dateOnly(d);
    if (day == today) return l.today;
    if (day == DateTime(today.year, today.month, today.day - 1)) return l.yesterday;
    if (day.year == today.year) return weekdayDate(d);
    return DateFormat.yMMMEd(locale).format(d);
  }

  String range(DateRange r) {
    if (r.isSingleDay) return date(r.start);
    return l.weekRange(shortDate(r.start), date(r.lastDay));
  }
}

extension FmtContext on BuildContext {
  Fmt get fmt => Fmt(Localizations.localeOf(this).languageCode, AppLocalizations.of(this));
}
