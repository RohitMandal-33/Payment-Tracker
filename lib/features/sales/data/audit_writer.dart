import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../shared/models/enums.dart';

/// Appends entries to the audit trail. Always called inside the same
/// transaction as the change it describes.
class AuditWriter {
  AuditWriter(this._db, this._clock, this._ids);

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;

  Future<void> log(
    String recordId,
    String recordType,
    String action, {
    Object? previous,
    Object? next,
  }) async {
    final now = _clock.now();
    await _db.into(_db.auditLogs).insert(
      AuditLogsCompanion.insert(
        id: _ids.newId(),
        recordId: recordId,
        recordType: recordType,
        action: action,
        previousValue: _value(previous),
        newValue: _value(next),
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
      ),
    );
  }

  static Value<String?> _value(Object? v) => Value(v == null ? null : jsonEncode(v));
}
