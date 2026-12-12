import 'package:drift/drift.dart';

/// Stores [DateTime] values as milliseconds since the Unix epoch.
///
/// Millisecond precision matters: `updated_at` decides which copy of a record
/// wins during backup restore and cloud sync.
class EpochMsConverter extends TypeConverter<DateTime, int> {
  const EpochMsConverter();

  @override
  DateTime fromSql(int fromDb) => DateTime.fromMillisecondsSinceEpoch(fromDb);

  @override
  int toSql(DateTime value) => value.millisecondsSinceEpoch;
}
