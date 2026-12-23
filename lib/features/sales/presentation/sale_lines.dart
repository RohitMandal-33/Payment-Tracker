import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/ledger_tokens.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/amount_input_formatter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../domain/ledger.dart';
import '../domain/sales_models.dart';
import 'product_picker.dart';
import 'products_screen.dart' show productsProvider;
import 'sales_widgets.dart';
import 'unit_picker.dart';

/// One product line being typed: on a sale, or on a payment received that
/// also records the goods sold.
class SaleLineDraft {
  SaleLineDraft({this.productId, String quantity = '', this.unit = 'KG', String rate = ''})
    : quantity = TextEditingController(text: quantity),
      rate = TextEditingController(text: rate);

  String? productId;
  String unit;
  final TextEditingController quantity;
  final TextEditingController rate;

  /// Name kept with an existing sale line, shown if the product is archived.
  String? savedName;

  int? get quantityMilli => Qty.parse(quantity.text);
  int? get ratePaisa => Money.parse(rate.text);
  int? get total {
    final q = quantityMilli;
    final r = ratePaisa;
    return (q == null || r == null) ? null : Qty.lineTotal(q, r);
  }

  /// Product, quantity and rate are all there and make a valid line.
  bool get isValid => productId != null && quantityMilli != null && ratePaisa != null && total != null;

  /// Nothing typed or chosen yet.
  bool get isBlank => productId == null && quantity.text.trim().isEmpty && rate.text.trim().isEmpty;

  void dispose() {
    quantity.dispose();
    rate.dispose();
  }
}

/// The rate [productId] was last sold at, to suggest it again.
int? lastSaleRate(LedgerSnapshot? ledger, String productId) {
  if (ledger == null) return null;
  for (final s in ledger.sales) {
    for (final i in ledger.itemsBySale[s.id] ?? const <SaleItem>[]) {
      if (i.productId == productId) return i.ratePerUnit;
    }
  }
  return null;
}

/// Opens the product list for [line]. Fills in the product's unit and the
/// rate it was last sold at (the owner can type over both). True if chosen.
Future<bool> pickProductForLine(BuildContext context, WidgetRef ref, SaleLineDraft line) async {
  final id = await showProductPicker(context, selectedId: line.productId);
  if (id == null || !context.mounted) return false;
  final product = await ref.read(productsRepositoryProvider).getProduct(id);
  if (product == null || !context.mounted) return false;
  line.productId = id;
  line.savedName = null;
  if (line.quantity.text.isEmpty) line.unit = product.defaultUnit;
  if (line.rate.text.isEmpty) {
    final last = lastSaleRate(ref.read(ledgerProvider).value, id);
    if (last != null) line.rate.text = Money.toInputText(last);
  }
  return true;
}

/// What is saved for [lines], which must all be valid. Built-in products
/// keep their name in the owner's language.
Future<List<SaleLineInput>> saleLineInputs(WidgetRef ref, AppLocalizations l, List<SaleLineDraft> lines) async {
  final products = {for (final p in await ref.read(productsRepositoryProvider).getProducts()) p.id: p};
  return [
    for (final line in lines)
      SaleLineInput(
        productId: line.productId!,
        quantityMilli: line.quantityMilli!,
        unit: line.unit,
        ratePerUnit: line.ratePaisa!,
        productName:
            line.savedName ?? (products[line.productId] == null ? null : productName(products[line.productId]!, l)),
      ),
  ];
}

/// Product, quantity with unit, rate per unit and the line total.
class SaleLineCard extends ConsumerWidget {
  const SaleLineCard({
    super.key,
    required this.index,
    required this.line,
    required this.showErrors,
    required this.canRemove,
    required this.onChanged,
    required this.onPickProduct,
    required this.onPickUnit,
    required this.onRemove,
  });

  final int index;
  final SaleLineDraft line;
  final bool showErrors;
  final bool canRemove;
  final VoidCallback onChanged;
  final VoidCallback onPickProduct;
  final VoidCallback onPickUnit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final products = ref.watch(productsProvider).value ?? const <Product>[];
    final product = line.productId == null ? null : products.where((p) => p.id == line.productId).firstOrNull;
    final name = product != null ? productName(product, l) : line.savedName;
    final productMissing = showErrors && line.productId == null;
    final total = line.total;
    return Card(
      key: ValueKey('line-$index'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Material(
                    color: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.controlAll,
                      side: BorderSide(
                        color: productMissing ? AppColors.danger : AppColors.border,
                        width: productMissing ? 2 : 1.4,
                      ),
                    ),
                    child: InkWell(
                      key: ValueKey('pick-product-$index'),
                      borderRadius: AppRadius.controlAll,
                      onTap: onPickProduct,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            const Icon(Icons.grass, color: AppColors.seed),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                name ?? l.chooseProduct,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: name == null ? AppColors.textMuted : null,
                                ),
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (canRemove)
                  IconButton(
                    key: ValueKey('remove-line-$index'),
                    tooltip: l.removeLine,
                    icon: const Icon(Icons.close, color: AppColors.danger),
                    onPressed: onRemove,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: TextField(
                    key: ValueKey('qty-$index'),
                    controller: line.quantity,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9०-९.,]'))],
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => onChanged(),
                    style: theme.textTheme.titleLarge,
                    decoration: InputDecoration(
                      labelText: l.quantity,
                      errorText: showErrors && line.quantityMilli == null ? l.invalidQuantityError : null,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 4,
                  child: UnitSelector(unit: line.unit, onTap: onPickUnit),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: ValueKey('rate-$index'),
              controller: line.rate,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: const [AmountInputFormatter()],
              textInputAction: TextInputAction.next,
              onChanged: (_) => onChanged(),
              style: theme.textTheme.titleLarge,
              decoration: InputDecoration(
                labelText: l.ratePerUnit(unitLabel(line.unit, l)),
                prefixText: '${l.currencySymbol} ',
                errorText: showErrors && line.ratePaisa == null ? l.invalidAmountError : null,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${l.lineTotal}: ${total == null ? '—' : f.money(total)}',
                key: ValueKey('line-total-$index'),
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
