import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/database/app_database.dart';
import '../domain/person_models.dart';

final peopleListProvider = StreamProvider.autoDispose.family<List<PersonWithStats>, PeopleFilter>(
  (ref, filter) => ref.watch(peopleRepositoryProvider).watchPeople(filter),
);

final personProvider = StreamProvider.autoDispose.family<Person?, String>(
  (ref, id) => ref.watch(peopleRepositoryProvider).watchPerson(id),
);

final deletedPeopleProvider = StreamProvider.autoDispose<List<Person>>(
  (ref) => ref.watch(peopleRepositoryProvider).watchDeletedPeople(),
);
