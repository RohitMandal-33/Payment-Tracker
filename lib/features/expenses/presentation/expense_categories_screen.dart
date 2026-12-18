import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';
import '../domain/expense_models.dart';
import 'expense_providers.dart';

/// Create, rename, hide and delete expense categories.
class ExpenseCategoriesScreen extends ConsumerWidget {
  const ExpenseCategoriesScreen({super.key});

  Future<void> _edit(BuildContext context, WidgetRef ref, {ExpenseCategory? existing}) async {
    final result = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CategoryEditor(existing: existing),
    );
    if (result == null || !context.mounted) return;
    final repo = ref.read(expenseCategoriesRepositoryProvider);
    try {
      if (existing == null) {
        await repo.addCategory(result.$1, result.$2);
      } else {
        await repo.updateCategory(existing.id, name: result.$1, iconKey: result.$2);
      }
    } catch (e) {
      if (context.mounted) showSnack(context, errorMessage(e, context.l10n), error: true);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, CategoryWithUsage c) async {
    final l = context.l10n;
    if (c.expenseCount > 0) {
      showSnack(context, l.categoryInUseMessage, error: true);
      return;
    }
    final ok = await confirmDialog(
      context,
      title: l.deleteCategoryTitle,
      message: expenseCategoryName(c.category, l),
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(expenseCategoriesRepositoryProvider).deleteCategory(c.category.id);
    } catch (e) {
      if (context.mounted) showSnack(context, errorMessage(e, l), error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(allExpenseCategoriesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.expenseCategoriesTitle)),
      floatingActionButton: SolidFab(
        onPressed: () => _edit(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l.addCategory),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(e),
        data: (list) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(l.categoryHiddenNote, style: Theme.of(context).textTheme.bodySmall),
            ),
            for (final c in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    key: ValueKey('cat-${c.category.id}'),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.softCream,
                      child: Icon(expenseIcon(c.category.iconKey), color: AppColors.text),
                    ),
                    title: Text(
                      expenseCategoryName(c.category, l),
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(color: c.category.isArchived ? AppColors.textMuted : null),
                    ),
                    subtitle: Text(
                      [
                        context.fmt.digits(l.expensesCount(c.expenseCount)),
                        if (c.category.systemKey != null) l.builtIn,
                        if (c.category.isArchived) l.hidden,
                      ].join(' · '),
                    ),
                    onTap: () => _edit(context, ref, existing: c.category),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) {
                        final repo = ref.read(expenseCategoriesRepositoryProvider);
                        switch (v) {
                          case 'edit':
                            _edit(context, ref, existing: c.category);
                          case 'hide':
                            repo.setArchived(c.category.id, !c.category.isArchived);
                          case 'delete':
                            _delete(context, ref, c);
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'edit', child: Text(l.edit)),
                        PopupMenuItem(
                          value: 'hide',
                          child: Text(c.category.isArchived ? l.showCategory : l.hideCategory),
                        ),
                        PopupMenuItem(value: 'delete', child: Text(l.delete)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryEditor extends StatefulWidget {
  const _CategoryEditor({this.existing});
  final ExpenseCategory? existing;

  @override
  State<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends State<_CategoryEditor> {
  late final TextEditingController _name;
  late String _icon;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    // Built-in names are shown translated, so start from what the owner sees.
    _name = TextEditingController();
    _icon = c?.iconKey ?? 'other';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final c = widget.existing;
    if (c != null && _name.text.isEmpty) _name.text = expenseCategoryName(c, context.l10n);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.existing == null ? l.addCategory : l.editCategory, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey('category-name'),
            controller: _name,
            autofocus: widget.existing == null,
            textCapitalization: TextCapitalization.words,
            maxLength: 60,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: l.categoryName, counterText: ''),
          ),
          const SizedBox(height: 14),
          Text(l.icon, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final key in expenseIconKeys)
                ChoiceChip(
                  showCheckmark: false,
                  label: Icon(expenseIcon(key)),
                  selected: _icon == key,
                  onSelected: (_) => setState(() => _icon = key),
                ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _name.text.trim().isEmpty ? null : () => Navigator.pop(context, (_name.text.trim(), _icon)),
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}
