import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/amount_input_formatter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/common.dart';
import '../../sales/domain/sales_models.dart';
import '../../sales/presentation/product_picker.dart';
import '../../sales/presentation/sales_widgets.dart';
import '../../sales/presentation/unit_picker.dart';
import '../domain/payment_models.dart';

/// What the owner has typed about the goods on a payment form.
class GoodsDraft {
  final quantity = TextEditingController();
  final rate = TextEditingController();
  String? name;
  String unit = defaultUnits.first;

  int? get quantityMilli => Qty.parse(quantity.text);
  int? get ratePaisa => Money.parse(rate.text);

  /// Quantity × rate in paisa, when both are valid.
  int? get value {
    final q = quantityMilli, r = ratePaisa;
    return (q == null || r == null) ? null : Qty.lineTotal(q, r);
  }

  bool get isEmpty => quantity.text.trim().isEmpty && rate.text.trim().isEmpty;

  /// Both quantity and rate, or nothing at all.
  bool get isComplete => value != null;

  GoodsInput? toInput() => isComplete
      ? GoodsInput(name: name, quantityMilli: quantityMilli!, unit: unit, ratePaisa: ratePaisa!)
      : null;

  void load(Payment p) {
    if (!p.hasGoods) return;
    name = p.goodsName;
    unit = p.goodsUnit!;
    quantity.text = Qty.toInputText(p.goodsQuantityMilli!);
    rate.text = Money.toInputText(p.goodsRate!);
  }

  void dispose() {
    quantity.dispose();
    rate.dispose();
  }
}

/// Quantity of goods and rate per unit on a payment to a client. Optional.
///
/// For a normal payment this is what was bought; for an advance it is the
/// quantity promised and the rate agreed.
class GoodsFields extends ConsumerWidget {
  const GoodsFields({
    super.key,
    required this.draft,
    required this.type,
    required this.advanceAmount,
    required this.onChanged,
    this.showErrors = false,
  });

  final GoodsDraft draft;
  final PaymentType type;

  /// What is being paid now, in paisa (to show what is left of the goods value).
  final int? advanceAmount;
  final VoidCallback onChanged;
  final bool showErrors;

  Future<void> _pickProduct(BuildContext context, WidgetRef ref) async {
    final id = await showProductPicker(context);
    if (id == null || !context.mounted) return;
    final product = await ref.read(productsRepositoryProvider).getProduct(id);
    if (product == null || !context.mounted) return;
    draft.name = productName(product, context.l10n);
    if (draft.quantity.text.isEmpty) draft.unit = product.defaultUnit;
    onChanged();
  }

  Future<void> _pickUnit(BuildContext context, WidgetRef ref) async {
    final units = await ref.read(productsRepositoryProvider).knownUnits();
    if (!context.mounted) return;
    final u = await pickUnit(context, current: draft.unit, units: units);
    if (u == null) return;
    draft.unit = u;
    onChanged();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final advance = type == PaymentType.advance;
    final value = draft.value;
    final paid = advanceAmount;
    final half = !draft.isEmpty && !draft.isComplete;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(advance ? l.goodsPromisedTitle : l.goodsBoughtTitle),
        Text(advance ? l.goodsPromisedHelp : l.goodsBoughtHelp, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 10),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.border, width: 1.4),
          ),
          child: InkWell(
            key: const ValueKey('goods-product'),
            borderRadius: BorderRadius.circular(12),
            onTap: () => _pickProduct(context, ref),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.grass, color: AppColors.seed),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      draft.name ?? l.chooseProduct,
                      style: theme.textTheme.titleMedium?.copyWith(color: draft.name == null ? AppColors.textMuted : null),
                    ),
                  ),
                  if (draft.name != null)
                    IconButton(
                      tooltip: l.removeLine,
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        draft.name = null;
                        onChanged();
                      },
                    )
                  else
                    const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: TextField(
                key: const ValueKey('goods-quantity'),
                controller: draft.quantity,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9०-९.,]'))],
                textInputAction: TextInputAction.next,
                onChanged: (_) => onChanged(),
                style: theme.textTheme.titleLarge,
                decoration: InputDecoration(
                  labelText: advance ? l.promisedQuantity : l.quantity,
                  errorText: showErrors && draft.quantity.text.trim().isEmpty && draft.rate.text.trim().isNotEmpty
                      ? l.invalidQuantityError
                      : (showErrors && draft.quantity.text.trim().isNotEmpty && draft.quantityMilli == null
                            ? l.invalidQuantityError
                            : null),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(flex: 4, child: UnitSelector(unit: draft.unit, onTap: () => _pickUnit(context, ref))),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('goods-rate'),
          controller: draft.rate,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: const [AmountInputFormatter()],
          textInputAction: TextInputAction.next,
          onChanged: (_) => onChanged(),
          style: theme.textTheme.titleLarge,
          decoration: InputDecoration(
            labelText: advance ? l.agreedRatePerUnit(unitLabel(draft.unit, l)) : l.ratePerUnit(unitLabel(draft.unit, l)),
            prefixText: '${l.currencySymbol} ',
            errorText: showErrors && draft.rate.text.trim().isEmpty && draft.quantity.text.trim().isNotEmpty
                ? l.invalidAmountError
                : (showErrors && draft.rate.text.trim().isNotEmpty && draft.ratePaisa == null ? l.invalidAmountError : null),
          ),
        ),
        if (value != null) ...[
          const SizedBox(height: 10),
          Card(
            key: const ValueKey('goods-summary'),
            color: AppColors.normalBg,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${Qty.format(draft.quantityMilli!)} ${unitLabel(draft.unit, l)} × ${f.money(draft.ratePaisa!)}',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${advance ? l.goodsAgreedValue : l.goodsValue}: ${f.money(value)}',
                    key: const ValueKey('goods-value'),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (advance && paid != null && paid > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      paid < value
                          ? l.goodsAdvanceLeft(f.money(paid), f.money(value - paid))
                          : (paid == value ? l.goodsAdvanceCoversAll : l.goodsAdvanceMoreThanValue(f.money(paid - value))),
                      key: const ValueKey('goods-advance-left'),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ] else if (half) ...[
          const SizedBox(height: 8),
          Text(l.goodsNeedBoth, style: const TextStyle(color: AppColors.danger)),
        ],
      ],
    );
  }
}
