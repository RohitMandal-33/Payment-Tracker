import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../shared/widgets/amount_field.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';
import '../domain/expense_models.dart';
import 'expense_providers.dart';

/// Record a business expense (no person needed), or edit one.
class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({super.key, this.expenseId});
  final String? expenseId;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _description = TextEditingController();
  final _remarks = TextEditingController();
  final _vendor = TextEditingController();
  final String _draftId = const IdGenerator().newId();

  String? _categoryId;
  DateTime _date = dateOnly(DateTime.now());
  BusinessExpense? _original;
  List<String> _recentVendors = const [];
  List<String> _recentDescriptions = const [];
  bool _saving = false;
  bool _loaded = false;
  bool _categoryMissing = false;

  bool get _editing => widget.expenseId != null;

  @override
  void initState() {
    super.initState();
    _loadVendors();
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    _remarks.dispose();
    _vendor.dispose();
    super.dispose();
  }

  Future<void> _loadVendors() async {
    final vendors = await ref.read(expensesRepositoryProvider).recentVendors(limit: 40);
    if (mounted) setState(() => _recentVendors = vendors);
  }

  Future<void> _loadDescriptions(String categoryId) async {
    final recent = await ref.read(expensesRepositoryProvider).recentDescriptions(categoryId);
    if (mounted && _categoryId == categoryId) setState(() => _recentDescriptions = recent);
  }

  void _loadExisting(ExpenseWithCategory row) {
    if (_loaded) return;
    _loaded = true;
    final e = row.expense;
    _original = e;
    _categoryId = e.categoryId;
    _amount.text = Money.toInputText(e.amount);
    _description.text = e.description;
    _remarks.text = e.remarks ?? '';
    _vendor.text = e.vendorName ?? '';
    _date = dateOnly(e.expenseDate);
    _loadDescriptions(e.categoryId);
  }

  void _selectCategory(String id) {
    setState(() {
      _categoryId = id;
      _categoryMissing = false;
      _recentDescriptions = const [];
    });
    _loadDescriptions(id);
  }

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  DateTime _timestamp() {
    final original = _original;
    if (original != null && isSameDay(original.expenseDate, _date)) return original.expenseDate;
    return withTimeOf(_date, original?.expenseDate ?? DateTime.now());
  }

  Future<void> _save(List<CategoryWithUsage> categories) async {
    if (_saving) return;
    final l = context.l10n;
    final formValid = _formKey.currentState!.validate();
    if (_categoryId == null) {
      setState(() => _categoryMissing = true);
      return;
    }
    if (!formValid) return;
    final amount = Money.parse(_amount.text);
    if (amount == null) return;

    final category = categories.map((c) => c.category).firstWhere(
      (c) => c.id == _categoryId,
      orElse: () => categories.first.category,
    );
    final categoryName = expenseCategoryName(category, l);
    final repo = ref.read(expensesRepositoryProvider);
    final input = ExpenseInput(
      categoryId: _categoryId!,
      amount: amount,
      description: _description.text,
      remarks: _remarks.text,
      vendorName: _vendor.text,
      date: _timestamp(),
    );
    setState(() => _saving = true);
    try {
      if (!_editing) {
        final duplicate = await repo.findRecentDuplicate(input);
        if (duplicate != null && mounted) {
          final ok = await confirmDialog(
            context,
            title: l.duplicateTitle,
            message: l.duplicateExpenseWarning(context.fmt.money(amount), categoryName),
            confirmLabel: l.saveAgain,
          );
          if (!ok) {
            if (mounted) setState(() => _saving = false);
            return;
          }
        }
        await repo.addExpense(input, id: _draftId);
      } else {
        await repo.updateExpense(widget.expenseId!, input);
      }
      if (!mounted) return;
      showSnack(context, _editing ? l.expenseUpdated : l.expenseSaved(context.fmt.money(amount), categoryName));
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, errorMessage(e, l), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);

    if (_editing) {
      final existing = ref.watch(expenseProvider(widget.expenseId!));
      final row = existing.value;
      if (row != null && row.expense.deletedAt == null) _loadExisting(row);
      if (!_loaded) {
        return Scaffold(
          appBar: AppBar(title: Text(l.editExpense)),
          body: existing.isLoading
              ? const Center(child: CircularProgressIndicator())
              : EmptyState(icon: Icons.receipt_long_outlined, title: l.recordNotFound),
        );
      }
    }

    final categoriesAsync = ref.watch(allExpenseCategoriesProvider);
    final categories = categoriesAsync.value ?? const <CategoryWithUsage>[];
    if (categories.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(_editing ? l.editExpense : l.newExpense)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Visible categories, plus the one this expense already uses (even if hidden).
    final visible = [
      for (final c in categories)
        if (!c.category.isArchived || c.category.id == _categoryId) c,
    ]..sort((a, b) {
        final at = a.lastUsedAt, bt = b.lastUsedAt;
        if (at != null && bt != null) return bt.compareTo(at);
        if (at != null) return -1;
        if (bt != null) return 1;
        return a.category.sortOrder.compareTo(b.category.sortOrder);
      });

    final selected = categories.where((c) => c.category.id == _categoryId).firstOrNull?.category;
    final defaults = expenseSuggestions(selected?.iconKey, l);
    final suggestions = <String>{..._recentDescriptions, ...defaults}.toList();
    final typed = _vendor.text.trim().toLowerCase();
    final vendorSuggestions = _recentVendors
        .where((v) => typed.isEmpty || (v.toLowerCase().contains(typed) && v.toLowerCase() != typed))
        .take(5)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(_editing ? l.editExpense : l.newExpense)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Row(
              children: [
                Expanded(child: Text(l.expenseCategory, style: theme.textTheme.titleSmall)),
                TextButton.icon(
                  onPressed: () => context.push<void>('/settings/categories'),
                  icon: const Icon(Icons.tune, size: 18),
                  label: Text(l.manageCategories),
                ),
              ],
            ),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.05,
              children: [
                for (final c in visible)
                  _CategoryTile(
                    category: c.category,
                    selected: c.category.id == _categoryId,
                    onTap: () => _selectCategory(c.category.id),
                  ),
              ],
            ),
            if (_categoryMissing)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(l.chooseCategoryFirst, style: const TextStyle(color: AppColors.danger)),
              ),
            const SizedBox(height: 18),
            AmountField(controller: _amount),
            const SizedBox(height: 18),
            Text(l.description, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            if (suggestions.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in suggestions)
                    ChoiceChip(
                      label: Text(s),
                      selected: _description.text.trim() == s,
                      onSelected: (_) => setState(() {
                        _description.text = s;
                        _description.selection = TextSelection.collapsed(offset: s.length);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            TextFormField(
              controller: _description,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              maxLength: 200,
              decoration: InputDecoration(hintText: l.descriptionHint, counterText: ''),
              validator: (v) => (v == null || v.trim().isEmpty) ? l.descriptionRequiredError : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _vendor,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: '${l.vendor} (${l.optional})',
                prefixIcon: const Icon(Icons.storefront_outlined),
              ),
            ),
            if (vendorSuggestions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final v in vendorSuggestions)
                    ActionChip(
                      avatar: const Icon(Icons.history, size: 18),
                      label: Text(v),
                      onPressed: () => setState(() => _vendor.text = v),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            TextFormField(
              controller: _remarks,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: '${l.remarks} (${l.optional})', alignLabelWithHint: true),
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(f.relativeDay(_date)),
                subtitle: Text(f.fullDate(_date)),
                trailing: TextButton(onPressed: _pickDate, child: Text(l.change)),
                onTap: _pickDate,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const ValueKey('save-expense'),
              onPressed: _saving ? null : () => _save(categories),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64), backgroundColor: AppColors.expense),
              icon: _saving
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Icon(Icons.check_circle_outline, size: 26),
              label: Text(_editing ? l.saveChanges : l.saveExpense, style: const TextStyle(fontSize: 19)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.selected, required this.onTap});

  final ExpenseCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = expenseCategoryName(category, context.l10n);
    return Material(
      color: selected ? AppColors.expenseBg : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? AppColors.expense : AppColors.border, width: selected ? 2 : 1.4),
      ),
      child: InkWell(
        key: ValueKey('expense-cat-${category.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(expenseIcon(category.iconKey), size: 30, color: selected ? AppColors.expense : AppColors.textMuted),
              const SizedBox(height: 6),
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.15,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? AppColors.expense : const Color(0xFF14201B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
