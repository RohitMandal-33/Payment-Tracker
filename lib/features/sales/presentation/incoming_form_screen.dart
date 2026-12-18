import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/amount_input_formatter.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/amount_field.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';
import '../data/cheque_photo.dart';
import '../domain/sales_models.dart';
import 'bank_field.dart';
import 'sale_lines.dart';
import 'sales_widgets.dart';
import 'unit_picker.dart';

/// Record money received from a customer — cash, bank transfer or a cheque —
/// and say which sale(s) it settles. The goods sold can be entered here too:
/// they are saved as a sale (so the quantities are kept) that this payment
/// settles first. When the customer has no unpaid sales, they are required.
class IncomingFormScreen extends ConsumerStatefulWidget {
  const IncomingFormScreen({super.key, this.initialCustomerId, this.initialSaleId});

  final String? initialCustomerId;
  final String? initialSaleId;

  @override
  ConsumerState<IncomingFormScreen> createState() => _IncomingFormScreenState();
}

class _IncomingFormScreenState extends ConsumerState<IncomingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _remarks = TextEditingController();
  final _bank = TextEditingController();
  final _allocControllers = <String, TextEditingController>{};
  final String _draftId = const IdGenerator().newId();

  String? _customerId;
  IncomingMethod _method = IncomingMethod.cheque;
  DateTime _date = dateOnly(DateTime.now());
  DateTime _chequeDate = dateOnly(DateTime.now());
  DateTime? _depositDate;
  String? _photoPath;
  bool _credit = false;
  bool _autoAllocate = true;
  bool _saving = false;
  bool _customerMissing = false;
  bool _showAllocError = false;

  /// Goods sold with this payment, saved as a new sale.
  final _goodsLines = <SaleLineDraft>[];
  final String _saleDraftId = const IdGenerator().newId();
  List<String> _units = defaultUnits;
  bool _showGoodsErrors = false;

  /// Once the owner types the amount, the goods total never overwrites it.
  bool _amountEdited = false;

  @override
  void initState() {
    super.initState();
    _customerId = widget.initialCustomerId;
    ref.read(productsRepositoryProvider).knownUnits().then((u) {
      if (mounted) setState(() => _units = u);
    });
    if (_customerId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _chooseCustomer());
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _remarks.dispose();
    _bank.dispose();
    for (final c in _allocControllers.values) {
      c.dispose();
    }
    for (final line in _goodsLines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _chooseCustomer() async {
    if (!mounted) return;
    final id = await showCustomerPicker(context, selectedId: _customerId, includeArchived: true);
    if (id != null && mounted && id != _customerId) {
      setState(() {
        _customerId = id;
        _customerMissing = false;
        _clearAllocations();
        _autoAllocate = true;
        // Untouched goods lines follow the new customer's needs.
        _goodsLines.removeWhere((line) {
          if (!line.isBlank) return false;
          line.dispose();
          return true;
        });
      });
      _autoFill();
    }
  }

  void _clearAllocations() {
    for (final c in _allocControllers.values) {
      c.dispose();
    }
    _allocControllers.clear();
  }

  Future<void> _pickDate({
    required DateTime current,
    required bool allowFuture,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: allowFuture ? DateTime(today.year + 2, 12, 31) : today,
      helpText: context.l10n.date,
    );
    if (picked != null) setState(() => onPicked(dateOnly(picked)));
  }

  TextEditingController _allocController(String saleId) =>
      _allocControllers.putIfAbsent(saleId, () => TextEditingController());

  int _allocated() {
    var sum = 0;
    for (final c in _allocControllers.values) {
      sum += Money.parse(c.text) ?? 0;
    }
    return sum;
  }

  /// Lines with anything typed or chosen in them.
  List<SaleLineDraft> get _enteredGoods => [
    for (final line in _goodsLines)
      if (!line.isBlank) line,
  ];

  /// Value of the goods typed so far; unfinished lines count as nothing.
  int _goodsTotal() => _goodsLines.fold(0, (s, line) => s + (line.total ?? 0));

  /// The part of [amount] that pays for the goods sold with it: all of it,
  /// up to their value.
  int _goodsShare(int amount) {
    final total = _goodsTotal();
    if (total <= 0 || amount <= 0) return 0;
    return amount < total ? amount : total;
  }

  void _goodsChanged() {
    setState(() {
      _showGoodsErrors = false;
      final total = _goodsTotal();
      if (!_amountEdited && total > 0 && total <= Money.maxPaisa) _amount.text = Money.toInputText(total);
    });
    if (_autoAllocate) _autoFill();
  }

  Future<void> _pickGoodsProduct(SaleLineDraft line) async {
    if (await pickProductForLine(context, ref, line) && mounted) _goodsChanged();
  }

  Future<void> _pickGoodsUnit(SaleLineDraft line) async {
    final u = await pickUnit(context, current: line.unit, units: _units);
    if (u == null || !mounted) return;
    setState(() {
      line.unit = u;
      if (!_units.any((x) => x.toLowerCase() == u.toLowerCase())) _units = [..._units, u];
    });
  }

  void _addGoodsLine() => setState(() => _goodsLines.add(SaleLineDraft()));

  void _removeGoodsLine(int index) {
    setState(() => _goodsLines.removeAt(index).dispose());
    _goodsChanged();
  }

  /// Fills the amounts oldest sale first, starting with the chosen sale,
  /// after the goods sold with this payment have taken their part.
  void _autoFill() {
    final ledger = ref.read(ledgerProvider).value;
    final customerId = _customerId;
    if (ledger == null || customerId == null) return;
    final amount = Money.parse(_amount.text) ?? 0;
    var left = amount - _goodsShare(amount);
    final open = ledger.openSales(customerId);
    final first = widget.initialSaleId;
    open.sort((a, b) {
      if (a.sale.id == first) return -1;
      if (b.sale.id == first) return 1;
      return a.sale.saleDate.compareTo(b.sale.saleDate);
    });
    setState(() {
      for (final s in open) {
        final take = left < s.money.open ? left : s.money.open;
        _allocController(s.sale.id).text = take > 0 ? Money.toInputText(take) : '';
        left -= take;
      }
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final l = context.l10n;
    final valid = _formKey.currentState!.validate();
    if (_customerId == null) {
      setState(() => _customerMissing = true);
      return;
    }
    if (!valid) return;
    final amount = Money.parse(_amount.text);
    if (amount == null) return;

    final ledger = ref.read(ledgerProvider).value;
    final customer = ledger?.customers[_customerId!];
    // The same rule as the form shows: a customer with nothing unpaid must
    // have the goods sold entered, so the quantity is on record.
    final goodsRequired =
        ledger != null && customer != null && ledger.openSales(_customerId!).isEmpty && !customer.isArchived;
    final goods = _enteredGoods;
    if (goodsRequired && goods.isEmpty) {
      setState(() => _showGoodsErrors = true);
      showSnack(context, l.goodsSoldRequired, error: true);
      return;
    }
    if (goods.any((line) => !line.isValid)) {
      setState(() => _showGoodsErrors = true);
      showSnack(context, l.goodsLinesIncomplete, error: true);
      return;
    }
    if (_goodsTotal() > Money.maxPaisa) {
      showSnack(context, l.invalidAmountError, error: true);
      return;
    }

    final allocations = <AllocationInput>[];
    final goodsShare = goods.isEmpty ? 0 : _goodsShare(amount);
    if (goodsShare > 0) allocations.add(AllocationInput(saleId: _saleDraftId, amount: goodsShare));
    for (final e in _allocControllers.entries) {
      final v = Money.parse(e.value.text);
      if (v != null) allocations.add(AllocationInput(saleId: e.key, amount: v));
    }
    final allocated = allocations.fold(0, (s, a) => s + a.amount);
    if (allocated > amount) {
      setState(() => _showAllocError = true);
      showSnack(context, l.errorOverAllocated, error: true);
      return;
    }
    if (allocated < amount && !_credit) {
      setState(() => _showAllocError = true);
      showSnack(context, l.errorUnallocated(context.fmt.money(amount - allocated)), error: true);
      return;
    }

    setState(() => _saving = true);
    final repo = ref.read(salesRepositoryProvider);
    try {
      final receivedAt = withTimeOf(_date, DateTime.now());
      final payment = IncomingPaymentInput(
        customerId: _customerId!,
        method: _method,
        amount: amount,
        date: receivedAt,
        allocations: allocations,
        keepRemainderAsCredit: allocated < amount,
        remarks: _remarks.text,
        cheque: _method == IncomingMethod.cheque
            ? ChequeInput(bank: _bank.text, chequeDate: _chequeDate, depositDate: _depositDate, imagePath: _photoPath)
            : null,
      );
      if (goods.isEmpty) {
        await repo.addIncomingPayment(payment, id: _draftId);
      } else {
        final sale = SaleInput(customerId: _customerId!, date: receivedAt, lines: await saleLineInputs(ref, l, goods));
        await repo.addSaleWithPayment(sale, payment, saleId: _saleDraftId, paymentId: _draftId);
      }
      if (!mounted) return;
      showSnack(
        context,
        _method == IncomingMethod.cheque
            ? l.chequeSaved(context.fmt.money(amount), customer?.name ?? '')
            : l.incomingSaved(context.fmt.money(amount), customer?.name ?? ''),
      );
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
    final ledger = ref.watch(ledgerProvider).value;
    final customer = _customerId == null ? null : ledger?.customers[_customerId!];
    final open = (ledger != null && _customerId != null) ? ledger.openSales(_customerId!) : <SaleWithDetails>[];
    final amount = Money.parse(_amount.text) ?? 0;
    final archived = customer?.isArchived ?? false;
    final goodsRequired = customer != null && ledger != null && open.isEmpty && !archived;
    // A required goods section starts with one line to type into.
    if (goodsRequired && _goodsLines.isEmpty) _goodsLines.add(SaleLineDraft());
    final goodsTotal = _goodsTotal();
    final goodsShare = _goodsShare(amount);
    final allocated = _allocated() + goodsShare;
    final remainder = amount - allocated;
    final isCheque = _method == IncomingMethod.cheque;

    return Scaffold(
      appBar: AppBar(title: Text(l.newIncomingPayment)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Text(l.customer, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            CustomerSelector(customer: customer, error: _customerMissing, onTap: _chooseCustomer),
            if (_customerMissing)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(l.chooseCustomerFirst, style: const TextStyle(color: AppColors.danger)),
              ),
            const SizedBox(height: 18),
            Text(l.howPaid, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in IncomingMethod.values)
                  ChoiceChip(
                    key: ValueKey('method-${m.name}'),
                    avatar: Icon(methodIcon(m), size: 18),
                    label: Text(methodLabel(m, l), style: const TextStyle(fontSize: 16)),
                    selected: _method == m,
                    onSelected: (_) => setState(() => _method = m),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            AmountField(
              controller: _amount,
              onChanged: (_) {
                setState(() => _amountEdited = true);
                if (_autoAllocate) _autoFill();
              },
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                key: const ValueKey('pick-received-date'),
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(isCheque ? l.chequeReceivedDate : l.paymentDate),
                subtitle: Text(f.fullDate(_date)),
                trailing: TextButton(
                  onPressed: () => _pickDate(current: _date, allowFuture: false, onPicked: (d) => _date = d),
                  child: Text(l.change),
                ),
                onTap: () => _pickDate(current: _date, allowFuture: false, onPicked: (d) => _date = d),
              ),
            ),
            if (isCheque) ...[
              SectionHeader(l.chequeDetails),
              BankField(controller: _bank, onChanged: () => setState(() {})),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  key: const ValueKey('pick-cheque-date'),
                  leading: const Icon(Icons.edit_calendar_outlined),
                  title: Text(l.chequeDateLabel),
                  subtitle: Text('${f.fullDate(_chequeDate)}\n${l.chequeDateHint}'),
                  isThreeLine: true,
                  trailing: TextButton(
                    onPressed: () =>
                        _pickDate(current: _chequeDate, allowFuture: true, onPicked: (d) => _chequeDate = d),
                    child: Text(l.change),
                  ),
                  onTap: () => _pickDate(current: _chequeDate, allowFuture: true, onPicked: (d) => _chequeDate = d),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.account_balance_outlined),
                  title: Text(l.depositDateOptional),
                  subtitle: Text(_depositDate == null ? l.notDepositedYet : f.fullDate(_depositDate!)),
                  trailing: _depositDate == null
                      ? TextButton(
                          onPressed: () =>
                              _pickDate(current: _date, allowFuture: false, onPicked: (d) => _depositDate = d),
                          child: Text(l.add),
                        )
                      : IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _depositDate = null)),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: Text(l.chequePhotoOptional),
                  subtitle: _photoPath == null ? Text(l.photoStaysOnPhone) : Text(_photoPath!.split('/').last),
                  trailing: _photoPath == null
                      ? TextButton(
                          onPressed: () async {
                            final path = await pickAndStoreChequePhoto();
                            if (path != null && mounted) setState(() => _photoPath = path);
                          },
                          child: Text(l.add),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.file(
                                File(_photoPath!),
                                width: 40,
                                height: 40,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported_outlined),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(() => _photoPath = null),
                            ),
                          ],
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                child: InfoBanner(message: l.chequeNotMoneyYet, icon: Icons.hourglass_top),
              ),
            ],
            SectionHeader(l.whatDoesThisSettle),
            if (_customerId == null)
              Text(l.chooseCustomerFirst, style: theme.textTheme.bodyMedium)
            else if (open.isEmpty)
              Text(archived ? l.noOpenSales : l.noOpenSalesEnterGoods, style: theme.textTheme.bodyMedium)
            else ...[
              Row(
                children: [
                  Expanded(child: Text(l.allocationHelp, style: theme.textTheme.bodySmall)),
                  TextButton.icon(
                    onPressed: () {
                      _autoAllocate = true;
                      _autoFill();
                    },
                    icon: const Icon(Icons.auto_fix_high),
                    label: Text(l.fillAutomatically),
                  ),
                ],
              ),
              for (final s in open)
                _AllocationRow(
                  key: ValueKey('alloc-${s.sale.id}'),
                  sale: s,
                  controller: _allocController(s.sale.id),
                  onChanged: () => setState(() => _autoAllocate = false),
                ),
            ],
            if (_customerId != null && _goodsLines.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(l.goodsSoldTitle, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(l.goodsSoldHelp, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              for (var i = 0; i < _goodsLines.length; i++)
                SaleLineCard(
                  key: ObjectKey(_goodsLines[i]),
                  index: i,
                  line: _goodsLines[i],
                  showErrors: _showGoodsErrors,
                  canRemove: _goodsLines.length > 1 || !goodsRequired,
                  onChanged: _goodsChanged,
                  onPickProduct: () => _pickGoodsProduct(_goodsLines[i]),
                  onPickUnit: () => _pickGoodsUnit(_goodsLines[i]),
                  onRemove: () => _removeGoodsLine(i),
                ),
              OutlinedButton.icon(
                key: const ValueKey('add-goods-line'),
                onPressed: _addGoodsLine,
                icon: const Icon(Icons.add),
                label: Text(l.addAnotherProduct),
              ),
              if (goodsTotal > 0)
                Card(
                  key: const ValueKey('goods-sold-summary'),
                  color: AppColors.softCream,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.goodsSoldTotal(f.money(goodsTotal)),
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        if (amount > 0) ...[
                          const SizedBox(height: 4),
                          Text(
                            goodsShare < goodsTotal
                                ? l.goodsSoldPartPaid(f.money(goodsShare), f.money(goodsTotal - goodsShare))
                                : l.goodsSoldFullyPaid,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ] else if (_customerId != null && !archived && open.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: OutlinedButton.icon(
                  key: const ValueKey('add-goods-sold'),
                  onPressed: _addGoodsLine,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(l.addGoodsSold),
                ),
              ),
            if (amount > 0 && _customerId != null) ...[
              const SizedBox(height: 8),
              Card(
                color: remainder == 0
                    ? AppColors.successBg
                    : remainder < 0
                    ? AppColors.dangerBg
                    : AppColors.warningBg,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.allocatedOfTotal(f.money(allocated), f.money(amount)), style: theme.textTheme.titleSmall),
                      if (remainder < 0)
                        Text(l.errorOverAllocated, style: const TextStyle(color: AppColors.danger))
                      else if (remainder > 0) ...[
                        const SizedBox(height: 4),
                        Text(l.unallocatedAmount(f.money(remainder)), style: theme.textTheme.bodyMedium),
                        SwitchListTile(
                          key: const ValueKey('keep-credit'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(l.keepAsCredit),
                          subtitle: Text(l.keepAsCreditHelp),
                          value: _credit,
                          onChanged: (v) => setState(() => _credit = v),
                        ),
                        if (_showAllocError && !_credit)
                          Text(l.errorUnallocated(f.money(remainder)), style: const TextStyle(color: AppColors.danger)),
                      ],
                    ],
                  ),
                ),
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
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const ValueKey('save-incoming'),
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
              icon: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : const Icon(Icons.check_circle_outline, size: 26),
              label: Text(isCheque ? l.saveCheque : l.saveIncomingPayment, style: const TextStyle(fontSize: 19)),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllocationRow extends StatelessWidget {
  const _AllocationRow({super.key, required this.sale, required this.controller, required this.onChanged});

  final SaleWithDetails sale;
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final entered = Money.parse(controller.text) ?? 0;
    final tooMuch = entered > sale.money.open;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sale.items.map((i) => i.productNameSnapshot).join(', '),
                    style: theme.textTheme.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${f.date(sale.sale.saleDate)} · ${l.saleOf(f.money(sale.sale.totalAmount))}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    l.canTakeUpTo(f.money(sale.money.open)),
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 130,
              child: TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: const [AmountInputFormatter()],
                onChanged: (_) => onChanged(),
                textAlign: TextAlign.end,
                decoration: InputDecoration(
                  prefixText: '${l.currencySymbol} ',
                  errorText: tooMuch ? l.tooMuch : null,
                  isDense: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
