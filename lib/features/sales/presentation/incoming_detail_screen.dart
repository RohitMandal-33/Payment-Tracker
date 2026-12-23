import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/ledger_tokens.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/amount_input_formatter.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';
import '../data/cheque_photo.dart';
import '../domain/ledger.dart';
import '../domain/sales_models.dart';
import 'audit_trail.dart';
import 'bank_field.dart';
import 'collect_widgets.dart';
import 'sales_widgets.dart';

/// One received payment. For a cheque this is the place to deposit it,
/// confirm that it cleared, or mark it bounced.
class IncomingDetailScreen extends ConsumerWidget {
  const IncomingDetailScreen({super.key, required this.paymentId});
  final String paymentId;

  Future<void> _run(BuildContext context, Future<void> Function() action, String successMessage) async {
    final l = context.l10n;
    try {
      await action();
      if (context.mounted) showSnack(context, successMessage);
    } catch (e) {
      if (context.mounted) showSnack(context, errorMessage(e, l), error: true);
    }
  }

  Future<DateTime?> _askDate(BuildContext context, DateTime initial) {
    final today = dateOnly(DateTime.now());
    return showDatePicker(
      context: context,
      initialDate: initial.isAfter(today) ? today : initial,
      firstDate: DateTime(2000),
      lastDate: today,
      helpText: context.l10n.date,
    );
  }

  Future<void> _deposit(BuildContext context, WidgetRef ref, Cheque c) async {
    final l = context.l10n;
    final date = await _askDate(context, DateTime.now());
    if (date == null || !context.mounted) return;
    await _run(
      context,
      () => ref.read(salesRepositoryProvider).changeChequeStatus(c.id, ChequeStatus.deposited, date: dateOnly(date)),
      l.chequeMarkedDeposited,
    );
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref, ChequeDetails d) async {
    final l = context.l10n;
    final result = await showDialog<({DateTime date, int amount, String? remarks})>(
      context: context,
      builder: (_) => FormatPrefs.revealed(child: _ConfirmDialog(details: d)),
    );
    if (result == null || !context.mounted) return;
    await _run(
      context,
      () => ref
          .read(salesRepositoryProvider)
          .confirmCheque(
            d.cheque.id,
            clearanceDate: result.date,
            confirmedAmount: result.amount,
            remarks: result.remarks,
          ),
      l.paymentConfirmedMessage(context.fmt.money(result.amount)),
    );
  }

