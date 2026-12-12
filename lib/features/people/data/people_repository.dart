import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/app_exception.dart';
import '../../../core/utils/clock.dart';
import '../../../shared/models/enums.dart';
import '../domain/person_models.dart';

class PeopleRepository {
  PeopleRepository(this._db, {Clock clock = const Clock(), IdGenerator ids = const IdGenerator()})
    : _clock = clock,
      _ids = ids;

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;

  $PeopleTable get _people => _db.people;
  $PaymentsTable get _payments => _db.payments;

  /// People matching [filter] with their all-time totals, sorted by name.
  Stream<List<PersonWithStats>> watchPeople(PeopleFilter filter) =>
      _peopleQuery(filter).watch().map(_mapStats);

  Future<List<PersonWithStats>> getPeople(PeopleFilter filter) async =>
      _mapStats(await _peopleQuery(filter).get());

  final _total = _sumExpr();
  final _count = _countExpr();
  final _last = _lastExpr();

  static Expression<int> _sumExpr() => const CustomExpression<int>('COALESCE(SUM(payments.amount), 0)');
  static Expression<int> _countExpr() => const CustomExpression<int>('COUNT(payments.id)');
  static Expression<int> _lastExpr() => const CustomExpression<int>('MAX(payments.created_at)');

  JoinedSelectStatement<HasResultSet, dynamic> _peopleQuery(PeopleFilter filter) {
    final query = _db.select(_people).join([
      leftOuterJoin(
        _payments,
        _payments.personId.equalsExp(_people.id) & _payments.deletedAt.isNull(),
        useColumns: false,
      ),
    ]);
    query.addColumns([_total, _count, _last]);

    Expression<bool> where =
        _people.deletedAt.isNull() & _people.isArchived.equals(filter.archived);
    if (filter.category != null) {
      where = where & _people.category.equalsValue(filter.category);
    }
    final q = filter.query.trim();
    if (q.isNotEmpty) {
      final pattern = '%${q.toLowerCase()}%';
      where = where & (_people.name.lower().like(pattern) | _people.phone.like('%$q%'));
    }
    query
      ..where(where)
      ..groupBy([_people.id])
      ..orderBy([OrderingTerm.asc(_people.name.collate(Collate.noCase))]);
    return query;
  }

  List<PersonWithStats> _mapStats(List<TypedResult> rows) => [
    for (final r in rows)
      PersonWithStats(
        person: r.readTable(_people),
        totalPaid: r.read(_total) ?? 0,
        paymentCount: r.read(_count) ?? 0,
        lastPaymentAt: switch (r.read(_last)) {
          final int ms => DateTime.fromMillisecondsSinceEpoch(ms),
          null => null,
        },
      ),
  ];

  Stream<Person?> watchPerson(String id) =>
      (_db.select(_people)..where((p) => p.id.equals(id))).watchSingleOrNull();

  Future<Person?> getPerson(String id) =>
      (_db.select(_people)..where((p) => p.id.equals(id))).getSingleOrNull();

  /// Other active people with exactly the same name (case-insensitive).
  Future<List<Person>> findSameName(String name, {String? excludeId}) {
    final query = _db.select(_people)
      ..where(
        (p) =>
            p.deletedAt.isNull() &
            p.name.lower().equals(name.trim().toLowerCase()) &
            (excludeId == null ? const Constant(true) : p.id.equals(excludeId).not()),
      );
    return query.get();
  }

  Future<String> addPerson(PersonInput input, {String? id}) async {
    final name = _validName(input.name);
    final now = _clock.now();
    final newId = id ?? _ids.newId();
    await _db.into(_people).insert(
      PeopleCompanion.insert(
        id: newId,
        name: name,
        category: input.category,
        phone: Value(cleanOptional(input.phone)),
        address: Value(cleanOptional(input.address)),
        notes: Value(cleanOptional(input.notes)),
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
      ),
    );
    return newId;
  }

  /// Updates details. Payments reference the person by ID, so renaming never
  /// disconnects their history.
  Future<void> updatePerson(String id, PersonInput input) async {
    final name = _validName(input.name);
    final count = await (_db.update(_people)..where((p) => p.id.equals(id))).write(
      PeopleCompanion(
        name: Value(name),
        category: Value(input.category),
        phone: Value(cleanOptional(input.phone)),
        address: Value(cleanOptional(input.address)),
        notes: Value(cleanOptional(input.notes)),
        updatedAt: Value(_clock.now()),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
    if (count == 0) throw const AppException(AppErrorCode.personNotFound);
  }

  Future<void> setArchived(String id, bool archived) async {
    await (_db.update(_people)..where((p) => p.id.equals(id))).write(
      PeopleCompanion(
        isArchived: Value(archived),
        updatedAt: Value(_clock.now()),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
  }

  /// Number of non-deleted payments recorded for the person.
  Future<int> countPayments(String personId) async {
    final count = _payments.id.count();
    final row = await (_db.selectOnly(_payments)
          ..addColumns([count])
          ..where(_payments.personId.equals(personId) & _payments.deletedAt.isNull()))
        .getSingle();
    return row.read(count) ?? 0;
  }

  /// Deletes a person without destroying history: the person and all of
  /// their payments are marked deleted in one transaction, which removes them
  /// from lists and totals. Both can be restored together later.
  Future<void> deletePerson(String id) async {
    await _db.transaction(() async {
      final now = _clock.now();
      await (_db.update(_payments)
            ..where((p) => p.personId.equals(id) & p.deletedAt.isNull()))
          .write(
            PaymentsCompanion(
              deletedAt: Value(now),
              updatedAt: Value(now),
              syncStatus: const Value(SyncStatus.pending),
            ),
          );
      final count = await (_db.update(_people)..where((p) => p.id.equals(id))).write(
        PeopleCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
      if (count == 0) throw const AppException(AppErrorCode.personNotFound);
    });
  }

  /// Restores a deleted person and the payments that were deleted with them.
  Future<void> restorePerson(String id) async {
    await _db.transaction(() async {
      final person = await getPerson(id);
      if (person == null) throw const AppException(AppErrorCode.personNotFound);
      final deletedAt = person.deletedAt;
      if (deletedAt == null) return;
      final now = _clock.now();
      await (_db.update(_payments)
            ..where(
              (p) =>
                  p.personId.equals(id) &
                  p.deletedAt.equals(deletedAt.millisecondsSinceEpoch),
            ))
          .write(
            PaymentsCompanion(
              deletedAt: const Value(null),
              updatedAt: Value(now),
              syncStatus: const Value(SyncStatus.pending),
            ),
          );
      await (_db.update(_people)..where((p) => p.id.equals(id))).write(
        PeopleCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
    });
  }

  Stream<List<Person>> watchDeletedPeople() =>
      (_db.select(_people)
            ..where((p) => p.deletedAt.isNotNull())
            ..orderBy([(p) => OrderingTerm.desc(p.deletedAt)]))
          .watch();

  String _validName(String name) {
    final t = name.trim();
    if (t.isEmpty) throw const AppException(AppErrorCode.nameRequired);
    return t.length > 120 ? t.substring(0, 120) : t;
  }
}
