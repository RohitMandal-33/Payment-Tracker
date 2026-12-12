import 'dart:convert';

import 'package:business_payment_register/core/backup/cloud_sync_service.dart';
import 'package:business_payment_register/core/backup/local_backup_service.dart';
import 'package:business_payment_register/core/backup/record_codec.dart';
import 'package:business_payment_register/core/backup/remote_store.dart';
import 'package:business_payment_register/core/database/default_data.dart';
import 'package:business_payment_register/core/utils/date_ranges.dart';
import 'package:business_payment_register/features/expenses/domain/expense_models.dart';
import 'package:business_payment_register/features/people/domain/person_models.dart';
import 'package:business_payment_register/features/payments/domain/payment_models.dart';
import 'package:business_payment_register/shared/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_db.dart';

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

void main() {
  Future<void> seedBusiness(TestRepos r) async {
    final ram = await r.people.addPerson(
      const PersonInput(name: 'Ram', category: PersonCategory.driver, phone: '9800000000'),
    );
    final sita = await r.people.addPerson(
      const PersonInput(name: 'सीता', category: PersonCategory.labour),
    );
    await r.payments.addPayment(
      PaymentInput(
        personId: ram,
        amount: 450000,
        type: PaymentType.advance,
        purpose: 'Diesel / Fuel',
        remarks: 'Pokhara trip',
        date: r.clock.now(),
      ),
    );
    final deleted = await r.payments.addPayment(
      PaymentInput(personId: sita, amount: 80000, type: PaymentType.normal, purpose: 'दैनिक ज्याला', date: r.clock.now()),
    );
    await r.payments.deletePayment(deleted);
    final custom = await r.categories.addCategory('Electricity', 'other');
    await r.expenses.addExpense(
      ExpenseInput(categoryId: custom, amount: 150050, description: 'Bill', vendorName: 'NEA', date: r.clock.now()),
    );
    await r.expenses.addExpense(
      ExpenseInput(
        categoryId: DefaultExpenseCategories.packagingId,
        amount: 120000,
        description: 'Sacks',
        date: r.clock.now(),
      ),
    );
  }

  group('local backup file', () {
    test('round trip restores everything on a new phone', () async {
      final a = TestRepos.create();
      final b = TestRepos.create();
      addTearDown(a.db.close);
      addTearDown(b.db.close);
      await seedBusiness(a);

      final doc = await LocalBackupService(a.db, clock: a.clock).export();
      expect(doc.fileName, endsWith('.json'));
      expect(doc.counts[SyncTables.payments], 2);

      final service = LocalBackupService(b.db, clock: b.clock);
      final preview = service.parse(doc.json);
      final result = await service.restore(preview);
      expect(result.inserted, 2 + 1 + 2 + 2); // people, custom category, payments, expenses
      expect(result.unchanged, DefaultExpenseCategories.all.length);

      final now = b.clock.now();
      final before = await a.reports.loadReport(DateRange.day(now));
      final after = await b.reports.loadReport(DateRange.day(now));
      expect(after.payments.total, before.payments.total);
      expect(after.payments.advance, 450000);
      expect(after.expenses.total, 270050);
      expect(after.paymentRows.single.payment.remarks, 'Pokhara trip');
      final deleted = await b.payments.watchDeletedPayments().first;
      expect(deleted.single.payment.purpose, 'दैनिक ज्याला');
    });

    test('tampered or foreign files are rejected before anything changes', () async {
      final a = TestRepos.create();
      addTearDown(a.db.close);
      await seedBusiness(a);
      final service = LocalBackupService(a.db, clock: a.clock);
      final doc = await service.export();

      final tampered = doc.json.replaceFirst('450000', '950000');
      expect(
        () => service.parse(tampered),
        throwsA(isA<BackupValidationException>().having((e) => e.problem, 'problem', BackupProblem.checksumMismatch)),
      );
      expect(
        () => service.parse('{"hello": 1}'),
        throwsA(isA<BackupValidationException>().having((e) => e.problem, 'problem', BackupProblem.notABackup)),
      );
      expect(
        () => service.parse('not json'),
        throwsA(isA<BackupValidationException>()),
      );

      // Valid checksum but an invalid record (amount = 0).
      final map = jsonDecode(doc.json) as Map<String, dynamic>;
      final data = map['data'] as Map<String, dynamic>;
      ((data[SyncTables.payments] as List).first as Map<String, dynamic>)['amount'] = 0;
      map['checksum'] = LocalBackupService.checksumOf(data);
      expect(
        () => service.parse(jsonEncode(map)),
        throwsA(isA<BackupValidationException>().having((e) => e.problem, 'problem', BackupProblem.invalidRecord)),
      );

      // Newer format version.
      final future = jsonDecode(doc.json) as Map<String, dynamic>..['format_version'] = 99;
      expect(
        () => service.parse(jsonEncode(future)),
        throwsA(isA<BackupValidationException>().having((e) => e.problem, 'problem', BackupProblem.newerVersion)),
      );
    });

    test('an older backup never overwrites newer local data', () async {
      final r = TestRepos.create();
      addTearDown(r.db.close);
      final id = await r.people.addPerson(const PersonInput(name: 'Old Name', category: PersonCategory.client));
      final service = LocalBackupService(r.db, clock: r.clock);
      final oldBackup = service.parse((await service.export()).json);

      r.clock.advance(const Duration(hours: 1));
      await r.people.updatePerson(id, const PersonInput(name: 'New Name', category: PersonCategory.client));
      final result = await service.restore(oldBackup);
      expect(result.keptLocal, 1);
      expect((await r.people.getPerson(id))!.name, 'New Name');
    });
  });

  group('cloud sync', () {
    test('backs up, then restores onto a new phone, and conflicts resolve newest-wins', () async {
      final remote = FakeRemoteStore(userId: 'user-1');
      final phone1 = TestRepos.create();
      final phone2 = TestRepos.create();
      addTearDown(phone1.db.close);
      addTearDown(phone2.db.close);
      await seedBusiness(phone1);

      final sync1 = CloudSyncService(phone1.db, remote, clock: phone1.clock);
      expect(await sync1.pendingCount(), greaterThan(0));
      final report = await sync1.sync();
      expect(report.pushed, greaterThan(0));
      expect(await sync1.pendingCount(), 0);
      final meta = await sync1.watchMeta().first;
      expect(meta.lastSuccessfulBackupAt, isNotNull);
      expect(meta.lastError, isNull);

      // New phone restores from the cloud.
      final sync2 = CloudSyncService(phone2.db, remote, clock: phone2.clock);
      await sync2.sync(fullRestore: true);
      final now = phone2.clock.now();
      final restored = await phone2.reports.loadReport(DateRange.day(now));
      expect(restored.payments.total, 450000);
      expect(restored.expenses.total, 270050);

      // Phone 2 edits a person later than phone 1 does.
      final person = (await phone1.people.findSameName('Ram')).single;
      phone1.clock.advance(const Duration(minutes: 1));
      await phone1.people.updatePerson(person.id, const PersonInput(name: 'Ram (old edit)', category: PersonCategory.driver));
      phone2.clock.advance(const Duration(minutes: 2));
      await phone2.people.updatePerson(person.id, const PersonInput(name: 'Ram (new edit)', category: PersonCategory.driver));

      await sync2.sync();
      await sync1.sync(); // phone 1's older edit must not win
      await sync2.sync();
      expect((await phone1.people.getPerson(person.id))!.name, 'Ram (new edit)');
      expect((await phone2.people.getPerson(person.id))!.name, 'Ram (new edit)');
    });

    test('failure keeps local data and records the error; retry succeeds', () async {
      final remote = FakeRemoteStore(userId: 'user-1')..offline = true;
      final r = TestRepos.create();
      addTearDown(r.db.close);
      await seedBusiness(r);
      final sync = CloudSyncService(r.db, remote, clock: r.clock);

      await expectLater(sync.sync(), throwsA(isA<SyncException>()));
      var meta = await sync.watchMeta().first;
      expect(SyncException.decode(meta.lastError)!.code, SyncErrorCode.offline);
      expect(meta.lastSuccessfulBackupAt, isNull);
      expect(await r.payments.getPayments(const PaymentFilter()), hasLength(1));
      expect(await sync.pendingCount(), greaterThan(0));

      remote.offline = false;
      await sync.sync();
      meta = await sync.watchMeta().first;
      expect(meta.lastError, isNull);
      expect(await sync.pendingCount(), 0);
    });

    test('signing into another account uploads everything to it', () async {
      final remote = FakeRemoteStore(userId: 'user-1');
      final r = TestRepos.create();
      addTearDown(r.db.close);
      await seedBusiness(r);
      final sync = CloudSyncService(r.db, remote, clock: r.clock);
      await sync.sync();
      remote.userId = 'user-2';
      final report = await sync.sync();
      expect(report.pushed, greaterThanOrEqualTo(7));
      final user2People =
          remote.tables[SyncTables.people]!.values.where((row) => row['user_id'] == 'user-2');
      expect(user2People, hasLength(2));
    });

    test('a corrupt cloud record aborts the restore without partial changes', () async {
      final remote = FakeRemoteStore(userId: 'user-1');
      await remote.upsert(SyncTables.people, [
        {
          'user_id': 'user-1',
          'id': '11111111-1111-4111-8111-111111111111',
          'name': '',
          'category': 'driver',
          'is_archived': false,
          'created_at': '2026-12-01T00:00:00Z',
          'updated_at': '2026-12-01T00:00:00Z',
        },
      ]);
      final r = TestRepos.create();
      addTearDown(r.db.close);
      final sync = CloudSyncService(r.db, remote, clock: r.clock);
      await expectLater(
        sync.sync(),
        throwsA(isA<SyncException>().having((e) => e.code, 'code', SyncErrorCode.integrity)),
      );
      expect(await r.people.getPeople(const PeopleFilter()), isEmpty);
    });
  });
}
