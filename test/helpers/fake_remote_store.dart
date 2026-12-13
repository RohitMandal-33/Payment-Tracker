import 'package:business_payment_register/core/backup/cloud_sync_service.dart';
import 'package:business_payment_register/core/backup/remote_store.dart';

/// In-memory stand-in for the Supabase tables, with the same rules as the
/// SQL trigger: a server sequence per change, and older updates are ignored.
class FakeRemoteStore implements RemoteStore {
  FakeRemoteStore({this.userId});

  @override
  String? userId;
  bool offline = false;
  int _seq = 0;
  final tables = <String, Map<String, Map<String, dynamic>>>{};

  @override
  Future<void> upsert(String table, List<Map<String, Object?>> rows) async {
    if (offline) throw const SyncException(SyncErrorCode.offline);
    final t = tables.putIfAbsent(table, () => {});
    for (final row in rows) {
      final key = '${row['user_id']}/${row['id']}';
      final existing = t[key];
      if (existing != null &&
          DateTime.parse(row['updated_at']! as String)
              .isBefore(DateTime.parse(existing['updated_at'] as String))) {
        continue; // keep the newer server copy
      }
      t[key] = {...row, 'server_seq': ++_seq};
    }
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAfter(String table, int cursor, int limit) async {
    if (offline) throw const SyncException(SyncErrorCode.offline);
    final rows = (tables[table]?.values ?? const <Map<String, dynamic>>[])
        .where((r) => r['user_id'] == userId && (r['server_seq'] as int) > cursor)
        .toList()
      ..sort((a, b) => (a['server_seq'] as int).compareTo(b['server_seq'] as int));
    return rows.take(limit).map((r) => Map<String, dynamic>.of(r)).toList();
  }
}
