import 'package:mycharacterlist/features/characters/domain/entities/character.dart';

class CompareSubject {
  const CompareSubject({required this.character, this.highestRank});

  final Character character;

  /// Best position among all ranking lists, or null if the character is unranked.
  final int? highestRank;
}
