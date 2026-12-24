import 'package:mycharacterlist/features/characters/domain/entities/character.dart';

abstract interface class RandomizerRepository {
  Future<List<Character>> getCharactersForRandomizer();
}
