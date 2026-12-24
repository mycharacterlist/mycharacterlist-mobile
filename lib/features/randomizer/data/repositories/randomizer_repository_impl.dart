import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/characters/domain/repositories/character_repository.dart';
import 'package:mycharacterlist/features/randomizer/domain/repositories/randomizer_repository.dart';

class RandomizerRepositoryImpl implements RandomizerRepository {
  const RandomizerRepositoryImpl({
    required CharacterRepository characterRepository,
  }) : _characterRepository = characterRepository;

  final CharacterRepository _characterRepository;

  @override
  Future<List<Character>> getCharactersForRandomizer() {
    return _characterRepository.getCharacterSummaries();
  }
}
