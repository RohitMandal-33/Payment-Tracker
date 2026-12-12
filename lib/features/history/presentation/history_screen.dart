import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/exports/export_builders.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/date_filter.dart';
import '../../../shared/widgets/export_menu.dart';
import '../../expenses/domain/expense_models.dart';
import '../../expenses/presentation/expense_providers.dart';
import '../../payments/domain/payment_models.dart';
import '../../payments/presentation/payment_providers.dart';
import '../../people/presentation/people_providers.dart';
import '../../people/presentation/people_screen.dart';

/// All payments and expenses, grouped by date, with filters and search.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this)..addListener(() => setState(() {}));

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final onPayments = _tabs.index == 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.historyTitle),
        bottom: TabBar(
          controller: _tabs,
          labelStyle: Theme.of(context).textTheme.titleSmall,
          tabs: [Tab(text: l.tabPayments), Tab(text: l.tabExpenses)],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push<void>(onPayments ? '/payment/new' : '/expense/new'),
        backgroundColor: onPayments ? AppColors.seed : AppColors.expense,
        icon: const Icon(Icons.add),
        label: Text(onPayments ? l.addPayment : l.addExpense),
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [_PaymentsTab(), _ExpensesTab()],
      ),
    );
  }
}

class _PaymentsTab extends ConsumerStatefulWidget {
  const _PaymentsTab();

  @override
  ConsumerState<_PaymentsTab> createState() => _PaymentsTabState();
}

class _PaymentsTabState extends ConsumerState<_PaymentsTab> with AutomaticKeepAliveClientMixin {
  final _search = TextEditingController();
  DateSelection _date = const DateSelection.all();
  String? _personId;
  PersonCategory? _category;
  PaymentType? _type;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  PaymentFilter _filter() => PaymentFilter(
    range: _date.resolve(DateTime.now()),
    personId: _personId,
    category: _category,
    type: _type,
    search: _search.text,
  );

  bool get _hasFilters =>
      _date.preset != DatePreset.all || _personId != null || _category != null || _type != null || _search.text.isNotEmpty;

  void _clear() => setState(() {
    _date = const DateSelection.all();
    _personId = null;
    _category = null;
    _type = null;
    _search.clear();
  });

  String _filterText(AppLocalizations l, Fmt f) {
    final parts = <String>[];
    final r = _date.resolve(DateTime.now());
    parts.add(r == null ? l.filterAllTime : f.range(r));
    if (_category != null) parts.add(_category!.label(l));
    if (_type != null) parts.add(_type!.label(l));
    if (_search.text.trim().isNotEmpty) parts.add('"${_search.text.trim()}"');
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = context.l10n;
    final f = context.fmt;
    final filter = _filter();
    final async = ref.watch(paymentsProvider(filter));
    final person = _personId == null ? null : ref.watch(personProvider(_personId!)).value;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l.searchPayments,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(_search.clear)),
            ),
          ),
        ),
        DatePresetChips(
          value: _date,
          onChanged: (v) => setState(() => _date = v),
          presets: const [
            DatePreset.all,
            DatePreset.today,
            DatePreset.yesterday,
            DatePreset.thisWeek,
            DatePreset.thisMonth,
            DatePreset.custom,
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              InputChip(
                key: const ValueKey('filter-person'),
                avatar: const Icon(Icons.person_outline, size: 18),
                label: Text(person?.name ?? l.filterPerson),
                selected: _personId != null,
                onPressed: () async {
                  final id = await showPersonPicker(context, selectedId: _personId);
                  if (id != null) setState(() => _personId = id);
                },
                onDeleted: _personId == null ? null : () => setState(() => _personId = null),
              ),
              const SizedBox(width: 8),
              _MenuChip<PersonCategory>(
                label: _category?.label(l) ?? l.filterCategory,
                icon: Icons.category_outlined,
                active: _category != null,
                items: {for (final c in PersonCategory.values) c: c.label(l)},
                onSelected: (v) => setState(() => _category = v),
                onClear: () => setState(() => _category = null),
              ),
              const SizedBox(width: 8),
              _MenuChip<PaymentType>(
                label: _type?.label(l) ?? l.filterType,
                icon: Icons.swap_horiz,
                active: _type != null,
                items: {for (final t in PaymentType.values) t: t.label(l)},
                onSelected: (v) => setState(() => _type = v),
                onClear: () => setState(() => _type = null),
              ),
              if (_hasFilters) ...[
                const SizedBox(width: 8),
                ActionChip(avatar: const Icon(Icons.filter_alt_off, size: 18), label: Text(l.clearFilters), onPressed: _clear),
              ],
            ],
          ),
        ),
        Expanded(
          child: async.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorView(e, onRetry: () => ref.invalidate(paymentsProvider(filter))),
            data: (rows) {
              if (rows.isEmpty) {
                return EmptyState(icon: Icons.receipt_long_outlined, title: l.noPaymentsFound);
              }
              final totals = PaymentTotals.from(rows);
              return ListView(
                padding: const EdgeInsets.only(bottom: 100),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 8, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${l.paymentsCount(totals.count)} · ${f.money(totals.total)}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        ExportMenuButton(
                          buildDocument: () async {
                            final all = await ref.read(paymentsRepositoryProvider).getPayments(filter);
                            return ExportBuilders(l).paymentHistory(all, _filterText(l, f));
                          },
                        ),
                      ],
                    ),
                  ),
                  ..._grouped(rows),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _grouped(List<PaymentWithPerson> rows) {
    final widgets = <Widget>[];
    DateTime? current;
    for (final r in rows) {
      final day = dateOnly(r.payment.paymentDate);
      if (current != day) {
        current = day;
        final total = rows
            .where((x) => dateOnly(x.payment.paymentDate) == day)
            .fold<int>(0, (s, x) => s + x.payment.amount);
        widgets.add(DateGroupHeader(day: day, total: total));
      }
      widgets.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: PaymentCard(row: r, onTap: () => context.push<void>('/payment/${r.payment.id}')),
        ),
      );
    }
    return widgets;
  }
}

