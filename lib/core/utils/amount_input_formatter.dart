import 'package:flutter/services.dart';

/// Allows only digits with at most one decimal point and two decimals.
class AmountInputFormatter extends TextInputFormatter {
  const AmountInputFormatter();

  static final _valid = RegExp(r'^\d{0,10}(\.\d{0,2})?$');

  static const _devanagari = {
    '०': '0', '१': '1', '२': '2', '३': '3', '४': '4',
    '५': '5', '६': '6', '७': '7', '८': '8', '९': '9',
  };

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text.replaceAll(',', '');
    _devanagari.forEach((k, v) => text = text.replaceAll(k, v));
    if (!_valid.hasMatch(text)) return oldValue;
    if (text == newValue.text) return newValue;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
