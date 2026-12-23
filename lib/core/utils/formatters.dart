import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../format/amount_words.dart';
import '../format/bs_date.dart';
import '../format/numerals.dart';
import 'date_ranges.dart';
import 'money.dart';

export '../format/numerals.dart' show CalendarSystem, NumeralSystem;

/// The owner's display choices (digits and primary calendar), placed above
/// every route by the app so [FmtContext.fmt] can read them anywhere.
class FormatPrefs extends InheritedWidget {
  const FormatPrefs({
    super.key,
    required this.numerals,
    required this.calendar,
    this.hideAmounts = false,
    required super.child,
  });

  final NumeralSystem numerals;
  final CalendarSystem calendar;

  /// Show dots instead of amounts.
  final bool hideAmounts;

  /// Shows amounts in [child] whatever the setting: for forms, where the
  /// owner must see what they are typing.
  static Widget revealed({required Widget child}) => Builder(
    builder: (context) {
      final prefs = maybeOf(context);
      if (prefs == null || !prefs.hideAmounts) return child;
      return FormatPrefs(numerals: prefs.numerals, calendar: prefs.calendar, child: child);
    },
  );

  static FormatPrefs? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FormatPrefs>();

  @override
  bool updateShouldNotify(FormatPrefs oldWidget) =>
      oldWidget.numerals != numerals || oldWidget.calendar != calendar || oldWidget.hideAmounts != hideAmounts;
}

/// Formatting in the owner's chosen language, digits and calendar.
///
/// Money: "Rs. 1,25,000" / "रु. १,२५,०००" (lakh grouping). Dates: Bikram
/// Sambat first by default ("२९ मंसिर २०८३"), with AD as the secondary date.
class Fmt {
  Fmt(
    this.locale,
    this.l, {
    this.numerals = NumeralSystem.international,
    this.calendar = CalendarSystem.bs,
    this.hideAmounts = false,
  });

  /// Language code: `en` or `ne`.
  final String locale;
  final AppLocalizations l;
  final NumeralSystem numerals;
  final CalendarSystem calendar;

  /// Write dots instead of amounts.
  final bool hideAmounts;

  /// The same choices with amounts shown, for text the owner sends out.
  Fmt get revealed => hideAmounts ? Fmt(locale, l, numerals: numerals, calendar: calendar) : this;

  static const _dots = '••••';

  bool get _ne => locale == 'ne';

  /// Writes every digit of [text] in the chosen numeral system.
  String digits(String text) =>
      numerals == NumeralSystem.nepali ? toNepaliDigits(text) : toLatinDigits(text);

  // ---- money ----

  /// "Rs. 1,25,000" or "रु. १,२५,०००". Paisa are shown only when not zero.
  /// A negative amount gets a true minus sign: "−Rs. 500".
  /// No-break space: "Rs. 1,00,000" and "− Rs. 500" never split across lines.
  static const nbsp = '\u00A0';

  String money(int paisa) {
    if (hideAmounts) return '${l.currencySymbol}$nbsp$_dots';
    final text = '${l.currencySymbol}$nbsp${digits(Money.formatAmount(paisa.abs()))}';
    return paisa < 0 ? '−$text' : text;
  }

  /// "+ Rs. 5,000" for money in, "− Rs. 5,000" for money out.
  /// Zero has no direction, so it has no sign.
  String signedMoney(int paisa, {required bool incoming}) => hideAmounts || paisa == 0
      ? money(paisa)
      : '${incoming ? '+' : '−'}$nbsp${money(paisa.abs())}';

  /// The amount without a currency prefix: "1,25,000".
  String amount(int paisa) => hideAmounts ? _dots : digits(Money.formatAmount(paisa));

  /// A whole number with lakh grouping: "1,250".
  String number(int value) => digits(Money.formatAmount(value * 100));

  /// The amount in words, for checking large sums.
  String words(int paisa) => _ne ? amountInWordsNe(paisa) : amountInWordsEn(paisa);

  // ---- dates ----

  BsDate? _bs(DateTime d) => calendar == CalendarSystem.bs ? BsDate.tryFromAd(d) : null;

  String _bsMonth(BsDate b) => _ne ? bsMonthsNe[b.month - 1] : bsMonthsEn[b.month - 1];

