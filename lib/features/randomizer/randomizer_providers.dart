import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/randomizer/data/repositories/randomizer_repository_providers.dart';

final randomizerCharactersProvider = FutureProvider.autoDispose<List<Character>>((
  ref,
) {
  return ref.watch(randomizerRepositoryProvider).getCharactersForRandomizer();
});
