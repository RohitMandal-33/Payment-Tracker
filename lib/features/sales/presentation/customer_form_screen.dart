import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../shared/widgets/dialogs.dart';
import '../domain/sales_models.dart';

/// Add a customer, or edit one when [customerId] is given. Pops with the ID.
class CustomerFormScreen extends ConsumerStatefulWidget {
  const CustomerFormScreen({super.key, this.customerId});
  final String? customerId;

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _contact = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  final _draftId = const IdGenerator().newId();
  bool _saving = false;
  bool _loaded = false;

  bool get _editing => widget.customerId != null;

  @override
  void dispose() {
    for (final c in [_name, _contact, _phone, _address, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  void _load(Customer c) {
    if (_loaded) return;
    _loaded = true;
    _name.text = c.name;
    _contact.text = c.contactPerson ?? '';
    _phone.text = c.phone ?? '';
    _address.text = c.address ?? '';
    _notes.text = c.notes ?? '';
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final l = context.l10n;
    setState(() => _saving = true);
    final repo = ref.read(customersRepositoryProvider);
    final input = CustomerInput(
      name: _name.text,
      contactPerson: _contact.text,
      phone: _phone.text,
      address: _address.text,
      notes: _notes.text,
    );
    try {
      final String id;
      if (_editing) {
        id = widget.customerId!;
        await repo.updateCustomer(id, input);
      } else {
        id = await repo.addCustomer(input, id: _draftId);
      }
      if (!mounted) return;
      showSnack(context, _editing ? l.customerUpdated : l.customerSaved(_name.text.trim()));
      context.pop(id);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, errorMessage(e, l), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_editing) {
      final existing = ref.watch(ledgerProvider).value?.customers[widget.customerId!];
      if (existing != null) _load(existing);
      if (!_loaded) {
        return Scaffold(
          appBar: AppBar(title: Text(l.editCustomer)),
          body: const Center(child: CircularProgressIndicator()),
        );
      }
    }
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? l.editCustomer : l.newCustomer)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            TextFormField(
              key: const ValueKey('customer-name'),
              controller: _name,
              autofocus: !_editing,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              maxLength: 120,
              decoration: InputDecoration(labelText: l.customerName, counterText: ''),
              validator: (v) => (v == null || v.trim().isEmpty) ? l.nameRequiredError : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _contact,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: '${l.contactPerson} (${l.optional})'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: '${l.phone} (${l.optional})'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _address,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: '${l.address} (${l.optional})'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: '${l.notes} (${l.optional})', alignLabelWithHint: true),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const ValueKey('save-customer'),
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(60)),
              icon: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : const Icon(Icons.check_circle_outline, size: 26),
              label: Text(_editing ? l.saveChanges : l.saveCustomer, style: const TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
