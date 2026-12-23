import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../shared/models/enums.dart';

/// Reminders set on customers and cheques, at most one for each.
class RemindersRepository {
  RemindersRepository(this._db, {Clock clock = const Clock()}) : _clock = clock;

  final AppDatabase _db;
  final Clock _clock;

  Stream<Map<String, Reminder>> watchAll() =>
      _db.select(_db.reminders).watch().map((rows) => {for (final r in rows) r.recordId: r});

  Future<List<Reminder>> getAll() => _db.select(_db.reminders).get();

  /// Sets or moves the reminder on [recordId].
  Future<void> set(String recordId, ReminderKind kind, DateTime day) => _db
      .into(_db.reminders)
      .insertOnConflictUpdate(
        RemindersCompanion.insert(recordId: recordId, kind: kind, remindOn: dateOnly(day), createdAt: _clock.now()),
      );

  Future<void> clear(String recordId) =>
      (_db.delete(_db.reminders)..where((r) => r.recordId.equals(recordId))).go();
}
