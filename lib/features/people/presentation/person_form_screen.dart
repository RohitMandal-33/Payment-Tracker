import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/ledger_tokens.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';
import '../domain/person_models.dart';
import 'people_providers.dart';

/// Add a new person, or edit an existing one when [personId] is given.
/// Pops with the person's ID so callers (such as the payment form) can use it.
class PersonFormScreen extends ConsumerStatefulWidget {
  const PersonFormScreen({super.key, this.personId});
  final String? personId;

  @override
  ConsumerState<PersonFormScreen> createState() => _PersonFormScreenState();
}

class _PersonFormScreenState extends ConsumerState<PersonFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  PersonCategory _category = PersonCategory.labour;
  bool _saving = false;
  bool _loaded = false;
  bool _categoryError = false;
  final _draftId = const IdGenerator().newId();

  bool get _editing => widget.personId != null;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _load(Person p) {
    if (_loaded) return;
    _loaded = true;
    _name.text = p.name;
    _phone.text = p.phone ?? '';
    _address.text = p.address ?? '';
    _notes.text = p.notes ?? '';
    _category = p.category;
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;
    final l = context.l10n;
    final repo = ref.read(peopleRepositoryProvider);
    final input = PersonInput(
      name: _name.text,
      category: _category,
      phone: _phone.text,
      address: _address.text,
      notes: _notes.text,
    );
    setState(() => _saving = true);
    try {
      final same = await repo.findSameName(_name.text, excludeId: widget.personId);
      if (same.isNotEmpty && mounted) {
        final ok = await confirmDialog(
          context,
          title: l.sameNameTitle,
          message: l.sameNameWarning(_name.text.trim()),
          confirmLabel: l.saveAnyway,
        );
        if (!ok) {
          if (mounted) setState(() => _saving = false);
          return;
        }
      }
      final String id;
      if (_editing) {
        await repo.updatePerson(widget.personId!, input);
        id = widget.personId!;
      } else {
        id = await repo.addPerson(input, id: _draftId);
      }
      if (!mounted) return;
      showSnack(context, l.personSaved(_name.text.trim()));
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
      final person = ref.watch(personProvider(widget.personId!));
      final value = person.value;
      if (value != null) _load(value);
      if (!_loaded) {
        return Scaffold(
          appBar: AppBar(title: Text(l.editPerson)),
          body: person.hasError ? ErrorView(person.error!) : const Center(child: CircularProgressIndicator()),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(_editing ? l.editPerson : l.newPerson)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            TextFormField(
              controller: _name,
              autofocus: !_editing,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              maxLength: 120,
              style: Theme.of(context).textTheme.titleMedium,
              decoration: InputDecoration(labelText: l.fullName, counterText: ''),
              validator: (v) => (v == null || v.trim().isEmpty) ? l.nameRequiredError : null,
            ),
            const SizedBox(height: 20),
            Text(l.category, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.6,
              children: [
                for (final c in PersonCategory.values)
                  _CategoryButton(
                    category: c,
                    selected: _category == c,
                    onTap: () => setState(() {
                      _category = c;
                      _categoryError = false;
                    }),
                  ),
              ],
            ),
            if (_categoryError)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l.category, style: const TextStyle(color: AppColors.danger)),
              ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: '${l.phone} (${l.optional})',
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _address,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: '${l.address} (${l.optional})',
                prefixIcon: const Icon(Icons.place_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: '${l.notes} (${l.optional})', alignLabelWithHint: true),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              key: const ValueKey('save-person'),
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.check),
              label: Text(l.savePerson),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({required this.category, required this.selected, required this.onTap});

  final PersonCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.category(category);
    return Material(
      color: selected ? AppColors.categoryBg(category) : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.controlAll,
        side: BorderSide(color: selected ? color : AppColors.fieldBorder, width: selected ? 2 : 1),
      ),
      child: InkWell(
        key: ValueKey('category-${category.name}'),
        borderRadius: AppRadius.controlAll,
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(personCategoryIcon(category), color: color),
            const SizedBox(width: 8),
            Text(
              category.label(context.l10n),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: selected ? color : AppColors.text),
            ),
          ],
        ),
      ),
    );
  }
}
