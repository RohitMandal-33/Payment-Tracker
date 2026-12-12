import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'excel_renderer.dart';
import 'export_document.dart';
import 'pdf_renderer.dart';

enum ExportFormat { pdf, excel }

/// Creates report files and hands them to Android's share sheet (WhatsApp,
/// Gmail, Drive, Files...).
class ExportService {
  const ExportService();

  Future<void> share(ExportDocument doc, ExportFormat format) async {
    switch (format) {
      case ExportFormat.pdf:
        final bytes = await const PdfRenderer().render(doc);
        await Printing.sharePdf(bytes: bytes, filename: '${doc.fileBaseName}.pdf');
      case ExportFormat.excel:
        final bytes = const ExcelRenderer().render(doc);
        await shareBytes(
          bytes,
          '${doc.fileBaseName}.xlsx',
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        );
    }
  }

  Future<void> shareBytes(Uint8List bytes, String fileName, String mimeType) async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: mimeType)], subject: fileName),
    );
  }
}
