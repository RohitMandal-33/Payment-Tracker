import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/amount_field.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../people/presentation/people_providers.dart';
import '../../people/presentation/people_screen.dart';
import '../domain/payment_models.dart';
import 'goods_fields.dart';
import 'payment_providers.dart';

/// Record a payment (or edit one when [paymentId] is given).
///
/// Flow: choose person → amount → Advance/Normal → purpose → Save.
class PaymentFormScreen extends ConsumerStatefulWidget {
  const PaymentFormScreen({super.key, this.paymentId, this.initialPersonId});

  final String? paymentId;
  final String? initialPersonId;

  @override
  ConsumerState<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends ConsumerState<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _purpose = TextEditingController();
  final _remarks = TextEditingController();
  final _purposeFocus = FocusNode();
  final _goods = GoodsDraft();

  /// Once the owner types an amount themselves, goods never overwrite it.
  bool _amountEdited = false;
  bool _showGoodsErrors = false;

  /// Created once per screen, so saving the same form twice stores one payment.
  final String _draftId = const IdGenerator().newId();

  String? _personId;
  PaymentType _type = PaymentType.normal;
  DateTime _date = dateOnly(DateTime.now());
  Payment? _original;
  List<String> _recentPurposes = const [];
  bool _saving = false;
  bool _loaded = false;
  bool _personMissing = false;

  bool get _editing => widget.paymentId != null;

  @override
  void initState() {
    super.initState();
    _personId = widget.initialPersonId;
    _loadRecentPurposes();
    if (!_editing && _personId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _choosePerson());
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _purpose.dispose();
    _remarks.dispose();
    _purposeFocus.dispose();
    _goods.dispose();
    super.dispose();
  }

  Future<void> _loadRecentPurposes() async {
    final recent = await ref.read(paymentsRepositoryProvider).recentPurposes(limit: 8);
    if (mounted) setState(() => _recentPurposes = recent);
  }

  void _loadExisting(PaymentWithPerson row) {
    if (_loaded) return;
    _loaded = true;
    final p = row.payment;
    _original = p;
    _personId = p.personId;
    _amount.text = Money.toInputText(p.amount);
    _type = p.paymentType;
    _purpose.text = p.purpose;
    _remarks.text = p.remarks ?? '';
    _date = dateOnly(p.paymentDate);
    _goods.load(p);
    _amountEdited = true;
  }

