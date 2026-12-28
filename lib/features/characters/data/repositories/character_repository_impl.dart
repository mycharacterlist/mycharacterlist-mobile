import 'package:mycharacterlist/core/storage/local_file_storage.dart';
import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/characters/domain/entities/character_fact.dart';
import 'package:mycharacterlist/features/characters/domain/repositories/character_repository.dart';
import 'package:mycharacterlist/features/characters/data/models/character_model.dart';
import 'package:mycharacterlist/features/characters/data/sources/local/character_local_data_source.dart';
import 'package:mycharacterlist/features/ranking_lists/domain/repositories/ranking_list_repository.dart';

class CharacterRepositoryImpl implements CharacterRepository {
  const CharacterRepositoryImpl({
    required CharacterLocalDataSource localDataSource,
    required LocalFileStorage localFileStorage,
    required RankingListRepository rankingListRepository,
  }) : _localDataSource = localDataSource,
       _localFileStorage = localFileStorage,
       _rankingListRepository = rankingListRepository;

  final CharacterLocalDataSource _localDataSource;
  final LocalFileStorage _localFileStorage;
  final RankingListRepository _rankingListRepository;

  @override
  Future<List<Character>> getCharacters() {
    return _localDataSource.getCharacters();
  }

  @override
  Future<List<Character>> getCharacterSummaries() {
    return _localDataSource.getCharacterSummaries();
  }

  @override
  Future<List<Character>> getCharacterSummariesPage({
    required int offset,
    required int limit,
  }) {
    return _localDataSource.getCharacterSummariesPage(
      offset: offset,
      limit: limit,
    );
  }

  @override
  Future<List<Character>> getCharacterListItemsPage({
    required int offset,
    required int limit,
  }) {
    return _localDataSource.getCharacterListItemsPage(
      offset: offset,
      limit: limit,
    );
  }

  @override
  Future<List<Character>> searchCharacterSummariesPage(
    String query, {
    required int offset,
    required int limit,
  }) {
    if (query.trim().isEmpty) {
      return _localDataSource.getCharacterSummariesPage(
        offset: offset,
        limit: limit,
      );
    }

    return _localDataSource.searchCharacterSummariesPage(
      query,
      offset: offset,
      limit: limit,
    );
  }

  @override
  Future<List<Character>> searchCharacterListItemsPage(
    String query, {
    required int offset,
    required int limit,
  }) {
    if (query.trim().isEmpty) {
      return _localDataSource.getCharacterListItemsPage(
        offset: offset,
        limit: limit,
      );
    }

    return _localDataSource.searchCharacterListItemsPage(
      query,
      offset: offset,
      limit: limit,
    );
  }

  @override
  Future<List<Character>> getCharactersPage({
    required int offset,
    required int limit,
  }) {
    return _localDataSource.getCharactersPage(offset: offset, limit: limit);
  }

  @override
  Future<Character?> getCharacterById(String id) {
    return _localDataSource.getCharacterById(id);
  }

  @override
  Future<List<Character>> getCharactersByIds(List<String> ids) {
    return _localDataSource.getCharactersByIds(ids);
  }

  @override
  Future<List<Character>> searchCharacters(String query) {
    if (query.trim().isEmpty) {
      return _localDataSource.getCharacters();
    }

    return _localDataSource.searchCharacters(query);
  }

  @override
  Future<List<Character>> searchCharactersPage(
    String query, {
    required int offset,
    required int limit,
  }) {
    if (query.trim().isEmpty) {
      return _localDataSource.getCharactersPage(offset: offset, limit: limit);
    }

    return _localDataSource.searchCharactersPage(
      query,
      offset: offset,
      limit: limit,
    );
  }

