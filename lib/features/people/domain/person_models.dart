import '../../../core/database/app_database.dart';
import '../../../shared/models/enums.dart';

/// What the owner types when adding or editing a person.
class PersonInput {
  const PersonInput({
    required this.name,
    required this.category,
    this.phone,
    this.address,
    this.notes,
  });

  final String name;
  final PersonCategory category;
  final String? phone;
  final String? address;
  final String? notes;
}

/// A person plus their all-time payment totals.
class PersonWithStats {
  const PersonWithStats({
    required this.person,
    required this.totalPaid,
    required this.paymentCount,
    this.lastPaymentAt,
  });

  final Person person;
  final int totalPaid;
  final int paymentCount;

  /// When the most recent payment to this person was recorded.
  final DateTime? lastPaymentAt;
}

class PeopleFilter {
  const PeopleFilter({this.query = '', this.category, this.archived = false});

  final String query;
  final PersonCategory? category;
  final bool archived;

  @override
  bool operator ==(Object other) =>
      other is PeopleFilter &&
      other.query == query &&
      other.category == category &&
      other.archived == archived;

  @override
  int get hashCode => Object.hash(query, category, archived);
}
