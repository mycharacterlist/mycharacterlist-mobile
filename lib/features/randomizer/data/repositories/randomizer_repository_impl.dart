import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/characters/domain/repositories/character_repository.dart';
import 'package:mycharacterlist/features/randomizer/data/sources/local/randomizer_settings_local_data_source.dart';
import 'package:mycharacterlist/features/randomizer/domain/entities/randomizer_animation.dart';
import 'package:mycharacterlist/features/randomizer/domain/entities/randomizer_selection.dart';
import 'package:mycharacterlist/features/randomizer/domain/repositories/randomizer_repository.dart';
import 'package:mycharacterlist/features/ranking_lists/domain/entities/ranking_list.dart';
import 'package:mycharacterlist/features/ranking_lists/domain/repositories/ranking_list_repository.dart';

class RandomizerRepositoryImpl implements RandomizerRepository {
  const RandomizerRepositoryImpl({
    required CharacterRepository characterRepository,
    required RankingListRepository rankingListRepository,
    required RandomizerSettingsLocalDataSource settingsLocalDataSource,
  }) : _characterRepository = characterRepository,
       _rankingListRepository = rankingListRepository,
       _settingsLocalDataSource = settingsLocalDataSource;

  static const _podiumSize = 3;

  final CharacterRepository _characterRepository;
  final RankingListRepository _rankingListRepository;
  final RandomizerSettingsLocalDataSource _settingsLocalDataSource;

  @override
  Future<List<RankingList>> getLists() => _rankingListRepository.getLists();

  @override
  Future<List<Character>> getCharactersForRandomizer(
    RandomizerSelection selection,
  ) async {
    final characters = await _characterRepository.getCharacterSummaries();
    if (selection.includesLibrary) {
      return characters;
    }

    final characterIds = await _getRankedCharacterIds(selection);
    return characters
        .where((character) => characterIds.contains(character.id))
        .toList();
  }

  @override
  Future<Character?> getCharacterById(String id) {
    return _characterRepository.getCharacterById(id);
  }

  @override
  Future<RandomizerAnimation?> getAnimation() {
    return _settingsLocalDataSource.getAnimation();
  }

  @override
  Future<void> saveAnimation(RandomizerAnimation animation) {
    return _settingsLocalDataSource.saveAnimation(animation);
  }

  Future<Set<String>> _getRankedCharacterIds(
    RandomizerSelection selection,
  ) async {
    // The podium covers every list, not only the selected ones.
    final listIds = selection.includesPodium
        ? (await getLists()).map((list) => list.id)
        : selection.listIds;
    final characterIds = <String>{};

    for (final listId in listIds) {
      final isListSelected = selection.listIds.contains(listId);
      final rankedCharacters = await _rankingListRepository.getRankedCharacters(
        listId,
      );

      for (final rankedCharacter in rankedCharacters) {
        if (isListSelected || rankedCharacter.position <= _podiumSize) {
          characterIds.add(rankedCharacter.characterId);
        }
      }
    }

    return characterIds;
  }
}