  @override
  Future<void> saveCharacter(Character character) async {
    _validateFacts(character);
    final previousCharacter = await _localDataSource.getCharacterById(
      character.id,
    );

    final previousPaths = {
      previousCharacter?.mainImagePath,
      ...?previousCharacter?.galleryImagePaths,
    }.whereType<String>().toSet();

    final mainImagePath = await _saveImage(
      character.mainImagePath,
      characterId: character.id,
      previousPaths: previousPaths,
    );
    final galleryImagePaths = <String>[];
    for (final path in character.galleryImagePaths) {
      final savedPath = await _saveImage(
        path,
        characterId: character.id,
        previousPaths: previousPaths,
      );
      if (savedPath != null) {
        galleryImagePaths.add(savedPath);
      }
    }

    final savedCharacter = CharacterModel(
      id: character.id,
      name: character.name,
      sourceTitle: character.sourceTitle,
      description: character.description,
      age: character.age,
      height: character.height,
      japaneseName: character.japaneseName,
      archetype: character.archetype,
      gender: character.gender,
      personalNotes: character.personalNotes,
      mainImagePath: mainImagePath,
      galleryImagePaths: galleryImagePaths,
      grades: character.grades,
      facts: character.facts,
      createdAt: character.createdAt,
      updatedAt: character.updatedAt,
    );

    await _localDataSource.saveCharacter(savedCharacter);

    await _localFileStorage.deleteUnusedFiles(
      previousPaths: previousPaths,
      usedPaths: [mainImagePath, ...galleryImagePaths].whereType<String>(),
      characterFolder: character.id,
    );

    await _localFileStorage.syncCompressedManifest(
      character.id,
      [
        mainImagePath,
        ...galleryImagePaths,
      ].whereType<String>(),
    );

    await _localFileStorage.clearDraftsFolder();
  }

  /// Keeps the reference to an already saved image whose file is missing, so
  /// one lost image does not prevent saving the character.
  Future<String?> _saveImage(
    String? path, {
    required String characterId,
    required Set<String> previousPaths,
  }) async {
    if (previousPaths.contains(path) &&
        await _localFileStorage.resolveExistingImagePath(
              path,
              characterFolder: characterId,
            ) ==
            null) {
      return path;
    }

    return _localFileStorage.saveOptionalFile(path, folder: characterId);
  }

  @override
  Future<void> updateCharacterGalleryImagePaths({
    required String characterId,
    required List<String> imagePaths,
  }) async {
    final character = await _localDataSource.getCharacterById(characterId);
    if (character == null) {
      throw StateError('Character not found.');
    }

    final updatedPaths = imagePaths
        .where((path) => path.trim().isNotEmpty)
        .toList(growable: false);

    await _localDataSource.saveCharacter(
      CharacterModel.fromEntity(
        character.copyWith(
          galleryImagePaths: updatedPaths,
          updatedAt: DateTime.now(),
        ),
      ),
    );

    await _localFileStorage.deleteUnusedFiles(
      previousPaths: character.galleryImagePaths,
      usedPaths: [
        character.mainImagePath,
        ...updatedPaths,
      ].whereType<String>(),
      characterFolder: character.id,
    );

    await _localFileStorage.syncCompressedManifest(
      character.id,
      [
        character.mainImagePath,
        ...updatedPaths,
      ].whereType<String>(),
    );
  }

  void _validateFacts(Character character) {
    final keys = <String>{};

    for (final fact in character.facts) {
      final normalizedKey = fact.key.trim().toLowerCase();

      if (normalizedKey.isEmpty) {
        throw StateError('Fact name cannot be empty.');
      }

      if (!keys.add(normalizedKey)) {
        throw StateError('Fact names must be unique.');
      }

      switch (fact.type) {
        case CharacterFactType.text:
          if (fact.textValue == null) {
            throw StateError('Text fact must have a value.');
          }
          break;
        case CharacterFactType.grade:
          if (fact.numericValue == null ||
              fact.maxValue == null ||
              fact.maxValue! <= 0 ||
              fact.numericValue! < 0 ||
              fact.numericValue! > fact.maxValue!) {
            throw StateError('Fact grade must be between 0 and its maximum.');
          }
          break;
        default:
          throw StateError('Unsupported fact type.');
      }
    }
  }

  @override
  Future<void> deleteCharacter(String id) async {
    final character = await _localDataSource.getCharacterById(id);

    await _rankingListRepository.removeCharacterFromAllLists(id);
    await _localDataSource.deleteCharacter(id);

    if (character == null) {
      return;
    }

    await _localFileStorage.deleteFile(
      character.mainImagePath,
      characterFolder: character.id,
    );
    await _localFileStorage.deleteFiles(
      character.galleryImagePaths,
      characterFolder: character.id,
    );
    await _localFileStorage.deleteFolder(character.id);
  }

  @override
  Future<int> countCharactersWithSourceTitle(
    String sourceTitle, {
    String? excludeCharacterId,
  }) {
    return _localDataSource.countCharactersWithSourceTitle(
      sourceTitle,
      excludeCharacterId: excludeCharacterId,
    );
  }

  @override
  Future<void> renameSourceTitleForAll(
    String oldSourceTitle,
    String newSourceTitle,
  ) {
    return _localDataSource.renameSourceTitleForAll(
      oldSourceTitle,
      newSourceTitle,
    );
  }
}
