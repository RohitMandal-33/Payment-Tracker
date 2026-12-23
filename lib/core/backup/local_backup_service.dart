import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../../shared/models/enums.dart';
import '../database/app_database.dart';
import '../utils/clock.dart';
import 'record_codec.dart';
import 'record_merger.dart';
import 'sync_registry.dart';

/// A complete backup ready to be saved or shared.
class BackupDocument {
  const BackupDocument({
    required this.json,
    required this.fileName,
    required this.counts,
    required this.createdAt,
  });

  final String json;
  final String fileName;
  final Map<String, int> counts;
  final DateTime createdAt;
}

/// A backup file that passed every integrity check and can be restored.
class BackupPreview {
  const BackupPreview({required this.createdAt, required this.counts, required this.batch});

  final DateTime createdAt;
  final Map<String, int> counts;
  final MergeBatch batch;
}

/// Why a backup file was rejected.
enum BackupProblem { notABackup, newerVersion, checksumMismatch, countMismatch, invalidRecord, duplicateRecord }

class BackupValidationException implements Exception {
  const BackupValidationException(this.problem, [this.detail]);
  final BackupProblem problem;
  final String? detail;
  @override
  String toString() => 'BackupValidationException($problem${detail == null ? '' : ': $detail'})';
}

/// Exports every record to a portable JSON file and restores such files.
///
/// File layout:
/// ```json
/// { "format": "business-payment-register-backup", "format_version": 1,
///   "schema_version": 2, "created_at": "...", "counts": {...},
///   "checksum": "<sha256 of the data object>", "data": {...} }
/// ```
class LocalBackupService {
  LocalBackupService(this._db, {Clock clock = const Clock()})
    : _clock = clock,
      _registry = SyncRegistry(_db);

  static const format = 'business-payment-register-backup';
  static const formatVersion = 1;

  final AppDatabase _db;
  final Clock _clock;
  final SyncRegistry _registry;

  /// Includes deleted records so deletions and restorable items survive.
  ///
  /// [recordExport] notes the time as the last file backup. The automatic
  /// daily copy passes false: it stays on the phone, so it should not quiet
  /// the reminder to set up a backup that survives losing the phone.
  Future<BackupDocument> export({bool recordExport = true}) async {
    final data = <String, List<Map<String, Object?>>>{
      for (final spec in _registry.specs) spec.name: await spec.exportAll(),
    };
    final now = _clock.now();
    final counts = {for (final e in data.entries) e.key: e.value.length};
    final document = {
      'format': format,
      'format_version': formatVersion,
      'schema_version': _db.schemaVersion,
      'created_at': RecordCodec.ts(now),
      'counts': counts,
      'checksum': checksumOf(data),
      'data': data,
    };
    if (recordExport) {
      await (_db.update(_db.syncMetadata)..where((m) => m.id.equals(1))).write(
        SyncMetadataCompanion(lastLocalExportAt: Value(now)),
      );
    }
    final stamp =
        '${now.year}-${_two(now.month)}-${_two(now.day)}_${_two(now.hour)}${_two(now.minute)}';
    return BackupDocument(
      json: jsonEncode(document),
      fileName: 'payment-register-backup_$stamp.json',
      counts: counts,
      createdAt: now,
    );
  }

  static String checksumOf(Object data) => sha256.convert(utf8.encode(jsonEncode(data))).toString();

  /// Validates a backup file completely without changing anything.
  BackupPreview parse(String content) {
    final Object? decoded;
    try {
      decoded = jsonDecode(content);
    } on FormatException {
      throw const BackupValidationException(BackupProblem.notABackup);
    }
    if (decoded is! Map<String, dynamic> || decoded['format'] != format) {
      throw const BackupValidationException(BackupProblem.notABackup);
    }
    final version = decoded['format_version'];
    if (version is! int) throw const BackupValidationException(BackupProblem.notABackup);
    if (version > formatVersion) {
      throw const BackupValidationException(BackupProblem.newerVersion);
    }
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackupValidationException(BackupProblem.notABackup);
    }
    if (decoded['checksum'] != checksumOf(data)) {
      throw const BackupValidationException(BackupProblem.checksumMismatch);
    }

    List<Map<String, dynamic>> rows(String table) {
      final list = data[table] ?? const <dynamic>[];
      if (list is! List) throw BackupValidationException(BackupProblem.invalidRecord, table);
      return [
        for (final item in list)
          if (item is Map<String, dynamic>)
            item
          else
            throw BackupValidationException(BackupProblem.invalidRecord, table),
      ];
    }

    final batch = MergeBatch();
    try {
      // Restored rows are new to this phone's cloud copy, so mark them pending.
      for (final spec in _registry.specs) {
        batch.rows(spec.name).addAll(
          rows(spec.name).map((m) => spec.decode(m, SyncStatus.pending)),
        );
      }
    } on BackupFormatException catch (e) {
      throw BackupValidationException(BackupProblem.invalidRecord, e.message);
    }

    final counts = {for (final spec in _registry.specs) spec.name: batch.count(spec.name)};
    final declared = decoded['counts'];
    if (declared is! Map) throw const BackupValidationException(BackupProblem.countMismatch);
    for (final e in counts.entries) {
      if ((declared[e.key] ?? 0) != e.value) {
        throw BackupValidationException(BackupProblem.countMismatch, e.key);
      }
    }

    for (final spec in _registry.specs) {
      final seen = <String>{};
      for (final row in batch.rows(spec.name)) {
        if (!seen.add(spec.idOf(row))) {
          throw BackupValidationException(BackupProblem.duplicateRecord, spec.name);
        }
      }
    }

    final createdAt = DateTime.tryParse('${decoded['created_at']}')?.toLocal();
    if (createdAt == null) throw const BackupValidationException(BackupProblem.notABackup);
    return BackupPreview(createdAt: createdAt, counts: counts, batch: batch);
  }

  /// Merges a validated backup: for each record the newest copy wins, so
  /// newer data on this phone is never replaced by an older backup.
  Future<MergeResult> restore(BackupPreview preview) =>
      RecordMerger(_db).merge(preview.batch, incomingStatus: SyncStatus.pending);

  static String _two(int v) => v.toString().padLeft(2, '0');
}
