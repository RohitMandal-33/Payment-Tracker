import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/l10n.dart';
import '../../app/providers.dart';
import '../../core/exports/export_document.dart';
import '../../core/exports/export_service.dart';
import 'dialogs.dart';

/// Builds the document on demand, so a large export is only prepared when the
/// owner asks for it.
Future<void> runExport(
  BuildContext context,
  WidgetRef ref, {
  required Future<ExportDocument> Function() build,
  required ExportFormat format,
}) async {
  final l = context.l10n;
  showSnack(context, l.preparingFile);
  try {
    final doc = await build();
    await ref.read(exportServiceProvider).share(doc, format);
  } catch (_) {
    if (context.mounted) showSnack(context, l.exportFailed, error: true);
  }
}

/// A popup menu with "Export PDF" and "Export Excel".
class ExportMenuButton extends ConsumerWidget {
  const ExportMenuButton({super.key, required this.buildDocument});

  final Future<ExportDocument> Function() buildDocument;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return PopupMenuButton<ExportFormat>(
      tooltip: l.export,
      icon: const Icon(Icons.ios_share),
      onSelected: (format) => runExport(context, ref, build: buildDocument, format: format),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: ExportFormat.pdf,
          child: ListTile(leading: const Icon(Icons.picture_as_pdf_outlined), title: Text(l.exportPdf)),
        ),
        PopupMenuItem(
          value: ExportFormat.excel,
          child: ListTile(leading: const Icon(Icons.table_chart_outlined), title: Text(l.exportExcel)),
        ),
      ],
    );
  }
}
