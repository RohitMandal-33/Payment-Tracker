import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/app_lock.dart';
import 'app/providers.dart';
import 'core/backup/cloud_config.dart';
import 'core/database/app_database.dart';
import 'core/notifications/reminder_service.dart';
import 'core/security/pin_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  registerFontLicenses();

  final db = AppDatabase.open();
  final settings = await (db.select(db.appSettings)..where((s) => s.id.equals(1))).getSingleOrNull();
  final pins = PinService(const SecureSecretStore());
  final startLocked = (settings?.pinEnabled ?? false) && await pins.hasPin();

  final reminders = ReminderService();
  await reminders.initialize();

  SupabaseClient? client;
  if (CloudConfig.isConfigured) {
    try {
      await Supabase.initialize(url: CloudConfig.url, publishableKey: CloudConfig.publishableKey);
      client = Supabase.instance.client;
    } catch (e) {
      CloudConfig.initError = e.toString();
      debugPrint('Cloud backup unavailable: $e');
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        reminderServiceProvider.overrideWithValue(reminders),
        supabaseClientProvider.overrideWithValue(client),
        initiallyLockedProvider.overrideWithValue(startLocked),
      ],
      child: const App(),
    ),
  );
}

/// The bundled fonts are under the SIL Open Font License; it is shown on the
/// app's licence page.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    final noto = await rootBundle.loadString('assets/licenses/OFL-Noto.txt');
    yield LicenseEntryWithLineBreaks(const ['Noto Sans', 'Noto Serif Devanagari'], noto);
    final rozha = await rootBundle.loadString('assets/licenses/OFL-RozhaOne.txt');
    yield LicenseEntryWithLineBreaks(const ['Rozha One'], rozha);
  });
}
