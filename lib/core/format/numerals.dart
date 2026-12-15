/// Digit systems for showing numbers. Stored by name in app settings, so
/// values must never be renamed.
enum NumeralSystem {
  /// 0123456789
  international,

  /// ०१२३४५६७८९
  nepali,
}

/// Which calendar dates are shown in first. Stored by name in app settings.
enum CalendarSystem {
  /// Bikram Sambat (वि.सं.).
  bs,

  /// Gregorian (ई.सं.).
  ad,
}

const int _zero = 0x30;
const int _devanagariZero = 0x966;

/// Replaces 0–9 with Devanagari digits; everything else is kept.
String toNepaliDigits(String text) {
  final units = text.codeUnits;
  var changed = false;
  final out = List<int>.of(units);
  for (var i = 0; i < out.length; i++) {
    final c = out[i];
    if (c >= _zero && c <= _zero + 9) {
      out[i] = _devanagariZero + (c - _zero);
      changed = true;
    }
  }
  return changed ? String.fromCharCodes(out) : text;
}

/// Replaces Devanagari digits with 0–9; everything else is kept.
String toLatinDigits(String text) {
  final units = text.codeUnits;
  var changed = false;
  final out = List<int>.of(units);
  for (var i = 0; i < out.length; i++) {
    final c = out[i];
    if (c >= _devanagariZero && c <= _devanagariZero + 9) {
      out[i] = _zero + (c - _devanagariZero);
      changed = true;
    }
  }
  return changed ? String.fromCharCodes(out) : text;
}

/// Writes the digits of [text] in [system].
String digitsIn(String text, NumeralSystem system) =>
    system == NumeralSystem.nepali ? toNepaliDigits(text) : text;
