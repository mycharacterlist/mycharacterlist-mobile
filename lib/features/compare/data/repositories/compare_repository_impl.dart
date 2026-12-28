import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/characters/domain/repositories/character_repository.dart';
import 'package:mycharacterlist/features/characters/domain/repositories/character_reference_repository.dart';
import 'package:mycharacterlist/features/compare/domain/repositories/compare_repository.dart';

class CompareRepositoryImpl implements CompareRepository {
  const CompareRepositoryImpl({
    required CharacterRepository characterRepository,
    required CharacterReferenceRepository referenceRepository,
  }) : _characterRepository = characterRepository,
       _referenceRepository = referenceRepository;

  static const _pageSize = 200;

  final CharacterRepository _characterRepository;
  final CharacterReferenceRepository _referenceRepository;

  @override
  Future<List<Character>> getCharactersForCompare() async {
    // Summaries have no grades. Pages keep SQL queries within variable limits.
    final characters = <Character>[];

    while (true) {
      final page = await _characterRepository.getCharacterListItemsPage(
        offset: characters.length,
        limit: _pageSize,
      );
      characters.addAll(page);

      if (page.length < _pageSize) {
        return characters;
      }
    }
  }

  @override
  Future<List<String>> getAnimeTitlesForCompare() {
    return _referenceRepository.getAnimeTitles();
  }
}
