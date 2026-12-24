import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mycharacterlist/features/characters/character_providers.dart';
import 'package:mycharacterlist/features/randomizer/data/repositories/randomizer_repository_impl.dart';
import 'package:mycharacterlist/features/randomizer/data/sources/local/randomizer_settings_local_data_source.dart';
import 'package:mycharacterlist/features/randomizer/domain/repositories/randomizer_repository.dart';
import 'package:mycharacterlist/features/ranking_lists/data/repositories/ranking_list_repository_providers.dart';

final randomizerSettingsLocalDataSourceProvider =
    Provider<RandomizerSettingsLocalDataSource>(
      (ref) => const RandomizerSettingsLocalDataSource(),
    );

final randomizerRepositoryProvider = Provider<RandomizerRepository>(
  (ref) => RandomizerRepositoryImpl(
    characterRepository: ref.watch(characterRepositoryProvider),
    rankingListRepository: ref.watch(rankingListRepositoryProvider),
    settingsLocalDataSource: ref.watch(
      randomizerSettingsLocalDataSourceProvider,
    ),
  ),
);
