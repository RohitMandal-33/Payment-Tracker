import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../utils/clock.dart';
import 'local_backup_service.dart';

/// Saves a complete backup file by itself, once a day and after changes,
/// to Download/Business Payment Register on the phone. The last
/// [keepDays] days are kept. The files stay even if the app is uninstalled,
/// and "Restore from file" reads them back.
///
/// Android 10 and later only; on older phones nothing is saved.
class AutoBackupService {
  AutoBackupService(this._backups, {Clock clock = const Clock(), MethodChannel? channel})
    : _clock = clock,
      _channel = channel ?? const MethodChannel('business_payment_register/auto_backup');

  static const keepDays = 7;

  final LocalBackupService _backups;
  final Clock _clock;
  final MethodChannel _channel;
  bool _saving = false;

  /// When the newest automatic file was saved, or null if there is none yet.
  final lastSaved = ValueNotifier<DateTime?>(null);

  bool get _supported => !kIsWeb && Platform.isAndroid;

  /// Reads the newest file's time, and saves today's file if it is missing.
  Future<void> start() async {
    if (!_supported) return;
    try {
      final ms = await _channel.invokeMethod<int>('latest');
      lastSaved.value = ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
    } catch (e) {
      debugPrint('Automatic backup unavailable: $e');
      return;
    }
    final last = lastSaved.value;
    final now = _clock.now();
    if (last == null || last.year != now.year || last.month != now.month || last.day != now.day) {
      await saveNow();
    }
  }

  /// Saves today's file now, replacing an earlier copy from today.
  Future<void> saveNow() async {
    if (!_supported || _saving) return;
    _saving = true;
    try {
      final doc = await _backups.export(recordExport: false);
      final now = _clock.now();
      String two(int n) => n.toString().padLeft(2, '0');
      final saved = await _channel.invokeMethod<bool>('save', {
        'fileName': 'auto-backup-${now.year}-${two(now.month)}-${two(now.day)}.json',
        'bytes': Uint8List.fromList(utf8.encode(doc.json)),
        'keep': keepDays,
      });
      if (saved ?? false) lastSaved.value = now;
    } catch (e) {
      debugPrint('Automatic backup failed: $e');
    } finally {
      _saving = false;
    }
  }

  void dispose() => lastSaved.dispose();
}
