import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/common.dart';
import 'sales_widgets.dart';

final auditProvider = StreamProvider.autoDispose.family<List<AuditLog>, String>(
  (ref, recordId) => ref.watch(salesRepositoryProvider).watchAudit(recordId),
);

/// "History of changes" for a sale, payment or cheque.
class AuditTrail extends ConsumerWidget {
  const AuditTrail({super.key, required this.recordIds});

  /// Records whose history is shown together (e.g. a payment and its cheque).
  final List<String> recordIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final entries = <AuditLog>[
      for (final id in recordIds) ...(ref.watch(auditProvider(id)).value ?? const <AuditLog>[]),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (entries.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l.changeHistory),
        Card(
          child: Column(
            children: [
              for (final e in entries)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.history, size: 20),
                  title: Text(_describe(e, l, f)),
                  subtitle: Text(f.dateTime(e.createdAt), style: theme.textTheme.bodySmall),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static Map<String, dynamic>? _json(String? s) {
    if (s == null) return null;
    try {
      final v = jsonDecode(s);
      return v is Map<String, dynamic> ? v : null;
    } on FormatException {
      return null;
    }
  }

  static String _status(Object? name, AppLocalizations l) {
    for (final s in ChequeStatus.values) {
      if (s.name == name) return chequeStatusLabel(s, l);
    }
    return '$name';
  }

  static String _describe(AuditLog e, AppLocalizations l, Fmt f) {
    final prev = _json(e.previousValue);
    final next = _json(e.newValue);
    switch ('${e.recordType}.${e.action}') {
      case 'sale.created':
        return l.auditSaleCreated(f.money((next?['total'] as int?) ?? 0));
      case 'sale.updated':
        return l.auditSaleUpdated(f.money((prev?['total'] as int?) ?? 0), f.money((next?['total'] as int?) ?? 0));
      case 'sale.deleted':
        return l.auditSaleDeleted;
      case 'sale.restored':
        return l.auditRestored;
      case 'incoming_payment.created':
        return l.auditPaymentCreated(f.money((next?['amount'] as int?) ?? 0));
      case 'incoming_payment.allocation_changed':
        return l.auditAllocationChanged;
      case 'incoming_payment.deleted':
        return l.auditPaymentDeleted;
      case 'incoming_payment.restored':
        return l.auditRestored;
      case 'cheque.status_changed':
        return l.auditChequeStatus(_status(prev?['status'], l), _status(next?['status'], l));
      case 'cheque.payment_confirmed':
        return l.auditChequeConfirmed(f.money((next?['confirmedAmount'] as int?) ?? 0));
      case 'cheque.details_changed':
        return l.auditChequeDetails;
      default:
        return e.action;
    }
  }
}