  Future<void> _choosePerson() async {
    if (!mounted) return;
    final id = await showPersonPicker(context, selectedId: _personId);
    if (id != null && mounted) {
      setState(() {
        _personId = id;
        _personMissing = false;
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

  /// The date picked, with the time of day the payment is saved.
  DateTime _timestamp() {
    final original = _original;
    if (original != null && isSameDay(original.paymentDate, _date)) return original.paymentDate;
    final timeSource = original?.paymentDate ?? DateTime.now();
    return withTimeOf(_date, timeSource);
  }

  /// A normal payment for goods is quantity × rate, until the owner types
  /// a different amount (for example when paying only part of it).
  void _goodsChanged() {
    setState(() {
      _showGoodsErrors = false;
      final value = _goods.value;
      if (_type == PaymentType.normal && !_amountEdited && value != null) {
        _amount.text = Money.toInputText(value);
      }
    });
  }

  void _pickPurpose(String purpose, {required bool isOther}) {
    setState(() {
      _purpose.text = isOther ? '' : purpose;
      _purpose.selection = TextSelection.collapsed(offset: _purpose.text.length);
    });
    if (isOther) _purposeFocus.requestFocus();
  }

  Future<void> _save() async {
    if (_saving) return;
    final l = context.l10n;
    final formValid = _formKey.currentState!.validate();
    if (_personId == null) {
      setState(() => _personMissing = true);
      return;
    }
    if (!formValid) return;
    final amount = Money.parse(_amount.text);
    if (amount == null) return;
    // Quantity and rate go together: both, or neither.
    if (!_goods.isEmpty && !_goods.isComplete) {
      setState(() => _showGoodsErrors = true);
      return;
    }

    setState(() => _saving = true);
    final person = await ref.read(peopleRepositoryProvider).getPerson(_personId!);
    if (!mounted) return;
    // A payment to a client records how much was bought or promised, and at
    // what rate, so the quantity is never missing from the record.
    if (person?.category == PersonCategory.client && !_goods.isComplete) {
      setState(() {
        _saving = false;
        _showGoodsErrors = true;
      });
      showSnack(context, l.goodsRequiredForClient, error: true);
      return;
    }
    final repo = ref.read(paymentsRepositoryProvider);
    final input = PaymentInput(
      personId: _personId!,
      amount: amount,
      type: _type,
      purpose: _purpose.text,
      remarks: _remarks.text,
      date: _timestamp(),
      goods: _goods.toInput(),
    );
    try {
      if (!_editing) {
        final duplicate = await repo.findRecentDuplicate(input);
        if (duplicate != null && mounted) {
          final ok = await confirmDialog(
            context,
            title: l.duplicateTitle,
            message: l.duplicatePaymentWarning(context.fmt.money(amount), person?.name ?? ''),
            confirmLabel: l.saveAgain,
          );
          if (!ok) {
            if (mounted) setState(() => _saving = false);
            return;
          }
        }
      }
      if (_editing) {
        await repo.updatePayment(widget.paymentId!, input);
      } else {
        // The same draft ID makes an accidental double submit store one payment.
        await repo.addPayment(input, id: _draftId);
      }
      if (!mounted) return;
      showSnack(
        context,
        _editing ? l.paymentUpdated : l.paymentSaved(context.fmt.money(amount), person?.name ?? ''),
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

    if (_editing) {
      final existing = ref.watch(paymentProvider(widget.paymentId!));
      final row = existing.value;
      if (row != null && row.payment.deletedAt == null) _loadExisting(row);
      if (!_loaded) {
        return Scaffold(
          appBar: AppBar(title: Text(l.editPayment)),
          body: existing.isLoading
              ? const Center(child: CircularProgressIndicator())
              : EmptyState(icon: Icons.receipt_long_outlined, title: l.recordNotFound),
        );
      }
    }

    final person = _personId == null ? null : ref.watch(personProvider(_personId!)).value;

    final defaults = purposeSuggestions(l);
    final extras = _recentPurposes.where((p) => !defaults.contains(p)).take(3).toList();
    final otherLabel = l.purposeOther;

    return Scaffold(
      appBar: AppBar(title: Text(_editing ? l.editPayment : l.newPayment)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Text(l.selectPerson, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            _PersonSelector(
              person: person,
              error: _personMissing,
              onTap: _choosePerson,
            ),
            if (_personMissing)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(l.choosePersonFirst, style: const TextStyle(color: AppColors.danger)),
              ),
            const SizedBox(height: 18),
            AmountField(
              controller: _amount,
              autofocus: widget.initialPersonId != null && !_editing,
              onChanged: (_) => setState(() => _amountEdited = true),
            ),
            const SizedBox(height: 18),
            Text(l.paymentType, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            PaymentTypeSelector(
              value: _type,
              onChanged: (t) => setState(() {
                _type = t;
                // An advance is part of the goods value, so do not keep the
                // full value that was filled in for a normal payment.
                if (t == PaymentType.advance && !_amountEdited) _amount.clear();
                if (t == PaymentType.normal && !_amountEdited && _goods.value != null) {
                  _amount.text = Money.toInputText(_goods.value!);
                }
              }),
            ),
            if (person?.category == PersonCategory.client || !_goods.isEmpty)
              GoodsFields(
                draft: _goods,
                type: _type,
                advanceAmount: Money.parse(_amount.text),
                showErrors: _showGoodsErrors,
                required: person?.category == PersonCategory.client,
                onChanged: _goodsChanged,
              ),
            const SizedBox(height: 18),
            Text(l.purpose, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in [...extras, ...defaults])
                  ChoiceChip(
                    label: Text(s),
                    selected: s != otherLabel && _purpose.text.trim() == s,
                    onSelected: (_) => _pickPurpose(s, isOther: s == otherLabel),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _purpose,
              focusNode: _purposeFocus,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              maxLength: 200,
              decoration: InputDecoration(hintText: l.purposeHint, counterText: ''),
              validator: (v) => (v == null || v.trim().isEmpty) ? l.purposeRequiredError : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _remarks,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: '${l.remarks} (${l.optional})',
                hintText: l.remarksHint,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                key: const ValueKey('pick-date'),
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(f.relativeDay(_date)),
                subtitle: Text(f.fullDate(_date)),
                trailing: TextButton(onPressed: _pickDate, child: Text(l.change)),
                onTap: _pickDate,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const ValueKey('save-payment'),
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
              icon: _saving
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Icon(Icons.check_circle_outline, size: 26),
              label: Text(_editing ? l.saveChanges : l.savePayment, style: const TextStyle(fontSize: 19)),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonSelector extends StatelessWidget {
  const _PersonSelector({required this.person, required this.onTap, required this.error});

  final Person? person;
  final VoidCallback onTap;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: error ? AppColors.danger : AppColors.border, width: error ? 2 : 1.4),
      ),
      child: InkWell(
        key: const ValueKey('choose-person'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              if (person == null)
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.border,
                  child: Icon(Icons.person_search, color: AppColors.textMuted),
                )
              else
                InitialAvatar(
                  name: person!.name,
                  color: AppColors.category(person!.category),
                  background: AppColors.categoryBg(person!.category),
                ),
              const SizedBox(width: 14),
              Expanded(
                child: person == null
                    ? Text(l.tapToChoosePerson, style: theme.textTheme.titleMedium?.copyWith(color: AppColors.textMuted))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(person!.name, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          CategoryPill(person!.category),
                        ],
                      ),
              ),
              Text(person == null ? '' : l.change, style: theme.textTheme.labelLarge?.copyWith(color: AppColors.seed)),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
