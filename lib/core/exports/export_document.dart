/// A format-neutral report that can be rendered as PDF or Excel.
library;

sealed class ExportCell {
  const ExportCell();
}

class TextCell extends ExportCell {
  const TextCell(this.text);
  final String text;
}

/// An amount in paisa.
class MoneyCell extends ExportCell {
  const MoneyCell(this.paisa);
  final int paisa;
}

class CountCell extends ExportCell {
  const CountCell(this.value);
  final int value;
}

class ExportTable {
  const ExportTable({
    required this.title,
    required this.headers,
    required this.rows,
    this.footer,
  });

  final String title;
  final List<String> headers;
  final List<List<ExportCell>> rows;

  /// Optional totals row.
  final List<ExportCell>? footer;
}

class ExportDocument {
  const ExportDocument({
    required this.title,
    required this.subtitle,
    required this.fileBaseName,
    required this.generatedAt,
    required this.summary,
    required this.tables,
  });

  final String title;
  final String subtitle;

  /// File name without extension, e.g. `daily-report_2026-12-12`.
  final String fileBaseName;
  final DateTime generatedAt;
  final List<(String, ExportCell)> summary;
  final List<ExportTable> tables;
}
