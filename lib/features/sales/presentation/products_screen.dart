import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';
import 'sales_widgets.dart';
import 'unit_picker.dart';

final productsProvider = StreamProvider.autoDispose<List<Product>>(
  (ref) => ref.watch(productsRepositoryProvider).watchProducts(),
);

/// Add, rename and archive the products the business sells.
class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  Future<void> _edit(BuildContext context, WidgetRef ref, {Product? product}) async {
    final l = context.l10n;
    final repo = ref.read(productsRepositoryProvider);
    final units = await repo.knownUnits();
    if (!context.mounted) return;
    final result = await showDialog<({String name, String unit})>(
      context: context,
      builder: (_) => _ProductDialog(product: product, units: units),
    );
    if (result == null || !context.mounted) return;
    try {
      if (product == null) {
        await repo.addProduct(result.name, unit: result.unit);
        if (context.mounted) showSnack(context, l.productSaved(result.name));
      } else {
        await repo.updateProduct(product.id, name: result.name, unit: result.unit);
        if (context.mounted) showSnack(context, l.productSaved(result.name));
      }
    } catch (e) {
      if (context.mounted) showSnack(context, errorMessage(e, l), error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final products = ref.watch(productsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.productsTitle)),
      floatingActionButton: SolidFab(
        key: const ValueKey('add-product'),
        onPressed: () => _edit(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l.addProduct),
      ),
      body: products.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(e),
        data: (list) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(l.productsHelp, style: theme.textTheme.bodyMedium),
            ),
            for (final p in list)
              Card(
                key: ValueKey('product-${p.id}'),
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                  title: Text(
                    productName(p, l),
                    style: theme.textTheme.titleMedium?.copyWith(color: p.isArchived ? AppColors.textMuted : null),
                  ),
                  subtitle: Text(
                    [l.defaultUnitIs(unitLabel(p.defaultUnit, l)), if (p.isArchived) l.archived].join(' · '),
                  ),
                  onTap: () => _edit(context, ref, product: p),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: l.productReport,
                        icon: const Icon(Icons.bar_chart),
                        onPressed: () => context.push<void>('/product-report/${p.id}'),
                      ),
                      IconButton(
                        tooltip: p.isArchived ? l.unarchiveProduct : l.archiveProduct,
                        icon: Icon(p.isArchived ? Icons.unarchive_outlined : Icons.inventory_2_outlined),
                        onPressed: () async {
                          await ref.read(productsRepositoryProvider).setArchived(p.id, !p.isArchived);
                          if (context.mounted) {
                            showSnack(
                              context,
                              p.isArchived
                                  ? l.productActiveAgain(productName(p, l))
                                  : l.productArchived(productName(p, l)),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProductDialog extends StatefulWidget {
  const _ProductDialog({this.product, required this.units});
  final Product? product;
  final List<String> units;

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.product == null ? '' : productName(widget.product!, AppLocalizations.of(context)),
  );
  late String _unit = widget.product?.defaultUnit ?? 'KG';
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final l = context.l10n;
    if (_name.text.trim().isEmpty) {
      setState(() => _error = l.nameRequiredError);
      return;
    }
    Navigator.of(context).pop((name: _name.text.trim(), unit: _unit));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(widget.product == null ? l.addProduct : l.editProduct),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const ValueKey('product-name'),
            controller: _name,
            autofocus: widget.product == null,
            maxLength: 80,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l.productName, errorText: _error, counterText: ''),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 12),
          UnitSelector(
            unit: _unit,
            onTap: () async {
              final u = await pickUnit(context, current: _unit, units: widget.units);
              if (u != null) setState(() => _unit = u);
            },
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(key: const ValueKey('save-product'), onPressed: _done, child: Text(l.save)),
      ],
    );
  }
}
