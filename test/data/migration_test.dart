import 'dart:io';

import 'package:business_payment_register/core/database/app_database.dart';
import 'package:business_payment_register/core/format/numerals.dart';
import 'package:business_payment_register/features/sales/data/reminders_repository.dart';
import 'package:business_payment_register/shared/models/enums.dart';
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

void main() {
  test('a version 2 database upgrades to 3 without losing payments', () async {
    final dir = Directory.systemTemp.createTempSync('db_upgrade_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/app.sqlite');

    // A fresh database, then turned back into what version 2 looked like:
    // no goods columns, no display settings, user_version 2, and a stored
    // payment.
    var db = AppDatabase(DatabaseConnection(NativeDatabase(file), closeStreamsSynchronously: true));
    await db.customStatement('SELECT 1'); // creates the schema
    await db.close();

    final v2 = raw.sqlite3.open(file.path);
    v2.execute('''
      INSERT INTO people (id, name, category, is_archived, created_at, updated_at, sync_status)
      VALUES ('p1', 'Hari', 'client', 0, 1, 1, 'pending');
    ''');
    v2.execute('''
      INSERT INTO payments (id, person_id, amount, payment_type, purpose, payment_date, created_at, updated_at, sync_status)
      VALUES ('pay1', 'p1', 150000, 'advance', 'Paddy advance', 1000, 1000, 1000, 'synced');
    ''');
    for (final c in ['goods_name', 'goods_quantity_milli', 'goods_unit', 'goods_rate']) {
      v2.execute('ALTER TABLE payments DROP COLUMN $c');
    }
    _dropDisplaySettings(v2);
    v2.execute('PRAGMA user_version = 2');
    v2.close();

    db = AppDatabase(DatabaseConnection(NativeDatabase(file), closeStreamsSynchronously: true));
    addTearDown(db.close);
    final rows = await db.select(db.payments).get();
    expect(rows, hasLength(1));
    expect(rows.single.amount, 150000);
    expect(rows.single.goodsRate, isNull);

    // The new columns work after the upgrade.
    await db.customStatement(
      "UPDATE payments SET goods_name = 'Paddy', goods_quantity_milli = 2000000, goods_unit = 'KG', goods_rate = 3500",
    );
    final after = (await db.select(db.payments).get()).single;
    expect((after.goodsName, after.goodsQuantityMilli, after.goodsUnit, after.goodsRate), ('Paddy', 2000000, 'KG', 3500));
    final settings = await db.select(db.appSettings).getSingle();
    expect(settings.numeralSystem, NumeralSystem.international);
  });

  test('a version 3 database upgrades to 4 and keeps every setting', () async {
    final dir = Directory.systemTemp.createTempSync('db_upgrade_v4_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(DatabaseConnection(NativeDatabase(file), closeStreamsSynchronously: true));
    await db.customStatement('SELECT 1');
    await db.close();

    // What an installed 1.1.3 looks like: Nepali chosen, PIN on, reminder
    // moved to 7 PM, onboarding done, and a stored payment.
    final v3 = raw.sqlite3.open(file.path);
    v3.execute('''
      UPDATE app_settings SET preferred_language = 'ne', pin_enabled = 1, reminder_minutes = 1140,
        onboarding_done = 1 WHERE id = 1;
    ''');
    v3.execute('''
      INSERT INTO people (id, name, category, is_archived, created_at, updated_at, sync_status)
      VALUES ('p1', 'Hari', 'client', 0, 1, 1, 'pending');
    ''');
    v3.execute('''
      INSERT INTO payments (id, person_id, amount, payment_type, purpose, payment_date, created_at, updated_at, sync_status)
      VALUES ('pay1', 'p1', 150000, 'advance', 'Paddy advance', 1000, 1000, 1000, 'synced');
    ''');
    _dropDisplaySettings(v3);
    v3.execute('PRAGMA user_version = 3');
    v3.close();

    db = AppDatabase(DatabaseConnection(NativeDatabase(file), closeStreamsSynchronously: true));
    addTearDown(db.close);
    final s = await db.select(db.appSettings).getSingle();
    expect((s.preferredLanguage, s.pinEnabled, s.reminderMinutes, s.onboardingDone), ('ne', true, 1140, true));
    // Existing installs keep the digits they had; dates lead in Bikram Sambat.
    expect((s.numeralSystem, s.calendarSystem, s.sunMode), (NumeralSystem.international, CalendarSystem.bs, false));
    expect((await db.select(db.payments).get()).single.amount, 150000);

    // The new settings can be changed and read back.
    await (db.update(db.appSettings)..where((t) => t.id.equals(1))).write(
      const AppSettingsCompanion(
        numeralSystem: Value(NumeralSystem.nepali),
        calendarSystem: Value(CalendarSystem.ad),
        sunMode: Value(true),
      ),
    );
    final changed = await db.select(db.appSettings).getSingle();
    expect((changed.numeralSystem, changed.calendarSystem, changed.sunMode), (NumeralSystem.nepali, CalendarSystem.ad, true));
  });

  test('a version 4 database upgrades to 5 and can hide amounts and hold reminders', () async {
    final dir = Directory.systemTemp.createTempSync('db_upgrade_v5_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/app.sqlite');

    var db = AppDatabase(DatabaseConnection(NativeDatabase(file), closeStreamsSynchronously: true));
    await db.customStatement('SELECT 1');
    await db.close();

    final v4 = raw.sqlite3.open(file.path);
    v4.execute('UPDATE app_settings SET sun_mode = 1, onboarding_done = 1 WHERE id = 1');
    v4.execute('ALTER TABLE app_settings DROP COLUMN hide_amounts');
    v4.execute('DROP TABLE reminders');
    v4.execute('PRAGMA user_version = 4');
    v4.close();

    db = AppDatabase(DatabaseConnection(NativeDatabase(file), closeStreamsSynchronously: true));
    addTearDown(db.close);
    final s = await db.select(db.appSettings).getSingle();
    expect((s.sunMode, s.onboardingDone, s.hideAmounts), (true, true, false));

    final reminders = RemindersRepository(db);
    await reminders.set('c1', ReminderKind.customer, DateTime(2026, 7, 1, 15));
    await reminders.set('c1', ReminderKind.customer, DateTime(2026, 7, 4));
    expect((await reminders.getAll()).single.remindOn, DateTime(2026, 7, 4));
    await reminders.clear('c1');
    expect(await reminders.getAll(), isEmpty);
  });
}

/// Removes what schemas 4 and 5 added.
void _dropDisplaySettings(raw.Database db) {
  for (final c in ['numeral_system', 'calendar_system', 'sun_mode', 'hide_amounts']) {
    db.execute('ALTER TABLE app_settings DROP COLUMN $c');
  }
  db.execute('DROP TABLE reminders');
}
