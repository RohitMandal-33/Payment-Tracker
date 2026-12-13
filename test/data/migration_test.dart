import 'dart:io';

import 'package:business_payment_register/core/database/app_database.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

void main() {
  test('a version 2 database upgrades to 3 without losing payments', () async {
    final dir = Directory.systemTemp.createTempSync('db_upgrade_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/app.sqlite');

    // A fresh database, then turned back into what version 2 looked like:
    // no goods columns, user_version 2, and a stored payment.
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
  });
}
