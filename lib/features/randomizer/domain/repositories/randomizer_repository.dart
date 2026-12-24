import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/randomizer/domain/entities/randomizer_animation.dart';
import 'package:mycharacterlist/features/randomizer/domain/entities/randomizer_selection.dart';
import 'package:mycharacterlist/features/ranking_lists/domain/entities/ranking_list.dart';

abstract interface class RandomizerRepository {
  Future<List<RankingList>> getLists();

  /// Unique characters from all selected sources.
  Future<List<Character>> getCharactersForRandomizer(
    RandomizerSelection selection,
  );

  Future<Character?> getCharacterById(String id);

  Future<RandomizerAnimation?> getAnimation();

  Future<void> saveAnimation(RandomizerAnimation animation);
}
