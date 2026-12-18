import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';
import '../domain/sales_models.dart';
import 'sale_lines.dart';
import 'sales_widgets.dart';
import 'unit_picker.dart';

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
  final _lines = <SaleLineDraft>[SaleLineDraft()];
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
          SaleLineDraft(
            productId: i.productId,
            quantity: Qty.toInputText(i.quantityMilli),
            unit: i.unit,
            rate: Money.toInputText(i.ratePerUnit),
          )..savedName = i.productNameSnapshot,
      ]);
    if (_lines.isEmpty) _lines.add(SaleLineDraft());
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

  Future<void> _pickProduct(SaleLineDraft line) async {
    if (await pickProductForLine(context, ref, line) && mounted) setState(() {});
  }

  Future<void> _pickUnitFor(SaleLineDraft line) async {
    final u = await pickUnit(context, current: line.unit, units: _units);
    if (u == null || !mounted) return;
    setState(() {
      line.unit = u;
      if (!_units.any((x) => x.toLowerCase() == u.toLowerCase())) _units = [..._units, u];
    });
  }

  int get _grandTotal => _lines.fold(0, (s, l) => s + (l.total ?? 0));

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
    if (!_lines.every((line) => line.isValid)) return;
    if (_grandTotal > Money.maxPaisa) {
      showSnack(context, l.invalidAmountError, error: true);
      return;
    }

    setState(() => _saving = true);
    final repo = ref.read(salesRepositoryProvider);
    final input = SaleInput(
      customerId: _customerId!,
      date: _timestamp(),
      remarks: _remarks.text,
      lines: await saleLineInputs(ref, l, _lines),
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
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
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
            SaleLineCard(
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
            onPressed: () => setState(() => _lines.add(SaleLineDraft())),
            icon: const Icon(Icons.add),
            label: Text(l.addAnotherProduct),
          ),
          const SizedBox(height: 16),
          Card(
            color: AppColors.seed,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.grandTotal,
                          style: theme.textTheme.titleMedium?.copyWith(color: AppColors.background),
                        ),
                      ),
                      FittedBox(
                        child: Text(
                          f.money(_grandTotal),
                          key: const ValueKey('grand-total'),
                          style: AppText.amountTile.copyWith(color: Colors.white, fontSize: 24),
                        ),
                      ),
                    ],
                  ),
                  if (_grandTotal > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        l.inWords(f.words(_grandTotal)),
                        key: const ValueKey('grand-total-words'),
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.background),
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
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                  )
                : const Icon(Icons.check_circle_outline, size: 26),
            label: Text(_editing ? l.saveChanges : l.saveSale, style: const TextStyle(fontSize: 19)),
          ),
        ],
      ),
    );
  }
}
