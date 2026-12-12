import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Key-value storage for the PIN hash. Abstracted for tests.
abstract class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Android Keystore-backed storage.
class SecureSecretStore implements SecretStore {
  const SecureSecretStore([this._storage = const FlutterSecureStorage()]);
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);
  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);
  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Stores only a salted, stretched hash of the PIN, never the PIN itself.
class PinService {
  PinService(this._store);

  final SecretStore _store;
  static const _key = 'app_pin_v1';
  static const _rounds = 20000;

  Future<bool> hasPin() async => (await _store.read(_key)) != null;

  Future<void> setPin(String pin) async {
    final random = Random.secure();
    final salt = base64Encode(List<int>.generate(16, (_) => random.nextInt(256)));
    await _store.write(_key, '$salt:${hashPin(salt, pin)}');
  }

  Future<bool> verify(String pin) async {
    final stored = await _store.read(_key);
    if (stored == null) return false;
    final i = stored.indexOf(':');
    if (i < 0) return false;
    final expected = stored.substring(i + 1);
    final actual = hashPin(stored.substring(0, i), pin);
    // Constant-time comparison.
    if (expected.length != actual.length) return false;
    var diff = 0;
    for (var j = 0; j < expected.length; j++) {
      diff |= expected.codeUnitAt(j) ^ actual.codeUnitAt(j);
    }
    return diff == 0;
  }

  Future<void> clear() => _store.delete(_key);

  static String hashPin(String salt, String pin) {
    List<int> bytes = utf8.encode('$salt:$pin');
    for (var i = 0; i < _rounds; i++) {
      bytes = sha256.convert(bytes).bytes;
    }
    return base64Encode(bytes);
  }
}