  String _weekday(DateTime d, {bool short = false}) {
    if (_ne) return short ? weekdaysShortNe[d.weekday - 1] : weekdaysNe[d.weekday - 1];
    return short ? DateFormat.E('en').format(d) : DateFormat.EEEE('en').format(d);
  }

  /// "29 Mangsir 2083", "२९ मंसिर २०८३" or "15 Dec 2026".
  String date(DateTime d) {
    final b = _bs(d);
    if (b != null) return digits('${b.day} ${_bsMonth(b)} ${b.year}');
    return digits(DateFormat('d MMM y', locale).format(d));
  }

  /// Without the year: "29 Mangsir", "२९ मंसिर" or "15 Dec".
  String shortDate(DateTime d) {
    final b = _bs(d);
    if (b != null) return digits('${b.day} ${_bsMonth(b)}');
    return digits(DateFormat('d MMM', locale).format(d));
  }

  /// The day of the month alone: "29".
  String dayNumber(DateTime d) => digits('${_bs(d)?.day ?? d.day}');

  /// "Tue, 29 Mangsir 2083": a full date that fits one line.
  String weekdayDateYear(DateTime d) => '${_weekday(d, short: true)}, ${date(d)}';

  /// "Tue, 29 Mangsir" or "मंगल, २९ मंसिर".
  String weekdayDate(DateTime d) => '${_weekday(d, short: true)}, ${shortDate(d)}';

  /// "Tuesday, 29 Mangsir 2083" or "मंगलबार, २९ मंसिर २०८३".
  String fullDate(DateTime d) {
    final b = _bs(d);
    if (b != null) return '${_weekday(d)}, ${date(d)}';
    return digits(DateFormat('EEEE, d MMMM y', locale).format(d));
  }

  /// "Mangsir 2083", "मंसिर २०८३" or "December 2026".
  String monthYear(DateTime d) {
    final b = _bs(d);
    if (b != null) return digits('${_bsMonth(b)} ${b.year}');
    return digits(DateFormat('MMMM y', locale).format(d));
  }

  /// The same day in the other calendar, shown smaller under the main date:
  /// "15 Dec 2026" when BS comes first, "29 Mangsir 2083" when AD does.
  String secondaryDate(DateTime d) {
    if (calendar == CalendarSystem.bs) {
      return BsDate.supports(d) ? digits(DateFormat('d MMM y', locale).format(d)) : '';
    }
    final b = BsDate.tryFromAd(d);
    return b == null ? '' : digits('${b.day} ${_bsMonth(b)} ${b.year}');
  }

  /// The full date with the other calendar's date on a second line.
  String fullDateBoth(DateTime d) {
    final other = secondaryDate(d);
    return other.isEmpty ? fullDate(d) : '${fullDate(d)}\n$other';
  }

  /// "7:40 PM", or in Nepali "बेलुका ७:४०" (बिहान, दिउँसो, बेलुका, राति).
  String time(DateTime d) {
    if (!_ne) return digits(DateFormat('h:mm a', 'en').format(d));
    final period = switch (d.hour) {
      >= 4 && < 12 => 'बिहान',
      >= 12 && < 17 => 'दिउँसो',
      >= 17 && < 20 => 'बेलुका',
      _ => 'राति',
    };
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return digits('$period $hour:${d.minute.toString().padLeft(2, '0')}');
  }

  String dateTime(DateTime d) => '${date(d)}, ${time(d)}';

  /// "Today", "Yesterday" or a weekday and date.
  String relativeDay(DateTime d, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final day = dateOnly(d);
    if (day == today) return l.today;
    if (day == DateTime(today.year, today.month, today.day - 1)) return l.yesterday;
    final b = _bs(d);
    final sameYear = b != null ? b.year == _bs(today)?.year : d.year == today.year;
    if (sameYear) return weekdayDate(d);
    return '${_weekday(d, short: true)}, ${date(d)}';
  }

  String range(DateRange r) {
    if (r.isSingleDay) return date(r.start);
    return l.weekRange(shortDate(r.start), date(r.lastDay));
  }
}

extension FmtContext on BuildContext {
  Fmt get fmt {
    final prefs = FormatPrefs.maybeOf(this);
    return Fmt(
      Localizations.localeOf(this).languageCode,
      AppLocalizations.of(this),
      numerals: prefs?.numerals ?? NumeralSystem.international,
      calendar: prefs?.calendar ?? CalendarSystem.bs,
      hideAmounts: prefs?.hideAmounts ?? false,
    );
  }
}
