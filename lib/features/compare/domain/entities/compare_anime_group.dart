import 'package:mycharacterlist/features/characters/domain/entities/character.dart';

class CompareAnimeGroup {
  const CompareAnimeGroup({required this.title, required this.characters});

  final String title;

  /// Sorted by overall grade, the best character first.
  final List<Character> characters;
}
