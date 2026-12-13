/// Built-in expense categories.
///
/// IDs and the seed timestamp are fixed so that every installation creates
/// exactly the same rows. Restoring a backup on a new phone then matches these
/// rows instead of creating duplicates, and any change the owner made (which
/// always has a later `updated_at`) wins.
class DefaultExpenseCategory {
  const DefaultExpenseCategory({
    required this.id,
    required this.systemKey,
    required this.englishName,
    required this.iconKey,
    required this.sortOrder,
  });

  final String id;
  final String systemKey;
  final String englishName;
  final String iconKey;
  final int sortOrder;
}

class DefaultExpenseCategories {
  DefaultExpenseCategories._();

  static final DateTime seedTime = DateTime.utc(2024, 1, 1);

  static const fuelId = '00000000-0000-4000-8000-000000000001';
  static const packagingId = '00000000-0000-4000-8000-000000000002';
  static const foodId = '00000000-0000-4000-8000-000000000003';
  static const transportId = '00000000-0000-4000-8000-000000000004';
  static const vehicleId = '00000000-0000-4000-8000-000000000005';
  static const materialsId = '00000000-0000-4000-8000-000000000006';
  static const otherId = '00000000-0000-4000-8000-000000000007';

  static const all = <DefaultExpenseCategory>[
    DefaultExpenseCategory(
      id: fuelId,
      systemKey: 'fuel',
      englishName: 'Fuel (Petrol / Diesel)',
      iconKey: 'fuel',
      sortOrder: 1,
    ),
    DefaultExpenseCategory(
      id: packagingId,
      systemKey: 'packaging',
      englishName: 'Sacks and Packaging',
      iconKey: 'packaging',
      sortOrder: 2,
    ),
    DefaultExpenseCategory(
      id: foodId,
      systemKey: 'food',
      englishName: 'Food and Refreshments',
      iconKey: 'food',
      sortOrder: 3,
    ),
    DefaultExpenseCategory(
      id: transportId,
      systemKey: 'transport',
      englishName: 'Transport',
      iconKey: 'transport',
      sortOrder: 4,
    ),
    DefaultExpenseCategory(
      id: vehicleId,
      systemKey: 'vehicle',
      englishName: 'Vehicle Maintenance',
      iconKey: 'vehicle',
      sortOrder: 5,
    ),
    DefaultExpenseCategory(
      id: materialsId,
      systemKey: 'materials',
      englishName: 'Business Materials',
      iconKey: 'materials',
      sortOrder: 6,
    ),
    DefaultExpenseCategory(
      id: otherId,
      systemKey: 'other',
      englishName: 'Other',
      iconKey: 'other',
      sortOrder: 7,
    ),
  ];
}

/// Built-in products. Fixed IDs and seed time for the same reason as the
/// expense categories: every phone creates identical rows.
class DefaultProduct {
  const DefaultProduct({required this.id, required this.systemKey, required this.englishName});

  final String id;
  final String systemKey;
  final String englishName;
}

class DefaultProducts {
  DefaultProducts._();

  static final DateTime seedTime = DateTime.utc(2024, 1, 1);

  static const paddyId = '00000000-0000-4000-8000-000000000101';
  static const maizeId = '00000000-0000-4000-8000-000000000102';
  static const juteId = '00000000-0000-4000-8000-000000000103';
  static const wheatId = '00000000-0000-4000-8000-000000000104';
  static const riceId = '00000000-0000-4000-8000-000000000105';

  static const all = <DefaultProduct>[
    DefaultProduct(id: paddyId, systemKey: 'paddy', englishName: 'Paddy'),
    DefaultProduct(id: maizeId, systemKey: 'maize', englishName: 'Maize'),
    DefaultProduct(id: juteId, systemKey: 'jute', englishName: 'Jute'),
    DefaultProduct(id: wheatId, systemKey: 'wheat', englishName: 'Wheat'),
    DefaultProduct(id: riceId, systemKey: 'rice', englishName: 'Rice'),
  ];
}