  Future<void> _setStatus(
    BuildContext context,
    WidgetRef ref,
    Cheque c,
    ChequeStatus status, {
    required String title,
    required String message,
    required String done,
    bool destructive = false,
  }) async {
    final ok = await confirmDialog(
      context,
      title: title,
      message: message,
      confirmLabel: title,
      destructive: destructive,
    );
    if (!ok || !context.mounted) return;
    await _run(context, () => ref.read(salesRepositoryProvider).changeChequeStatus(c.id, status), done);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, PaymentRecord r) async {
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      title: l.deleteIncomingTitle,
      message: l.deleteIncomingMessage(context.fmt.money(r.payment.amount)),
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(salesRepositoryProvider).deletePayment(paymentId);
      if (!context.mounted) return;
      showSnack(context, '${l.incomingDeleted}. ${l.restoreHint}');
      context.pop();
    } catch (e) {
      if (context.mounted) showSnack(context, errorMessage(e, l), error: true);
    }
  }

  Future<void> _editCheque(BuildContext context, WidgetRef ref, Cheque c) async {
    final l = context.l10n;
    final input = await showDialog<ChequeInput>(
      context: context,
      builder: (_) => FormatPrefs.revealed(child: _EditChequeDialog(cheque: c)),
    );
    if (input == null || !context.mounted) return;
    await _run(context, () => ref.read(salesRepositoryProvider).updateCheque(c.id, input), l.chequeUpdated);
  }

  Future<void> _editAllocation(BuildContext context, WidgetRef ref, PaymentRecord r, LedgerSnapshot ledger) async {
    final l = context.l10n;
    final result = await showModalBottomSheet<({List<AllocationInput> list, bool credit})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: FormatPrefs.revealed(
          child: _AllocationSheet(record: r, ledger: ledger),
        ),
      ),
    );
    if (result == null || !context.mounted) return;
    await _run(
      context,
      () => ref
          .read(salesRepositoryProvider)
          .replaceAllocations(paymentId, result.list, keepRemainderAsCredit: result.credit),
      l.allocationUpdated,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final ledgerAsync = ref.watch(ledgerProvider);
    final ledger = ledgerAsync.value;
    final record = ledger?.payment(paymentId);
    final customer = record == null ? null : ledger!.customers[record.payment.customerId];
    if (ledger == null || record == null || customer == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ledgerAsync.isLoading
            ? const Center(child: CircularProgressIndicator())
            : EmptyState(icon: Icons.payments_outlined, title: l.recordNotFound),
      );
    }
    final p = record.payment;
    final c = record.cheque;
    final details = ledger.chequeOf(paymentId);
    final state = record.state;
    final saleById = {for (final s in ledger.sales) s.id: s};

    return Scaffold(
      appBar: AppBar(
        title: Text(c != null ? l.chequeDetailsTitle : l.incomingPaymentTitle),
        actions: [
          if (c != null)
            IconButton(
              key: const ValueKey('edit-cheque'),
              tooltip: l.editChequeDetails,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _editCheque(context, ref, c),
            ),
          IconButton(
            key: const ValueKey('delete-incoming'),
            tooltip: l.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, ref, record),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          Card(
            color: switch (state) {
              PaymentState.confirmed => AppColors.successBg,
              PaymentState.pending => AppColors.warningBg,
              PaymentState.voided => AppColors.dangerBg,
            },
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          f.money(p.amount),
                          key: const ValueKey('incoming-amount'),
                          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      if (c != null) ChequeStatusPill(c.status) else PaymentStatePill(state),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    switch (state) {
                      PaymentState.confirmed => l.stateConfirmedExplain,
                      PaymentState.pending => l.chequeNotMoneyYet,
                      PaymentState.voided => l.stateNotCountedExplain,
                    },
                    key: const ValueKey('state-explain'),
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  DetailRow(
                    label: l.customer,
                    value: customer.name,
                    child: InkWell(
                      onTap: () => context.push<void>('/customer/${customer.id}'),
                      child: Text(
                        customer.name,
                        style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.seed, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  DetailRow(label: l.method, value: methodLabel(p.method, l)),
                  if (c != null) ...[
                    if (hasChequeNumber(c.chequeNumber)) DetailRow(label: l.chequeNumber, value: c.chequeNumber),
                    DetailRow(label: l.issuingBank, value: c.bankName),
                    DetailRow(
                      label: l.chequeReceivedDate,
                      value: f.date(c.receivedDate),
                      secondary: f.secondaryDate(c.receivedDate),
                    ),
                    DetailRow(
                      label: l.chequeDateLabel,
                      value: f.date(c.chequeDate),
                      secondary: f.secondaryDate(c.chequeDate),
                    ),
                    DetailRow(
                      label: l.depositDate,
                      value: c.depositDate == null ? l.notYet : f.date(c.depositDate!),
                      secondary: c.depositDate == null ? null : f.secondaryDate(c.depositDate!),
                    ),
                    DetailRow(
                      label: l.clearanceDate,
                      value: c.clearanceDate == null ? l.notYet : f.date(c.clearanceDate!),
                      secondary: c.clearanceDate == null ? null : f.secondaryDate(c.clearanceDate!),
                    ),
                    if (c.confirmedAmount != null)
                      DetailRow(label: l.confirmedAmount, value: f.money(c.confirmedAmount!)),
                  ] else
                    DetailRow(
                      label: l.paymentDate,
                      value: f.date(p.paymentDate),
                      secondary: f.secondaryDate(p.paymentDate),
                    ),
                  ReferenceRow(p.id),
                  if ((c?.remarks ?? p.remarks) != null) DetailRow(label: l.remarks, value: (c?.remarks ?? p.remarks)!),
                  if (p.remarks != null && c?.remarks != null) DetailRow(label: l.notes, value: p.remarks!),
                  if (c?.imagePath != null && File(c!.imagePath!).existsSync())
                    DetailRow(
                      label: l.chequePhoto,
                      value: '',
                      child: GestureDetector(
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (_) => Dialog(child: InteractiveViewer(child: Image.file(File(c.imagePath!)))),
                        ),
                        child: ClipRRect(
                          borderRadius: AppRadius.controlAll,
                          child: Image.file(File(c.imagePath!), height: 120, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (c != null && details != null) ...[
            const SizedBox(height: 12),
            _ChequeActions(
              status: c.status,
              onDeposit: () => _deposit(context, ref, c),
              onConfirm: () => _confirm(context, ref, details),
              onBounced: () => _setStatus(
                context,
                ref,
                c,
                ChequeStatus.bounced,
                title: l.markBounced,
                message: l.markBouncedMessage,
                done: l.chequeMarkedBounced,
                destructive: true,
              ),
              onCancel: () => _setStatus(
                context,
                ref,
                c,
                ChequeStatus.cancelled,
                title: l.cancelCheque,
                message: l.cancelChequeMessage,
                done: l.chequeMarkedCancelled,
                destructive: true,
              ),
              onReopen: () => _setStatus(
                context,
                ref,
                c,
                ChequeStatus.received,
                title: l.backToReceived,
                message: l.backToReceivedMessage,
                done: l.chequeReopened,
              ),
              onUndeposit: () => _setStatus(
                context,
                ref,
                c,
                ChequeStatus.deposited,
                title: l.markNotCleared,
                message: l.markNotClearedMessage,
                done: l.chequeReopened,
              ),
            ),
            if (state == PaymentState.pending) ...[
              const SizedBox(height: 12),
              ChequeReminderCard(chequeId: c.id, chequeDate: c.chequeDate),
            ],
          ],
          SectionHeader(
            l.thisPaymentSettles,
            trailing: TextButton.icon(
              key: const ValueKey('change-allocation'),
              onPressed: () => _editAllocation(context, ref, record, ledger),
              icon: const Icon(Icons.tune),
              label: Text(l.change),
            ),
          ),
          if (record.allocations.isEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(l.settlesNothing, style: theme.textTheme.bodyMedium),
            )
          else
            Card(
              child: Column(
                children: [
                  for (final a in record.allocations)
                    if (saleById[a.saleId] != null)
                      ListTile(
                        title: Text(f.date(saleById[a.saleId]!.saleDate)),
                        subtitle: Text(l.saleOf(f.money(saleById[a.saleId]!.totalAmount))),
                        trailing: Text(f.money(a.allocatedAmount), style: theme.textTheme.titleSmall),
                        onTap: () => context.push<void>('/sale/${a.saleId}'),
                      ),
                ],
              ),
            ),
          if (record.credit > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: InfoBanner(
                message: l.paymentKeptAsCredit(f.money(record.credit)),
                icon: Icons.account_balance_wallet_outlined,
                color: AppColors.inInk,
                background: AppColors.inWash,
              ),
            ),
          AuditTrail(recordIds: [paymentId, ?c?.id]),
        ],
      ),
    );
  }
}

class _ChequeActions extends StatelessWidget {
  const _ChequeActions({
    required this.status,
    required this.onDeposit,
    required this.onConfirm,
    required this.onBounced,
    required this.onCancel,
    required this.onReopen,
    required this.onUndeposit,
  });

  final ChequeStatus status;
  final VoidCallback onDeposit;
  final VoidCallback onConfirm;
  final VoidCallback onBounced;
  final VoidCallback onCancel;
  final VoidCallback onReopen;
  final VoidCallback onUndeposit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final waiting = status == ChequeStatus.received || status == ChequeStatus.deposited;
    final big = FilledButton.styleFrom(minimumSize: const Size.fromHeight(60), backgroundColor: AppColors.success);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (waiting)
          FilledButton.icon(
            key: const ValueKey('confirm-payment'),
            style: big,
            onPressed: onConfirm,
            icon: const Icon(Icons.verified_outlined, size: 26),
            label: Text(l.confirmPayment),
          ),
        if (status == ChequeStatus.received) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const ValueKey('mark-deposited'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            onPressed: onDeposit,
            icon: const Icon(Icons.account_balance_outlined),
            label: Text(l.markDeposited),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            if (status == ChequeStatus.deposited)
              TextButton.icon(onPressed: onReopen, icon: const Icon(Icons.undo), label: Text(l.backToReceived)),
            if (status == ChequeStatus.cleared)
              TextButton.icon(
                key: const ValueKey('mark-not-cleared'),
                onPressed: onUndeposit,
                icon: const Icon(Icons.undo),
                label: Text(l.markNotCleared),
              ),
            if (status == ChequeStatus.bounced || status == ChequeStatus.cancelled)
              TextButton.icon(
                key: const ValueKey('reopen-cheque'),
                onPressed: onReopen,
                icon: const Icon(Icons.restart_alt),
                label: Text(l.reopenCheque),
              ),
            if (status != ChequeStatus.bounced && status != ChequeStatus.cancelled)
              TextButton.icon(
                key: const ValueKey('mark-bounced'),
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                onPressed: onBounced,
                icon: const Icon(Icons.error_outline),
                label: Text(l.markBounced),
              ),
            if (status != ChequeStatus.cancelled && status != ChequeStatus.cleared)
              TextButton.icon(
                key: const ValueKey('cancel-cheque'),
                style: TextButton.styleFrom(foregroundColor: AppColors.textMuted),
                onPressed: onCancel,
                icon: const Icon(Icons.block),
                label: Text(l.cancelCheque),
              ),
          ],
        ),
      ],
    );
  }
}

/// "Confirm Payment": actual clearance date, amount the bank paid, remarks.
class _ConfirmDialog extends StatefulWidget {
  const _ConfirmDialog({required this.details});
  final ChequeDetails details;

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  late final TextEditingController _amount = TextEditingController(
    text: Money.toInputText(widget.details.cheque.chequeAmount),
  );
  final _remarks = TextEditingController();
  DateTime _date = dateOnly(DateTime.now());
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _remarks.dispose();
    super.dispose();
  }

  void _done() {
    final l = context.l10n;
    final amount = Money.parse(_amount.text);
    if (amount == null) {
      setState(() => _error = l.invalidAmountError);
      return;
    }
    if (amount > widget.details.cheque.chequeAmount) {
      setState(() => _error = l.confirmedMoreThanCheque);
      return;
    }
    Navigator.of(context).pop((date: _date, amount: amount, remarks: _remarks.text));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final c = widget.details.cheque;
    final less = (Money.parse(_amount.text) ?? c.chequeAmount) < c.chequeAmount;
    return AlertDialog(
      title: Text(l.confirmPayment),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.confirmPaymentQuestion(f.money(c.chequeAmount), c.bankName),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            InkWell(
              key: const ValueKey('confirm-date'),
              onTap: () async {
                final today = dateOnly(DateTime.now());
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: today,
                  helpText: l.clearanceDate,
                );
                if (picked != null) setState(() => _date = dateOnly(picked));
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l.actualClearanceDate,
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                ),
                child: Text(f.fullDate(_date)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('confirm-amount'),
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: const [AmountInputFormatter()],
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                labelText: l.confirmedAmount,
                prefixText: '${l.currencySymbol} ',
                errorText: _error,
              ),
            ),
            if (less)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(l.confirmedLessNote, style: Theme.of(context).textTheme.bodySmall),
              ),
            const SizedBox(height: 12),
            TextField(
              controller: _remarks,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: '${l.remarks} (${l.optional})'),
            ),
          ],
        ),
      ),
      actionsOverflowDirection: VerticalDirection.down,
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          key: const ValueKey('confirm-payment-yes'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.success),
          onPressed: _done,
          child: Text(l.confirmPayment),
        ),
      ],
    );
  }
}

