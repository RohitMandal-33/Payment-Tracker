import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/common.dart';
import 'products_screen.dart';
import 'sales_widgets.dart';

/// Choose one of the active products; returns its ID.
Future<String?> showProductPicker(BuildContext context, {String? selectedId}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => ProductPicker(selectedId: selectedId),
);

/// Bottom sheet with the active products; the owner can add a new one.
class ProductPicker extends ConsumerWidget {
  const ProductPicker({super.key, this.selectedId});
  final String? selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final products = ref.watch(productsProvider);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
            child: Row(
              children: [
                Expanded(child: Text(l.chooseProduct, style: Theme.of(context).textTheme.titleLarge)),
                TextButton.icon(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await context.push<void>('/settings/products');
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l.manageProducts),
                ),
              ],
            ),
          ),
          Flexible(
            child: products.when(
              loading: () => const Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()),
              error: (e, _) => ErrorView(e),
              data: (list) {
                final active = [
                  for (final p in list)
                    if (!p.isArchived) p,
                ];
                return ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    for (final p in active)
                      Card(
                        key: ValueKey('choose-${p.id}'),
                        child: ListTile(
                          leading: const Icon(Icons.grass, color: AppColors.seed),
                          title: Text(productName(p, l), style: Theme.of(context).textTheme.titleMedium),
                          subtitle: Text(unitLabel(p.defaultUnit, l)),
                          trailing: p.id == selectedId ? const Icon(Icons.check_circle, color: AppColors.seed) : null,
                          onTap: () => Navigator.of(context).pop(p.id),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
