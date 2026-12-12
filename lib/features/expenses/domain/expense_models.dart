import '../../../core/database/app_database.dart';
import '../../../core/utils/date_ranges.dart';

class ExpenseInput {
  const ExpenseInput({
    required this.categoryId,
    required this.amount,
    required this.description,
    required this.date,
    this.remarks,
    this.vendorName,
  });

  final String categoryId;

  /// Paisa.
  final int amount;
  final String description;
  final String? remarks;
  final String? vendorName;
  final DateTime date;
}

class ExpenseWithCategory {
  const ExpenseWithCategory(this.expense, this.category);
  final BusinessExpense expense;
  final ExpenseCategory category;
}

class ExpenseFilter {
  const ExpenseFilter({this.range, this.categoryId, this.vendor, this.search = ''});

  final DateRange? range;
  final String? categoryId;
  final String? vendor;
  final String search;

  ExpenseFilter copyWith({
    DateRange? Function()? range,
    String? Function()? categoryId,
    String? Function()? vendor,
    String? search,
  }) => ExpenseFilter(
    range: range != null ? range() : this.range,
    categoryId: categoryId != null ? categoryId() : this.categoryId,
    vendor: vendor != null ? vendor() : this.vendor,
    search: search ?? this.search,
  );

  @override
  bool operator ==(Object other) =>
      other is ExpenseFilter &&
      other.range == range &&
      other.categoryId == categoryId &&
      other.vendor == vendor &&
      other.search == search;

  @override
  int get hashCode => Object.hash(range, categoryId, vendor, search);
}

/// An expense category plus how often it has been used.
class CategoryWithUsage {
  const CategoryWithUsage({
    required this.category,
    required this.expenseCount,
    this.lastUsedAt,
  });

  final ExpenseCategory category;
  final int expenseCount;
  final DateTime? lastUsedAt;
}

class CategoryTotal {
  const CategoryTotal(this.category, this.total, this.count);
  final ExpenseCategory category;
  final int total;
  final int count;
}

class ExpenseTotals {
  const ExpenseTotals({required this.total, required this.count, required this.byCategory});

  factory ExpenseTotals.from(Iterable<ExpenseWithCategory> rows) {
    var total = 0, count = 0;
    final totals = <String, int>{};
    final counts = <String, int>{};
    final categories = <String, ExpenseCategory>{};
    for (final row in rows) {
      final e = row.expense;
      if (e.deletedAt != null) continue;
      total += e.amount;
      count++;
      categories[row.category.id] = row.category;
      totals[row.category.id] = (totals[row.category.id] ?? 0) + e.amount;
      counts[row.category.id] = (counts[row.category.id] ?? 0) + 1;
    }
    final list = [
      for (final id in totals.keys) CategoryTotal(categories[id]!, totals[id]!, counts[id]!),
    ]..sort((a, b) => b.total.compareTo(a.total));
    return ExpenseTotals(total: total, count: count, byCategory: list);
  }

  static const empty = ExpenseTotals(total: 0, count: 0, byCategory: []);

  final int total;
  final int count;
  final List<CategoryTotal> byCategory;
}