class _ExpensesTab extends ConsumerStatefulWidget {
  const _ExpensesTab();

  @override
  ConsumerState<_ExpensesTab> createState() => _ExpensesTabState();
}

class _ExpensesTabState extends ConsumerState<_ExpensesTab> with AutomaticKeepAliveClientMixin {
  final _search = TextEditingController();
  DateSelection _date = const DateSelection.all();
  String? _categoryId;
  String? _vendor;
  List<String> _vendors = const [];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadVendors();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadVendors() async {
    final v = await ref.read(expensesRepositoryProvider).recentVendors(limit: 100);
    if (mounted) setState(() => _vendors = v);
  }

  ExpenseFilter _filter() => ExpenseFilter(
    range: _date.resolve(DateTime.now()),
    categoryId: _categoryId,
    vendor: _vendor,
    search: _search.text,
  );

  bool get _hasFilters =>
      _date.preset != DatePreset.all || _categoryId != null || _vendor != null || _search.text.isNotEmpty;

  void _clear() => setState(() {
    _date = const DateSelection.all();
    _categoryId = null;
    _vendor = null;
    _search.clear();
  });

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = context.l10n;
    final f = context.fmt;
    final filter = _filter();
    final async = ref.watch(expensesProvider(filter));
    final categories = ref.watch(allExpenseCategoriesProvider).value ?? const <CategoryWithUsage>[];
    final selectedCategory = categories.where((c) => c.category.id == _categoryId).firstOrNull?.category;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l.searchExpenses,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(_search.clear)),
            ),
          ),
        ),
        DatePresetChips(
          value: _date,
          onChanged: (v) => setState(() => _date = v),
          presets: const [
            DatePreset.all,
            DatePreset.today,
            DatePreset.yesterday,
            DatePreset.thisWeek,
            DatePreset.thisMonth,
            DatePreset.custom,
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _MenuChip<String>(
                label: selectedCategory == null ? l.filterCategory : expenseCategoryName(selectedCategory, l),
                icon: Icons.category_outlined,
                active: _categoryId != null,
                items: {for (final c in categories) c.category.id: expenseCategoryName(c.category, l)},
                onSelected: (v) => setState(() => _categoryId = v),
                onClear: () => setState(() => _categoryId = null),
              ),
              const SizedBox(width: 8),
              if (_vendors.isNotEmpty || _vendor != null)
                _MenuChip<String>(
                  label: _vendor ?? l.filterVendor,
                  icon: Icons.storefront_outlined,
                  active: _vendor != null,
                  items: {for (final v in _vendors) v: v},
                  onSelected: (v) => setState(() => _vendor = v),
                  onClear: () => setState(() => _vendor = null),
                ),
              if (_hasFilters) ...[
                const SizedBox(width: 8),
                ActionChip(avatar: const Icon(Icons.filter_alt_off, size: 18), label: Text(l.clearFilters), onPressed: _clear),
              ],
            ],
          ),
        ),
        Expanded(
          child: async.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorView(e, onRetry: () => ref.invalidate(expensesProvider(filter))),
            data: (rows) {
              if (rows.isEmpty) {
                return EmptyState(icon: Icons.receipt_long_outlined, title: l.noExpensesFound);
              }
              final totals = ExpenseTotals.from(rows);
              final children = <Widget>[];
              DateTime? current;
              for (final r in rows) {
                final day = dateOnly(r.expense.expenseDate);
                if (current != day) {
                  current = day;
                  final total = rows
                      .where((x) => dateOnly(x.expense.expenseDate) == day)
                      .fold<int>(0, (s, x) => s + x.expense.amount);
                  children.add(DateGroupHeader(day: day, total: total));
                }
                children.add(
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: ExpenseCard(row: r, onTap: () => context.push<void>('/expense/${r.expense.id}')),
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.only(bottom: 100),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 8, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${l.expensesCount(totals.count)} · ${f.money(totals.total)}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        ExportMenuButton(
                          buildDocument: () async {
                            final all = await ref.read(expensesRepositoryProvider).getExpenses(filter);
                            final r = filter.range;
                            return ExportBuilders(l).expenseHistory(all, r == null ? l.filterAllTime : f.range(r));
                          },
                        ),
                      ],
                    ),
                  ),
                  ...children,
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A filter chip that opens a menu of choices.
class _MenuChip<T> extends StatelessWidget {
  const _MenuChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.items,
    required this.onSelected,
    required this.onClear,
  });

  final String label;
  final IconData icon;
  final bool active;
  final Map<T, String> items;
  final ValueChanged<T> onSelected;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (chipContext) => InputChip(
        avatar: Icon(icon, size: 18),
        label: Text(label),
        selected: active,
        onPressed: () async {
          final box = chipContext.findRenderObject()! as RenderBox;
          final overlay = Overlay.of(chipContext).context.findRenderObject()! as RenderBox;
          final topLeft = box.localToGlobal(Offset.zero, ancestor: overlay);
          final position = RelativeRect.fromRect(
            Rect.fromLTWH(topLeft.dx, topLeft.dy + box.size.height, box.size.width, 0),
            Offset.zero & overlay.size,
          );
          final value = await showMenu<T>(
            context: chipContext,
            position: position,
            items: [for (final e in items.entries) PopupMenuItem<T>(value: e.key, child: Text(e.value))],
          );
          if (value != null) onSelected(value);
        },
        onDeleted: active ? onClear : null,
        deleteIcon: const Icon(Icons.close, size: 18),
      ),
    );
  }
}
