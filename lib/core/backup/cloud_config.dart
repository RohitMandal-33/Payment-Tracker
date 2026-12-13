import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase project settings, supplied at build time:
///
/// ```
/// flutter build apk \
///   --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///   --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
/// ```
///
/// Only the public (publishable / anon) key belongs in the app. Row Level
/// Security on the server limits every account to its own rows. Never put a
/// service-role key in the app.
class CloudConfig {
  CloudConfig._();

  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  /// Set by main() when the keys are present but Supabase failed to start.
  static String? initError;

  /// Short plain-text reason shown when cloud backup is unavailable.
  static String get diagnostic => isConfigured
      ? (initError == null ? 'keys in build: yes' : 'keys in build: yes, but startup failed: $initError')
      : 'keys in build: no (this phone is running an older build)';
}

/// Sign-in for cloud backup. All methods are no-ops when not configured.
class CloudAuth {
  CloudAuth(this.client);

  /// Null when cloud backup is not configured in this build.
  final SupabaseClient? client;

  bool get isConfigured => client != null;

  User? get currentUser => client?.auth.currentUser;

  Stream<User?> watchUser() async* {
    final c = client;
    if (c == null) {
      yield null;
      return;
    }
    yield c.auth.currentUser;
    yield* c.auth.onAuthStateChange.map((state) => state.session?.user);
  }

  Future<void> signIn(String email, String password) async {
    await client!.auth.signInWithPassword(email: email.trim(), password: password);
  }

  /// Returns true when the account is ready to use (no email confirmation).
  Future<bool> signUp(String email, String password) async {
    final response = await client!.auth.signUp(email: email.trim(), password: password);
    return response.session != null;
  }

  Future<void> signOut() async => client?.auth.signOut();
}
