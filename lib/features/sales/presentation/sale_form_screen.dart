import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/amount_input_formatter.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';
import '../domain/sales_models.dart';
import 'products_screen.dart';
import 'sales_widgets.dart';
import 'unit_picker.dart';

/// One product line being typed.
class _Line {
  _Line({this.productId, String quantity = '', this.unit = 'KG', String rate = ''})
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

  void dispose() {
    quantity.dispose();
    rate.dispose();
  }
}

/// Record a sale with one or more products, or edit one when [saleId] is given.
class SaleFormScreen extends ConsumerStatefulWidget {
  const SaleFormScreen({super.key, this.saleId, this.initialCustomerId});

  final String? saleId;
  final String? initialCustomerId;

  @override
  ConsumerState<SaleFormScreen> createState() => _SaleFormScreenState();
}

class _SaleFormScreenState extends ConsumerState<SaleFormScreen> {
  final _remarks = TextEditingController();
  final _lines = <_Line>[_Line()];
  final String _draftId = const IdGenerator().newId();

  String? _customerId;
  DateTime _date = dateOnly(DateTime.now());
  List<String> _units = defaultUnits;
  bool _saving = false;
  bool _loaded = false;
  bool _showErrors = false;
  bool _customerMissing = false;
  DateTime? _originalDate;

  bool get _editing => widget.saleId != null;

