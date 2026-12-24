import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mycharacterlist/features/characters/character_providers.dart';
import 'package:mycharacterlist/features/randomizer/data/repositories/randomizer_repository_impl.dart';
import 'package:mycharacterlist/features/randomizer/domain/repositories/randomizer_repository.dart';

final randomizerRepositoryProvider = Provider<RandomizerRepository>(
  (ref) => RandomizerRepositoryImpl(
    characterRepository: ref.watch(characterRepositoryProvider),
  ),
);
