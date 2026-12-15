/// Local-time date helpers used for filters, reports and reminders.
library;

import '../format/bs_date.dart';
import '../format/numerals.dart';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// The week starts on Sunday, as it does in Nepal.
const int weekStartDay = DateTime.sunday;

/// A half-open range of local time: [start, end).
class DateRange {
  const DateRange(this.start, this.end);

  factory DateRange.day(DateTime day) {
    final s = dateOnly(day);
    return DateRange(s, DateTime(s.year, s.month, s.day + 1));
  }

  /// The Sunday-to-Saturday week containing [day].
  factory DateRange.week(DateTime day) {
    final d = dateOnly(day);
    final offset = (d.weekday - weekStartDay) % 7;
    final s = DateTime(d.year, d.month, d.day - offset);
    return DateRange(s, DateTime(s.year, s.month, s.day + 7));
  }

  factory DateRange.month(DateTime day) =>
      DateRange(DateTime(day.year, day.month), DateTime(day.year, day.month + 1));

  /// The month containing [day] in [calendar]: a Bikram Sambat month (29 to
  /// 32 days) or a Gregorian one.
  factory DateRange.monthIn(DateTime day, CalendarSystem calendar) {
    if (calendar == CalendarSystem.bs) {
      final bs = BsDate.tryFromAd(day);
      final next = bs?.firstOfMonth(1);
      if (bs != null && next != null && next.isValid) {
        return DateRange(bs.firstOfMonth().toAd(), next.toAd());
      }
    }
    return DateRange.month(day);
  }

  /// Nepal's fiscal year containing [day]: Shrawan 1 to the end of Asar.
  static DateRange? fiscalYear(DateTime day) {
    final bs = BsDate.tryFromAd(day);
    if (bs == null) return null;
    final start = BsDate(bs.fiscalYearStart, BsDate.fiscalYearStartMonth, 1);
    final end = BsDate(bs.fiscalYearStart + 1, BsDate.fiscalYearStartMonth, 1);
    if (!start.isValid || !end.isValid) return null;
    return DateRange(start.toAd(), end.toAd());
  }

  /// Inclusive first and last calendar days, as picked in a date-range picker.
  factory DateRange.days(DateTime first, DateTime last) {
    final s = dateOnly(first);
    final l = dateOnly(last);
    return DateRange(s, DateTime(l.year, l.month, l.day + 1));
  }

  final DateTime start;
  final DateTime end;

  /// The last calendar day inside the range.
  DateTime get lastDay => DateTime(end.year, end.month, end.day - 1);

  bool contains(DateTime t) => !t.isBefore(start) && t.isBefore(end);

  bool get isSingleDay => isSameDay(start, lastDay);

  /// Every calendar day in the range, in order.
  List<DateTime> get days {
    final out = <DateTime>[];
    var d = start;
    while (d.isBefore(end)) {
      out.add(d);
      d = DateTime(d.year, d.month, d.day + 1);
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is DateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'DateRange($start – $end)';
}

/// Quick date filters offered on the history and ledger screens.
enum DatePreset { all, today, yesterday, last7Days, thisWeek, thisMonth, custom }

/// The first day of the month [months] away from [anchor]'s month.
DateTime shiftMonth(DateTime anchor, int months, CalendarSystem calendar) {
  if (calendar == CalendarSystem.bs) {
    final target = BsDate.tryFromAd(anchor)?.firstOfMonth(months);
    if (target != null && target.isValid) return target.toAd();
  }
  return DateTime(anchor.year, anchor.month + months, 1);
}

DateRange? rangeForPreset(
  DatePreset preset,
  DateTime now, {
  DateRange? custom,
  CalendarSystem calendar = CalendarSystem.ad,
}) {
  final today = dateOnly(now);
  switch (preset) {
    case DatePreset.all:
      return null;
    case DatePreset.today:
      return DateRange.day(today);
    case DatePreset.yesterday:
      return DateRange.day(DateTime(today.year, today.month, today.day - 1));
    case DatePreset.last7Days:
      return DateRange(
        DateTime(today.year, today.month, today.day - 6),
        DateTime(today.year, today.month, today.day + 1),
      );
    case DatePreset.thisWeek:
      return DateRange.week(today);
    case DatePreset.thisMonth:
      return DateRange.monthIn(today, calendar);
    case DatePreset.custom:
      return custom;
  }
}

/// Combines a picked calendar [date] with the time of day from [timeSource].
DateTime withTimeOf(DateTime date, DateTime timeSource) => DateTime(
  date.year,
  date.month,
  date.day,
  timeSource.hour,
  timeSource.minute,
  timeSource.second,
  timeSource.millisecond,
);
