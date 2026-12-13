import '../../../core/database/app_database.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../shared/models/enums.dart';
import '../../sales/domain/sales_models.dart' show Qty;

/// What a payment is for, when the owner pays for goods: the quantity, the
/// unit and the rate per unit. For an advance it is what was promised.
class GoodsInput {
  const GoodsInput({this.name, required this.quantityMilli, required this.unit, required this.ratePaisa});

  /// Product name as it should be remembered (a copy, not a link).
  final String? name;

  /// Thousandths of [unit].
  final int quantityMilli;
  final String unit;

  /// Paisa per [unit].
  final int ratePaisa;

  /// Quantity × rate in paisa, or null if it would be out of range.
  int? get value => Qty.lineTotal(quantityMilli, ratePaisa);
}

/// Goods details of a stored payment.
extension PaymentGoods on Payment {
  bool get hasGoods => goodsQuantityMilli != null && goodsRate != null && goodsUnit != null;

  /// Quantity × rate in paisa.
  int? get goodsValue => hasGoods ? Qty.lineTotal(goodsQuantityMilli!, goodsRate!) : null;
}

class PaymentInput {
  const PaymentInput({
    required this.personId,
    required this.amount,
    required this.type,
    required this.purpose,
    required this.date,
    this.remarks,
    this.goods,
  });

  /// Optional: what was bought, or for an advance what was promised.
  final GoodsInput? goods;

  final String personId;

  /// Paisa.
  final int amount;
  final PaymentType type;
  final String purpose;
  final String? remarks;

  /// Payment date and time (local).
  final DateTime date;
}

class PaymentWithPerson {
  const PaymentWithPerson(this.payment, this.person);
  final Payment payment;
  final Person person;
}

class PaymentFilter {
  const PaymentFilter({
    this.range,
    this.personId,
    this.category,
    this.type,
    this.search = '',
  });

  final DateRange? range;
  final String? personId;
  final PersonCategory? category;
  final PaymentType? type;
  final String search;

  PaymentFilter copyWith({
    DateRange? Function()? range,
    String? Function()? personId,
    PersonCategory? Function()? category,
    PaymentType? Function()? type,
    String? search,
  }) => PaymentFilter(
    range: range != null ? range() : this.range,
    personId: personId != null ? personId() : this.personId,
    category: category != null ? category() : this.category,
    type: type != null ? type() : this.type,
    search: search ?? this.search,
  );

  @override
  bool operator ==(Object other) =>
      other is PaymentFilter &&
      other.range == range &&
      other.personId == personId &&
      other.category == category &&
      other.type == type &&
      other.search == search;

  @override
  int get hashCode => Object.hash(range, personId, category, type, search);
}

/// Totals for a set of payments.
///
/// Total paid = sum of all non-deleted payments. Advance and normal are
/// tracked separately and always add up to the total.
class PaymentTotals {
  const PaymentTotals({
    required this.total,
    required this.advance,
    required this.normal,
    required this.count,
    required this.byCategory,
    required this.countByCategory,
  });

  factory PaymentTotals.from(Iterable<PaymentWithPerson> rows) {
    var total = 0, advance = 0, normal = 0, count = 0;
    final byCategory = {for (final c in PersonCategory.values) c: 0};
    final countByCategory = {for (final c in PersonCategory.values) c: 0};
    for (final row in rows) {
      final p = row.payment;
      if (p.deletedAt != null) continue;
      total += p.amount;
      count++;
      if (p.paymentType == PaymentType.advance) {
        advance += p.amount;
      } else {
        normal += p.amount;
      }
      byCategory[row.person.category] = byCategory[row.person.category]! + p.amount;
      countByCategory[row.person.category] = countByCategory[row.person.category]! + 1;
    }
    return PaymentTotals(
      total: total,
      advance: advance,
      normal: normal,
      count: count,
      byCategory: byCategory,
      countByCategory: countByCategory,
    );
  }

  static const empty = PaymentTotals(
    total: 0,
    advance: 0,
    normal: 0,
    count: 0,
    byCategory: {},
    countByCategory: {},
  );

  final int total;
  final int advance;
  final int normal;
  final int count;
  final Map<PersonCategory, int> byCategory;
  final Map<PersonCategory, int> countByCategory;

  int forCategory(PersonCategory c) => byCategory[c] ?? 0;
}