  @override
  void initState() {
    super.initState();
    _customerId = widget.initialCustomerId;
    ref.read(productsRepositoryProvider).knownUnits().then((u) {
      if (mounted) setState(() => _units = u);
    });
    if (!_editing && _customerId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _chooseCustomer());
    }
  }

  @override
  void dispose() {
    _remarks.dispose();
    for (final l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  void _loadExisting(SaleWithDetails d) {
    if (_loaded) return;
    _loaded = true;
    _customerId = d.sale.customerId;
    _date = dateOnly(d.sale.saleDate);
    _originalDate = d.sale.saleDate;
    _remarks.text = d.sale.remarks ?? '';
    for (final l in _lines) {
      l.dispose();
    }
    _lines
      ..clear()
      ..addAll([
        for (final i in d.items)
          _Line(
            productId: i.productId,
            quantity: Qty.toInputText(i.quantityMilli),
            unit: i.unit,
            rate: Money.toInputText(i.ratePerUnit),
          )..savedName = i.productNameSnapshot,
      ]);
    if (_lines.isEmpty) _lines.add(_Line());
  }

  Future<void> _chooseCustomer() async {
    if (!mounted) return;
    final id = await showCustomerPicker(context, selectedId: _customerId);
    if (id != null && mounted) {
      setState(() {
        _customerId = id;
        _customerMissing = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: DateTime(2000),
      lastDate: today,
      helpText: context.l10n.date,
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  Future<void> _pickProduct(_Line line) async {
    final id = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ProductPicker(selectedId: line.productId),
    );
    if (id == null || !mounted) return;
    final product = await ref.read(productsRepositoryProvider).getProduct(id);
    if (product == null || !mounted) return;
    setState(() {
      line.productId = id;
      line.savedName = null;
      if (line.quantity.text.isEmpty) line.unit = product.defaultUnit;
      // Suggest the rate used last time for this product; the owner can type over it.
      if (line.rate.text.isEmpty) {
        final last = _lastRate(id);
        if (last != null) line.rate.text = Money.toInputText(last);
      }
    });
  }

  int? _lastRate(String productId) {
    final ledger = ref.read(ledgerProvider).value;
    if (ledger == null) return null;
    for (final s in ledger.sales) {
      for (final i in ledger.itemsBySale[s.id] ?? const <SaleItem>[]) {
        if (i.productId == productId) return i.ratePerUnit;
      }
    }
    return null;
  }

  Future<void> _pickUnitFor(_Line line) async {
    final u = await pickUnit(context, current: line.unit, units: _units);
    if (u == null || !mounted) return;
    setState(() {
      line.unit = u;
      if (!_units.any((x) => x.toLowerCase() == u.toLowerCase())) _units = [..._units, u];
    });
  }

  int get _grandTotal => _lines.fold(0, (s, l) => s + (l.total ?? 0));

  bool _lineValid(_Line l) => l.productId != null && l.quantityMilli != null && l.ratePaisa != null && l.total != null;

  DateTime _timestamp() {
    final original = _originalDate;
    if (original != null && isSameDay(original, _date)) return original;
    return withTimeOf(_date, original ?? DateTime.now());
  }

  Future<void> _save() async {
    if (_saving) return;
    final l = context.l10n;
    setState(() => _showErrors = true);
    if (_customerId == null) {
      setState(() => _customerMissing = true);
      return;
    }
    if (!_lines.every(_lineValid)) return;
    if (_grandTotal > Money.maxPaisa) {
      showSnack(context, l.invalidAmountError, error: true);
      return;
    }

    setState(() => _saving = true);
    final repo = ref.read(salesRepositoryProvider);
    final products = {for (final p in await ref.read(productsRepositoryProvider).getProducts()) p.id: p};
    final input = SaleInput(
      customerId: _customerId!,
      date: _timestamp(),
      remarks: _remarks.text,
      lines: [
        for (final line in _lines)
          SaleLineInput(
            productId: line.productId!,
            quantityMilli: line.quantityMilli!,
            unit: line.unit,
            ratePerUnit: line.ratePaisa!,
            // Keep the name in the owner's language for built-in products.
            productName: line.savedName ?? (products[line.productId] == null ? null : productName(products[line.productId]!, l)),
          ),
      ],
    );
    try {
      final String saleId;
      if (_editing) {
        saleId = widget.saleId!;
        await repo.updateSale(saleId, input);
      } else {
        // The same draft ID makes an accidental double submit store one sale.
        saleId = await repo.addSale(input, id: _draftId);
      }
      if (!mounted) return;
      final total = context.fmt.money(_grandTotal);
      if (_editing) {
        showSnack(context, l.saleUpdated);
        context.pop();
        return;
      }
      showSnack(context, l.saleSaved(total));
      final recordNow = await _askRecordPayment(saleId, total);
      if (!mounted) return;
      if (recordNow == true) {
        context.pushReplacement('/incoming/new?customerId=$_customerId&saleId=$saleId');
      } else {
        context.pop();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, errorMessage(e, l), error: true);
    }
  }

  Future<bool?> _askRecordPayment(String saleId, String total) {
    final l = context.l10n;
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(l.saleSavedTitle),
        content: Text(l.recordPaymentNowQuestion(total), style: Theme.of(ctx).textTheme.bodyLarge),
        actionsOverflowDirection: VerticalDirection.down,
        actions: [
          TextButton(
            key: const ValueKey('payment-later'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.notNow),
          ),
          FilledButton.icon(
            key: const ValueKey('payment-now'),
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.payments_outlined),
            label: Text(l.recordPaymentOrCheque),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final ledger = ref.watch(ledgerProvider).value;

    if (_editing) {
      final existing = ledger?.sale(widget.saleId!);
      if (existing != null) _loadExisting(existing);
      if (!_loaded) {
        return Scaffold(
          appBar: AppBar(title: Text(l.editSale)),
          body: ledger == null
              ? const Center(child: CircularProgressIndicator())
              : EmptyState(icon: Icons.point_of_sale, title: l.recordNotFound),
        );
      }
    }
    final customer = _customerId == null ? null : ledger?.customers[_customerId!];
    final locked = _editing && (ledger?.saleHasActiveAllocations(widget.saleId!) ?? false);

    return Scaffold(
      appBar: AppBar(title: Text(_editing ? l.editSale : l.newSale)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(l.customer, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          CustomerSelector(customer: customer, error: _customerMissing, onTap: _chooseCustomer, locked: locked),
          if (_customerMissing)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text(l.chooseCustomerFirst, style: const TextStyle(color: AppColors.danger)),
            ),
          if (locked)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text(l.customerLockedNote, style: theme.textTheme.bodySmall),
            ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              key: const ValueKey('pick-sale-date'),
              leading: const Icon(Icons.calendar_today_outlined),
              title: Text(f.relativeDay(_date)),
              subtitle: Text(f.fullDate(_date)),
              trailing: TextButton(onPressed: _pickDate, child: Text(l.change)),
              onTap: _pickDate,
            ),
          ),
          const SizedBox(height: 8),
          Text(l.productsSold, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          for (var i = 0; i < _lines.length; i++)
            _LineCard(
              key: ObjectKey(_lines[i]),
              index: i,
              line: _lines[i],
              showErrors: _showErrors,
              canRemove: _lines.length > 1,
              onChanged: () => setState(() {}),
              onPickProduct: () => _pickProduct(_lines[i]),
              onPickUnit: () => _pickUnitFor(_lines[i]),
              onRemove: () => setState(() => _lines.removeAt(i).dispose()),
            ),
          OutlinedButton.icon(
            key: const ValueKey('add-line'),
            onPressed: () => setState(() => _lines.add(_Line())),
            icon: const Icon(Icons.add),
            label: Text(l.addAnotherProduct),
          ),
          const SizedBox(height: 16),
          Card(
            color: AppColors.seed,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(child: Text(l.grandTotal, style: theme.textTheme.titleMedium?.copyWith(color: Colors.white70))),
                  FittedBox(
                    child: Text(
                      f.money(_grandTotal),
                      key: const ValueKey('grand-total'),
                      style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _remarks,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: '${l.remarks} (${l.optional})', alignLabelWithHint: true),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const ValueKey('save-sale'),
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
            icon: _saving
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : const Icon(Icons.check_circle_outline, size: 26),
            label: Text(_editing ? l.saveChanges : l.saveSale, style: const TextStyle(fontSize: 19)),
          ),
        ],
      ),
    );
  }
}

class _LineCard extends ConsumerWidget {
  const _LineCard({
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
  final _Line line;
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
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: productMissing ? AppColors.danger : AppColors.border, width: productMissing ? 2 : 1.4),
                    ),
                    child: InkWell(
                      key: ValueKey('pick-product-$index'),
                      borderRadius: BorderRadius.circular(12),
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
                                style: theme.textTheme.titleMedium?.copyWith(color: name == null ? AppColors.textMuted : null),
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
                Expanded(flex: 4, child: UnitSelector(unit: line.unit, onTap: onPickUnit)),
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

/// Bottom sheet with the active products; the owner can add a new one.
class _ProductPicker extends ConsumerWidget {
  const _ProductPicker({this.selectedId});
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
                final active = [for (final p in list) if (!p.isArchived) p];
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
