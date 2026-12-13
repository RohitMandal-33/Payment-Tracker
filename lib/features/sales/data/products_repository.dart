import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/app_exception.dart';
import '../../../core/utils/clock.dart';
import '../../../shared/models/enums.dart';
import '../domain/sales_models.dart';

class ProductsRepository {
  ProductsRepository(this._db, {Clock clock = const Clock(), IdGenerator ids = const IdGenerator()})
    : _clock = clock,
      _ids = ids;

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;

  /// Every product, archived ones last.
  Stream<List<Product>> watchProducts() => _db.watchTables([_db.products], getProducts);

  Future<List<Product>> getProducts() => (_db.select(_db.products)
        ..orderBy([
          (p) => OrderingTerm.asc(p.isArchived),
          (p) => OrderingTerm.asc(p.createdAt),
          (p) => OrderingTerm.asc(p.name),
        ]))
      .get();

  Future<Product?> getProduct(String id) =>
      (_db.select(_db.products)..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<String> addProduct(String name, {String unit = 'KG', String? id}) async {
    final productId = id ?? _ids.newId();
    final clean = _name(name);
    final cleanUnit = _unit(unit);
    await _db.transaction(() async {
      if (await getProduct(productId) != null) return;
      await _requireUniqueName(clean);
      final now = _clock.now();
      await _db.into(_db.products).insert(
        ProductsCompanion.insert(
          id: productId,
          name: clean,
          defaultUnit: Value(cleanUnit),
          createdAt: now,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
        ),
      );
    });
    return productId;
  }

  /// Renaming a built-in product makes it a normal one (no translation).
  Future<void> updateProduct(String id, {required String name, required String unit}) async {
    final clean = _name(name);
    final cleanUnit = _unit(unit);
    await _db.transaction(() async {
      final existing = await getProduct(id);
      if (existing == null) throw const AppException(AppErrorCode.productNotFound);
      if (existing.name.toLowerCase() != clean.toLowerCase()) await _requireUniqueName(clean);
      await (_db.update(_db.products)..where((p) => p.id.equals(id))).write(
        ProductsCompanion(
          name: Value(clean),
          defaultUnit: Value(cleanUnit),
          systemKey: existing.name == clean ? const Value.absent() : const Value(null),
          updatedAt: Value(_clock.now()),
          syncStatus: const Value(SyncStatus.pending),
        ),
      );
    });
  }

  /// Archived products disappear from the sale form but stay in old sales
  /// and reports.
  Future<void> setArchived(String id, bool archived) async {
    final count = await (_db.update(_db.products)..where((p) => p.id.equals(id))).write(
      ProductsCompanion(
        isArchived: Value(archived),
        updatedAt: Value(_clock.now()),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );
    if (count == 0) throw const AppException(AppErrorCode.productNotFound);
  }

  /// Units to offer: the standard ones, then any custom unit already used.
  Future<List<String>> knownUnits() async {
    final units = <String>[...defaultUnits];
    final seen = {for (final u in units) u.toLowerCase()};
    final fromItems = await (_db.selectOnly(_db.saleItems, distinct: true)
          ..addColumns([_db.saleItems.unit]))
        .get();
    final fromProducts = await (_db.selectOnly(_db.products, distinct: true)
          ..addColumns([_db.products.defaultUnit]))
        .get();
    final extra = <String>[
      for (final r in fromItems) r.read(_db.saleItems.unit)!,
      for (final r in fromProducts) r.read(_db.products.defaultUnit)!,
    ]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    for (final u in extra) {
      if (seen.add(u.toLowerCase())) units.add(u);
    }
    return units;
  }

  Future<void> _requireUniqueName(String name) async {
    final dup = await (_db.select(_db.products)
          ..where((p) => p.name.lower().equals(name.toLowerCase()))
          ..limit(1))
        .get();
    if (dup.isNotEmpty) throw const AppException(AppErrorCode.duplicateName);
  }

  String _name(String raw) {
    final name = raw.trim();
    if (name.isEmpty) throw const AppException(AppErrorCode.nameRequired);
    return name.length > 80 ? name.substring(0, 80) : name;
  }

  String _unit(String raw) {
    final unit = raw.trim();
    if (unit.isEmpty) return 'KG';
    return unit.length > 40 ? unit.substring(0, 40) : unit;
  }
}
