import 'package:supabase_flutter/supabase_flutter.dart';

/// Cloud storage used by the sync service. Abstracted so tests can use an
/// in-memory fake.
abstract class RemoteStore {
  /// The signed-in cloud account, or null.
  String? get userId;

  /// Inserts or updates rows. The server keeps whichever copy of a row has
  /// the newer `updated_at`.
  Future<void> upsert(String table, List<Map<String, Object?>> rows);

  /// Rows changed after [cursor] (a server sequence number), oldest first.
  Future<List<Map<String, dynamic>>> fetchAfter(String table, int cursor, int limit);
}

class SupabaseRemoteStore implements RemoteStore {
  SupabaseRemoteStore(this._client);

  final SupabaseClient _client;

  @override
  String? get userId => _client.auth.currentUser?.id;

  @override
  Future<void> upsert(String table, List<Map<String, Object?>> rows) async {
    if (rows.isEmpty) return;
    await _client.from(table).upsert(rows, onConflict: 'user_id,id');
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAfter(String table, int cursor, int limit) async {
    final uid = userId;
    if (uid == null) throw const AuthException('Not signed in');
    final rows = await _client
        .from(table)
        .select()
        .eq('user_id', uid)
        .gt('server_seq', cursor)
        .order('server_seq', ascending: true)
        .limit(limit);
    return rows;
  }
}
