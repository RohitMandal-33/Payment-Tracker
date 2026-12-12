import 'package:intl/intl.dart';

/// Money is always handled as an integer number of paisa (NPR × 100).
class Money {
  Money._();

  static const int maxPaisa = 99999999999; // just under NPR 1 billion

  // Nepali (and Indian) digit grouping: 1,25,000.
  static final NumberFormat _grouping = NumberFormat('#,##,##0', 'en_IN');

  static const _devanagariDigits = {
    '०': '0', '१': '1', '२': '2', '३': '3', '४': '4',
    '५': '5', '६': '6', '७': '7', '८': '8', '९': '9',
  };

  /// Formats [paisa] without a currency symbol, e.g. `1,25,000` or `450.50`.
  static String formatAmount(int paisa) {
    final negative = paisa < 0;
    final abs = paisa.abs();
    final rupees = abs ~/ 100;
    final fraction = abs % 100;
    var text = _grouping.format(rupees);
    if (fraction != 0) {
      text = '$text.${fraction.toString().padLeft(2, '0')}';
    }
    return negative ? '-$text' : text;
  }

  /// Formats [paisa] with a currency symbol, e.g. `NPR 19,500`.
  static String format(int paisa, {String symbol = 'NPR'}) =>
      '$symbol ${formatAmount(paisa)}';

  /// Text suitable for pre-filling an amount field, e.g. `1500` or `1500.5`.
  static String toInputText(int paisa) {
    final rupees = paisa ~/ 100;
    final fraction = paisa % 100;
    if (fraction == 0) return '$rupees';
    final f = fraction.toString().padLeft(2, '0');
    return '$rupees.${f.endsWith('0') ? f.substring(0, 1) : f}';
  }

  /// Parses user input such as `1500`, `1,500.50` or `१५००` into paisa.
  ///
  /// Returns null for empty, malformed, zero or too-large amounts.
  static int? parse(String input) {
    var text = input.trim().replaceAll(',', '').replaceAll(' ', '');
    _devanagariDigits.forEach((k, v) => text = text.replaceAll(k, v));
    if (text.isEmpty) return null;
    final match = RegExp(r'^(\d{1,10})(?:\.(\d{0,2}))?$').firstMatch(text) ??
        RegExp(r'^()\.(\d{1,2})$').firstMatch(text);
    if (match == null) return null;
    final whole = match.group(1)!.isEmpty ? 0 : int.parse(match.group(1)!);
    final fractionText = (match.group(2) ?? '').padRight(2, '0');
    final paisa = whole * 100 + int.parse(fractionText);
    if (paisa <= 0 || paisa > maxPaisa) return null;
    return paisa;
  }
}
