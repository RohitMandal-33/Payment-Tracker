import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../utils/money.dart';
import 'export_document.dart';

/// Renders an [ExportDocument] as an A4 PDF.
///
/// Fonts are bundled so exports work offline. Devanagari names render with
/// Noto Sans Devanagari; complex conjunct shaping is limited in the PDF
/// library, so report labels are kept in English.
class PdfRenderer {
  const PdfRenderer();

  static final _stamp = DateFormat('d MMM y, h:mm a', 'en');

  Future<Uint8List> render(ExportDocument doc) async {
    Future<pw.Font> font(String name) async =>
        pw.Font.ttf(await rootBundle.load('assets/fonts/$name.ttf'));

    final theme = pw.ThemeData.withFont(
      base: await font('NotoSans-Regular'),
      bold: await font('NotoSans-Bold'),
      fontFallback: [
        await font('NotoSansDevanagari-Regular'),
        await font('NotoSansDevanagari-Bold'),
      ],
    );
    const accent = PdfColor.fromInt(0xFF1F6E5E);
    const light = PdfColor.fromInt(0xFFE8F3EF);

    final pdf = pw.Document(theme: theme, title: doc.title, author: 'Business Payment Register');
    pdf.addPage(
      pw.MultiPage(
        // Wide ledgers print across the page.
        pageFormat: doc.tables.any((t) => t.headers.length > 7) ? PdfPageFormat.a4.landscape : PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 8),
          child: pw.Text(
            'Business Payment Register · ${_stamp.format(doc.generatedAt)} · '
            '${context.pageNumber}/${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ),
        build: (context) => [
          pw.Text(
            doc.title,
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: accent),
          ),
          pw.SizedBox(height: 4),
          pw.Text(doc.subtitle, style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey800)),
          pw.SizedBox(height: 14),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: const pw.BoxDecoration(
              color: light,
              borderRadius: pw.BorderRadius.all(pw.Radius.circular(6)),
            ),
            child: pw.Wrap(
              spacing: 18,
              runSpacing: 8,
              children: [
                for (final (label, value) in doc.summary)
                  pw.SizedBox(
                    width: 150,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(label, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                        pw.Text(_text(value), style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          for (final table in doc.tables) ..._table(table, accent),
        ],
      ),
    );
    return pdf.save();
  }

  List<pw.Widget> _table(ExportTable table, PdfColor accent) {
    // A column of amounts or counts aligns right, even where some of its
    // cells are blank (a statement's debit and credit columns).
    final numeric = <int, pw.Alignment>{};
    for (final row in [...table.rows, ?table.footer]) {
      for (var i = 0; i < row.length; i++) {
        if (row[i] is! TextCell) numeric[i] = pw.Alignment.centerRight;
      }
    }
    final data = [
      for (final row in table.rows) [for (final c in row) _text(c)],
      if (table.footer != null) [for (final c in table.footer!) _text(c)],
    ];
    return [
      pw.SizedBox(height: 16),
      pw.Text(table.title, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 6),
      if (table.rows.isEmpty)
        pw.Text('—', style: const pw.TextStyle(color: PdfColors.grey600))
      else
        pw.TableHelper.fromTextArray(
          headers: table.headers,
          data: data,
          headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: pw.BoxDecoration(color: accent),
          cellStyle: const pw.TextStyle(fontSize: 8),
          cellAlignments: numeric,
          headerAlignments: numeric,
          border: const pw.TableBorder(
            horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
            bottom: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
          ),
          oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
          textStyleBuilder: table.footer == null
              ? null
              : (index, cell, rowNum) => rowNum == data.length
                  ? pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)
                  : null,
        ),
    ];
  }

  static String _text(ExportCell c) => switch (c) {
    TextCell(:final text) => text,
    MoneyCell(:final paisa) => 'NPR ${Money.formatAmount(paisa)}',
    CountCell(:final value) => '$value',
  };
}
