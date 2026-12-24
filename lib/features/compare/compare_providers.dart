import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mycharacterlist/core/text/text_editing_utils.dart';
import 'package:mycharacterlist/features/characters/character_providers.dart';
import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/compare/data/repositories/compare_repository_providers.dart';
import 'package:mycharacterlist/features/compare/domain/entities/compare_anime_group.dart';
import 'package:mycharacterlist/features/compare/domain/entities/compare_subject.dart';
import 'package:mycharacterlist/features/compare/domain/services/character_compare_service.dart';

final compareCharactersProvider = FutureProvider.autoDispose<List<Character>>((
  ref,
) {
  return ref.watch(compareRepositoryProvider).getCharactersForCompare();
});

final compareAnimeTitlesProvider = FutureProvider.autoDispose<List<String>>((
  ref,
) {
  return ref.watch(compareRepositoryProvider).getAnimeTitlesForCompare();
});

final compareAnimeGroupsProvider =
    FutureProvider.autoDispose<List<CompareAnimeGroup>>((ref) async {
  final (characters, definitions) = await (
    ref.watch(compareCharactersProvider.future),
    ref.watch(gradeDefinitionsProvider.future),
  ).wait;
  final charactersByAnime = <String, List<Character>>{};

  for (final character in characters) {
    final key = normalizeSearchText(character.sourceTitle);
    if (key.isNotEmpty) {
      charactersByAnime.putIfAbsent(key, () => []).add(character);
    }
  }

  final sortedKeys = charactersByAnime.keys.toList()..sort();
  return [
    for (final key in sortedKeys)
      CompareAnimeGroup(
        title: charactersByAnime[key]!.first.sourceTitle.trim(),
        characters: CharacterCompareService.sortByOverall(
          charactersByAnime[key]!,
          definitions,
        ),
      ),
  ];
});

final compareSubjectProvider = FutureProvider.autoDispose
    .family<CompareSubject?, String>((ref, characterId) async {
  final (character, rankings) = await (
    ref.watch(characterByIdProvider(characterId).future),
    ref.watch(characterRankingDisplaysProvider(characterId).future),
  ).wait;

  if (character == null) {
    return null;
  }

  // Rankings are sorted by position, so the first one is the highest.
  return CompareSubject(
    character: character,
    highestRank: rankings.firstOrNull?.position,
  );
});