class _EditChequeDialog extends StatefulWidget {
  const _EditChequeDialog({required this.cheque});
  final Cheque cheque;

  @override
  State<_EditChequeDialog> createState() => _EditChequeDialogState();
}

class _EditChequeDialogState extends State<_EditChequeDialog> {
  late final _bank = TextEditingController(text: widget.cheque.bankName);
  late final _remarks = TextEditingController(text: widget.cheque.remarks ?? '');
  late DateTime _chequeDate = dateOnly(widget.cheque.chequeDate);
  String? _photo;
  bool _photoInit = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _photo = widget.cheque.imagePath;
    _photoInit = true;
  }

  @override
  void dispose() {
    _bank.dispose();
    _remarks.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    assert(_photoInit);
    return AlertDialog(
      title: Text(l.editChequeDetails),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Form(
              key: _formKey,
              child: BankField(controller: _bank),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _chequeDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(DateTime.now().year + 2, 12, 31),
                );
                if (picked != null) setState(() => _chequeDate = dateOnly(picked));
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l.chequeDateLabel,
                  suffixIcon: const Icon(Icons.edit_calendar_outlined),
                ),
                child: Text(f.fullDate(_chequeDate)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _remarks,
              decoration: InputDecoration(labelText: l.remarks),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: Text(_photo == null ? l.noPhoto : l.photoAttached)),
                TextButton(
                  onPressed: () async {
                    final path = await pickAndStoreChequePhoto();
                    if (path != null && mounted) setState(() => _photo = path);
                  },
                  child: Text(_photo == null ? l.add : l.change),
                ),
                if (_photo != null)
                  IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _photo = null)),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.of(context).pop(
              ChequeInput(
                number: widget.cheque.chequeNumber, // not asked any more; kept as it was
                bank: _bank.text,
                chequeDate: _chequeDate,
                remarks: _remarks.text,
                imagePath: _photo,
              ),
            );
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}

