import 'package:uuid/uuid.dart';

/// Indirection over the current time so tests can control it.
class Clock {
  const Clock();
  DateTime now() => DateTime.now();
}

/// A clock that always returns [current]; tests can move it forward.
class FixedClock implements Clock {
  FixedClock(this.current);
  DateTime current;

  @override
  DateTime now() => current;

  void advance(Duration d) => current = current.add(d);
}

/// Generates stable random UUIDs (v4) for new records.
class IdGenerator {
  const IdGenerator();
  static const _uuid = Uuid();
  String newId() => _uuid.v4();
}

/// Trims text and turns blank strings into null.
String? cleanOptional(String? value) {
  final t = value?.trim();
  return (t == null || t.isEmpty) ? null : t;
}
