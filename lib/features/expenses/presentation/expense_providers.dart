import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/expense_models.dart';

final expensesProvider = StreamProvider.autoDispose.family<List<ExpenseWithCategory>, ExpenseFilter>(
  (ref, filter) => ref.watch(expensesRepositoryProvider).watchExpenses(filter),
);

final recentExpensesProvider = StreamProvider.autoDispose<List<ExpenseWithCategory>>(
  (ref) => ref.watch(expensesRepositoryProvider).watchExpenses(const ExpenseFilter(), limit: 5),
);

final expenseProvider = StreamProvider.autoDispose.family<ExpenseWithCategory?, String>(
  (ref, id) => ref.watch(expensesRepositoryProvider).watchExpense(id),
);

final deletedExpensesProvider = StreamProvider.autoDispose<List<ExpenseWithCategory>>(
  (ref) => ref.watch(expensesRepositoryProvider).watchDeletedExpenses(),
);

/// Visible categories only (what the owner can pick when adding an expense).
final activeExpenseCategoriesProvider = StreamProvider.autoDispose<List<CategoryWithUsage>>(
  (ref) => ref.watch(expenseCategoriesRepositoryProvider).watchCategories(),
);

/// Every category including hidden ones (for management and filters).
final allExpenseCategoriesProvider = StreamProvider.autoDispose<List<CategoryWithUsage>>(
  (ref) => ref.watch(expenseCategoriesRepositoryProvider).watchCategories(includeArchived: true),
);
