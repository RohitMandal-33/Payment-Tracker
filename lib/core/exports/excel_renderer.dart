import 'dart:typed_data';

import 'package:excel/excel.dart' as xl;
import 'package:intl/intl.dart';

import 'export_document.dart';

/// Renders an [ExportDocument] as an .xlsx workbook: a Summary sheet plus one
/// sheet per table. Amounts are real numbers (NPR) so they can be summed.
class ExcelRenderer {
  const ExcelRenderer();

  static final _stamp = DateFormat('d MMM y, h:mm a', 'en');

  Uint8List render(ExportDocument doc) {
    final excel = xl.Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet() ?? 'Sheet1';
    excel.rename(defaultSheet, 'Summary');
    final summary = excel['Summary'];
    final bold = xl.CellStyle(bold: true);

    summary.appendRow([xl.TextCellValue(doc.title)]);
    summary.appendRow([xl.TextCellValue(doc.subtitle)]);
    summary.appendRow([xl.TextCellValue('Generated ${_stamp.format(doc.generatedAt)}')]);
    summary.appendRow([]);
    for (final (label, value) in doc.summary) {
      summary.appendRow([xl.TextCellValue(label), _value(value)]);
    }
    _boldRow(summary, 0, 1, bold);
    summary.setColumnWidth(0, 32);
    summary.setColumnWidth(1, 18);

    final usedNames = <String>{'Summary'};
    for (final table in doc.tables) {
      final name = _sheetName(table.title, usedNames);
      final sheet = excel[name];
      sheet.appendRow([for (final h in table.headers) xl.TextCellValue(h)]);
      _boldRow(sheet, 0, table.headers.length, bold);
      for (final row in table.rows) {
        sheet.appendRow([for (final c in row) _value(c)]);
      }
      if (table.footer != null) {
        sheet.appendRow([for (final c in table.footer!) _value(c)]);
        _boldRow(sheet, table.rows.length + 1, table.footer!.length, bold);
      }
      for (var i = 0; i < table.headers.length; i++) {
        sheet.setColumnWidth(i, i == 0 ? 16 : 20);
      }
    }
    return Uint8List.fromList(excel.encode()!);
  }

  static void _boldRow(xl.Sheet sheet, int row, int columns, xl.CellStyle style) {
    for (var c = 0; c < columns; c++) {
      sheet.cell(xl.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: row)).cellStyle = style;
    }
  }

  static xl.CellValue _value(ExportCell c) => switch (c) {
    TextCell(:final text) => xl.TextCellValue(text),
    MoneyCell(:final paisa) => xl.DoubleCellValue(paisa / 100),
    CountCell(:final value) => xl.IntCellValue(value),
  };

  static String _sheetName(String title, Set<String> used) {
    var base = title.replaceAll(RegExp(r'[\[\]\*\?/\\:]'), ' ').trim();
    if (base.length > 28) base = base.substring(0, 28);
    if (base.isEmpty) base = 'Sheet';
    var name = base;
    var i = 2;
    while (used.contains(name)) {
      name = '$base ${i++}';
    }
    used.add(name);
    return name;
  }
}
