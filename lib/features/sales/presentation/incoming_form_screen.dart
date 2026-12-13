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
import 'sales_widgets.dart';

/// Record money received from a customer — cash, bank transfer or a cheque —
/// and say which sale(s) it settles.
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
  final _chequeNumber = TextEditingController();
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

  @override
  void initState() {
    super.initState();
    _customerId = widget.initialCustomerId;
    if (_customerId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _chooseCustomer());
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _remarks.dispose();
    _chequeNumber.dispose();
    _bank.dispose();
    for (final c in _allocControllers.values) {
      c.dispose();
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

  Future<void> _pickDate({required DateTime current, required bool allowFuture, required ValueChanged<DateTime> onPicked}) async {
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

  /// Fills the amounts oldest sale first, starting with the chosen sale.
  void _autoFill() {
    final ledger = ref.read(ledgerProvider).value;
    final customerId = _customerId;
    if (ledger == null || customerId == null) return;
    var left = Money.parse(_amount.text) ?? 0;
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

    final allocations = <AllocationInput>[];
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
    final customer = ref.read(ledgerProvider).value?.customers[_customerId!];
    try {
      await repo.addIncomingPayment(
        IncomingPaymentInput(
          customerId: _customerId!,
          method: _method,
          amount: amount,
          date: withTimeOf(_date, DateTime.now()),
          allocations: allocations,
          keepRemainderAsCredit: allocated < amount,
          remarks: _remarks.text,
          cheque: _method == IncomingMethod.cheque
              ? ChequeInput(
                  number: _chequeNumber.text,
                  bank: _bank.text,
                  chequeDate: _chequeDate,
                  depositDate: _depositDate,
                  imagePath: _photoPath,
                )
              : null,
        ),
        id: _draftId,
      );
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
    final allocated = _allocated();
    final remainder = amount - allocated;
    final banks = ledger?.bankNames() ?? const <String>[];
    final isCheque = _method == IncomingMethod.cheque;

    return Scaffold(
      appBar: AppBar(title: Text(l.newIncomingPayment)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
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
                setState(() {});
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
              TextFormField(
                key: const ValueKey('cheque-number'),
                controller: _chequeNumber,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                maxLength: 40,
                style: theme.textTheme.titleLarge,
                decoration: InputDecoration(labelText: l.chequeNumber, counterText: ''),
                validator: (v) => (v == null || v.trim().isEmpty) ? l.chequeNumberRequired : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('cheque-bank'),
                controller: _bank,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 80,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.issuingBank, counterText: ''),
                validator: (v) => (v == null || v.trim().isEmpty) ? l.bankRequired : null,
              ),
              if (banks.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final b in banks.take(6))
                      ActionChip(
                        label: Text(b),
                        onPressed: () => setState(() => _bank.text = b),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  key: const ValueKey('pick-cheque-date'),
                  leading: const Icon(Icons.edit_calendar_outlined),
                  title: Text(l.chequeDateLabel),
                  subtitle: Text('${f.fullDate(_chequeDate)}\n${l.chequeDateHint}'),
                  isThreeLine: true,
                  trailing: TextButton(
                    onPressed: () => _pickDate(current: _chequeDate, allowFuture: true, onPicked: (d) => _chequeDate = d),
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
                          onPressed: () => _pickDate(
                            current: _date,
                            allowFuture: false,
                            onPicked: (d) => _depositDate = d,
                          ),
                          child: Text(l.add),
                        )
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _depositDate = null),
                        ),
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
                              child: Image.file(File(_photoPath!), width: 40, height: 40, fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported_outlined)),
                            ),
                            IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _photoPath = null)),
                          ],
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                child: InfoBanner(
                  message: l.chequeNotMoneyYet,
                  icon: Icons.hourglass_top,
                ),
              ),
            ],
            SectionHeader(l.whatDoesThisSettle),
            if (_customerId == null)
              Text(l.chooseCustomerFirst, style: theme.textTheme.bodyMedium)
            else if (open.isEmpty)
              Text(l.noOpenSales, style: theme.textTheme.bodyMedium)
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
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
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
                  Text('${f.date(sale.sale.saleDate)} · ${l.saleOf(f.money(sale.sale.totalAmount))}',
                      style: theme.textTheme.bodySmall),
                  Text(l.canTakeUpTo(f.money(sale.money.open)),
                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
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