/// Change which sales this payment settles (this is also how a customer's
/// credit is used).
class _AllocationSheet extends StatefulWidget {
  const _AllocationSheet({required this.record, required this.ledger});
  final PaymentRecord record;
  final LedgerSnapshot ledger;

  @override
  State<_AllocationSheet> createState() => _AllocationSheetState();
}

class _AllocationSheetState extends State<_AllocationSheet> {
  final _controllers = <String, TextEditingController>{};
  late final List<SaleWithDetails> _sales;
  bool _credit = false;

  @override
  void initState() {
    super.initState();
    final id = widget.record.payment.id;
    _sales = widget.ledger.openSales(widget.record.payment.customerId, ignorePaymentId: id);
    for (final s in _sales) {
      final current = widget.record.allocations
          .where((a) => a.saleId == s.sale.id)
          .fold(0, (x, a) => x + a.allocatedAmount);
      _controllers[s.sale.id] = TextEditingController(text: current > 0 ? Money.toInputText(current) : '');
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  int get _sum => _controllers.values.fold(0, (s, c) => s + (Money.parse(c.text) ?? 0));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final total = widget.record.amount;
    final remainder = total - _sum;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.thisPaymentSettles, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(l.allocationEditHelp(f.money(total)), style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            if (_sales.isEmpty) Text(l.noOpenSales, style: theme.textTheme.bodyMedium),
            for (final s in _sales)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.items.map((i) => i.productNameSnapshot).join(', '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${f.date(s.sale.saleDate)} · ${l.canTakeUpTo(f.money(s.money.open))}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 120,
                      child: TextField(
                        controller: _controllers[s.sale.id],
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: const [AmountInputFormatter()],
                        onChanged: (_) => setState(() {}),
                        textAlign: TextAlign.end,
                        decoration: InputDecoration(prefixText: '${l.currencySymbol} ', isDense: true),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Text(l.allocatedOfTotal(f.money(_sum), f.money(total)), style: theme.textTheme.titleSmall),
            if (remainder < 0) Text(l.errorOverAllocated, style: const TextStyle(color: AppColors.danger)),
            if (remainder > 0)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.keepAsCredit),
                subtitle: Text(l.unallocatedAmount(f.money(remainder))),
                value: _credit,
                onChanged: (v) => setState(() => _credit = v),
              ),
            const SizedBox(height: 10),
            FilledButton(
              key: const ValueKey('save-allocation'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              onPressed: remainder < 0 || (remainder > 0 && !_credit)
                  ? null
                  : () => Navigator.of(context).pop((
                      list: [
                        for (final e in _controllers.entries)
                          if ((Money.parse(e.value.text) ?? 0) > 0)
                            AllocationInput(saleId: e.key, amount: Money.parse(e.value.text)!),
                      ],
                      credit: remainder > 0,
                    )),
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }
}
