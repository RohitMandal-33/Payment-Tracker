import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/cards.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';
import '../domain/person_models.dart';
import 'people_providers.dart';

class PeopleScreen extends ConsumerStatefulWidget {
  const PeopleScreen({super.key});

  @override
  ConsumerState<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends ConsumerState<PeopleScreen> {
  final _search = TextEditingController();
  PersonCategory? _category;
  bool _archived = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _addPerson() async {
    final id = await context.push<String>('/people/new');
    if (id != null && mounted) await context.push<void>('/people/$id');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final filter = PeopleFilter(query: _search.text, category: _category, archived: _archived);
    final people = ref.watch(peopleListProvider(filter));

    return Scaffold(
      appBar: AppBar(
        title: Text(_archived ? l.archivedPeople : l.peopleTitle),
        actions: [
          IconButton(
            tooltip: l.showArchived,
            isSelected: _archived,
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: const Icon(Icons.inventory_2),
            onPressed: () => setState(() => _archived = !_archived),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addPerson,
        icon: const Icon(Icons.person_add_alt_1),
        label: Text(l.addPerson),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l.searchPeople,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
          ),
          PersonCategoryFilter(selected: _category, onChanged: (c) => setState(() => _category = c)),
          const SizedBox(height: 8),
          Expanded(
            child: people.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorView(e, onRetry: () => ref.invalidate(peopleListProvider(filter))),
              data: (list) {
                if (list.isEmpty) {
                  final searching = _search.text.isNotEmpty || _category != null;
                  return EmptyState(
                    icon: _archived ? Icons.inventory_2_outlined : Icons.groups_outlined,
                    title: searching
                        ? l.noResults
                        : _archived
                            ? l.noArchivedPeople
                            : l.noPeopleYet,
                    message: searching || _archived ? null : l.noPeopleHint,
                    action: searching || _archived
                        ? null
                        : FilledButton.icon(
                            onPressed: _addPerson,
                            icon: const Icon(Icons.person_add_alt_1),
                            label: Text(l.addPerson),
                          ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final s = list[i];
                    return PersonCard(
                      stats: s,
                      onTap: () => context.push<void>('/people/${s.person.id}'),
                      onQuickPay: _archived ? null : () => context.push<void>('/payment/new?personId=${s.person.id}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet to choose a person. Recently paid people come first.
/// Returns the chosen person ID.
Future<String?> showPersonPicker(BuildContext context, {String? selectedId}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, controller) => _PersonPicker(scroll: controller, selectedId: selectedId),
    ),
  );
}

class _PersonPicker extends ConsumerStatefulWidget {
  const _PersonPicker({required this.scroll, this.selectedId});
  final ScrollController scroll;
  final String? selectedId;

  @override
  ConsumerState<_PersonPicker> createState() => _PersonPickerState();
}

class _PersonPickerState extends ConsumerState<_PersonPicker> {
  final _search = TextEditingController();
  PersonCategory? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _addNew() async {
    final id = await context.push<String>('/people/new');
    if (id != null && mounted) Navigator.of(context).pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final filter = PeopleFilter(query: _search.text, category: _category);
    final people = ref.watch(peopleListProvider(filter));
    final searching = _search.text.trim().isNotEmpty;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              Expanded(child: Text(l.choosePerson, style: Theme.of(context).textTheme.titleLarge)),
              TextButton.icon(onPressed: _addNew, icon: const Icon(Icons.person_add_alt_1), label: Text(l.addNewPerson)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _search,
            autofocus: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: l.searchPeople, prefixIcon: const Icon(Icons.search)),
          ),
        ),
        const SizedBox(height: 10),
        PersonCategoryFilter(selected: _category, onChanged: (c) => setState(() => _category = c)),
        const SizedBox(height: 8),
        Expanded(
          child: people.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorView(e),
            data: (list) {
              if (list.isEmpty) {
                return EmptyState(
                  icon: Icons.person_search_outlined,
                  title: searching || _category != null ? l.noResults : l.noPeopleYet,
                  action: FilledButton.icon(
                    onPressed: _addNew,
                    icon: const Icon(Icons.person_add_alt_1),
                    label: Text(l.addNewPerson),
                  ),
                );
              }
              final recent = <PersonWithStats>[];
              if (!searching && _category == null) {
                recent.addAll(
                  (list.where((s) => s.lastPaymentAt != null).toList()
                        ..sort((a, b) => b.lastPaymentAt!.compareTo(a.lastPaymentAt!)))
                      .take(5),
                );
              }
              final recentIds = recent.map((s) => s.person.id).toSet();
              final rest = list.where((s) => !recentIds.contains(s.person.id)).toList();
              return ListView(
                controller: widget.scroll,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  if (recent.isNotEmpty) ...[
                    SectionHeader(l.recentPeople),
                    for (final s in recent) _tile(s),
                  ],
                  if (rest.isNotEmpty) ...[
                    if (recent.isNotEmpty) SectionHeader(l.allPeople),
                    for (final s in rest) _tile(s),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _tile(PersonWithStats s) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Card(
      color: s.person.id == widget.selectedId ? Theme.of(context).colorScheme.primaryContainer : null,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: ValueKey('pick-${s.person.id}'),
        leading: InitialAvatar(
          name: s.person.name,
          color: Theme.of(context).colorScheme.primary,
          background: Theme.of(context).colorScheme.primaryContainer,
        ),
        title: Text(s.person.name, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(personSubtitle(s.person, context.l10n)),
        trailing: s.person.id == widget.selectedId ? const Icon(Icons.check_circle) : null,
        onTap: () => Navigator.of(context).pop(s.person.id),
      ),
    ),
  );
}

/// Shows a snack after a person was saved.
void notifyPersonSaved(BuildContext context, String name) =>
    showSnack(context, context.l10n.personSaved(name));
