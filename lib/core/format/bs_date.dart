import 'package:nepali_utils/nepali_utils.dart' show NepaliDateTime;

/// A Bikram Sambat (वि.सं.) calendar day.
///
/// Conversion counts whole days from a fixed reference in UTC, so it never
/// depends on the device's time zone or daylight saving. Only the table of
/// month lengths comes from `nepali_utils` (its own converter goes through
/// local-time differences, which can be a day off outside Nepal).
class BsDate implements Comparable<BsDate> {
  const BsDate(this.year, this.month, this.day);

  final int year;

  /// 1 = Baisakh … 12 = Chaitra.
  final int month;
  final int day;

  /// First and last years in the month-length table.
  static const int minYear = 1970;
  static const int maxYear = 2250;

  /// Shrawan: the first month of Nepal's fiscal year.
  static const int fiscalYearStartMonth = 4;

  /// BS 1970-01-01 fell on AD 1913-04-13.
  static final DateTime _referenceAd = DateTime.utc(1913, 4, 13);

  /// Days from the reference to the first day of each year, minYear..maxYear+1.
  static final List<int> _yearStarts = () {
    final out = <int>[0];
    for (var y = minYear; y <= maxYear; y++) {
      out.add(out.last + NepaliDateTime(y).totalDaysInYear);
    }
    return out;
  }();

  static int daysInMonth(int year, int month) => NepaliDateTime(year, month).totalDays;

  static int daysInYear(int year) => NepaliDateTime(year).totalDaysInYear;

  static int _dayNumber(DateTime ad) =>
      DateTime.utc(ad.year, ad.month, ad.day).difference(_referenceAd).inDays;

  /// Whether [ad]'s calendar day can be shown in BS.
  static bool supports(DateTime ad) {
    final n = _dayNumber(ad);
    return n >= 0 && n < _yearStarts.last;
  }

  /// The BS day of [ad]'s calendar day (its year, month and day as given;
  /// the time of day is ignored). Null outside the supported years.
  static BsDate? tryFromAd(DateTime ad) {
    final n = _dayNumber(ad);
    if (n < 0 || n >= _yearStarts.last) return null;
    var lo = 0;
    var hi = _yearStarts.length - 2;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (_yearStarts[mid] <= n) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    final year = minYear + lo;
    var rest = n - _yearStarts[lo];
    var month = 1;
    while (rest >= daysInMonth(year, month)) {
      rest -= daysInMonth(year, month);
      month++;
    }
    return BsDate(year, month, rest + 1);
  }

  static BsDate fromAd(DateTime ad) {
    final bs = tryFromAd(ad);
    if (bs == null) throw RangeError('Date outside the Bikram Sambat table: $ad');
    return bs;
  }

  bool get isValid =>
      year >= minYear && year <= maxYear && month >= 1 && month <= 12 && day >= 1 && day <= daysInMonth(year, month);

  /// The AD calendar day, at local midnight.
  DateTime toAd() {
    if (!isValid) throw RangeError('Not a Bikram Sambat date: $this');
    var n = _yearStarts[year - minYear];
    for (var m = 1; m < month; m++) {
      n += daysInMonth(year, m);
    }
    n += day - 1;
    final utc = _referenceAd.add(Duration(days: n));
    return DateTime(utc.year, utc.month, utc.day);
  }

  /// The first day of this date's month, moved by [months] (may be negative).
  BsDate firstOfMonth([int months = 0]) {
    final index = year * 12 + (month - 1) + months;
    return BsDate(index ~/ 12, index % 12 + 1, 1);
  }

  /// Weekday as in [DateTime.weekday] (Monday = 1 … Sunday = 7).
  int get weekday => toAd().weekday;

  /// The BS year in which this date's fiscal year starts (Shrawan 1).
  int get fiscalYearStart => month >= fiscalYearStartMonth ? year : year - 1;

  /// "2083/84" for the fiscal year that starts on Shrawan 1, 2083.
  String get fiscalYearLabel {
    final start = fiscalYearStart;
    return '$start/${((start + 1) % 100).toString().padLeft(2, '0')}';
  }

  @override
  int compareTo(BsDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is BsDate && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')} BS';
}

/// Month names as printed on Nepali calendars, Baisakh first.
const bsMonthsNe = ['बैशाख', 'जेठ', 'असार', 'साउन', 'भदौ', 'असोज', 'कात्तिक', 'मंसिर', 'पुस', 'माघ', 'फागुन', 'चैत'];

const bsMonthsEn = [
  'Baisakh', 'Jestha', 'Asar', 'Shrawan', 'Bhadra', 'Asoj',
  'Kartik', 'Mangsir', 'Poush', 'Magh', 'Falgun', 'Chaitra',
];

/// Weekday names indexed by [DateTime.weekday] - 1 (Monday first).
const weekdaysNe = ['सोमबार', 'मंगलबार', 'बुधबार', 'बिहीबार', 'शुक्रबार', 'शनिबार', 'आइतबार'];
const weekdaysShortNe = ['सोम', 'मंगल', 'बुध', 'बिही', 'शुक्र', 'शनि', 'आइत'];
