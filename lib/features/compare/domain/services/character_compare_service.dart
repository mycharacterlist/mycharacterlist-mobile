import 'package:mycharacterlist/features/characters/domain/entities/character.dart';
import 'package:mycharacterlist/features/characters/domain/entities/grade_definition.dart';
import 'package:mycharacterlist/features/characters/domain/services/character_grade_service.dart';
import 'package:mycharacterlist/features/compare/domain/entities/compare_stat.dart';
import 'package:mycharacterlist/features/compare/domain/entities/compare_subject.dart';

class CharacterCompareService {
  const CharacterCompareService._();

  static const _missingValue = '—';

  /// Grade rows come from [definitions], so custom grades appear automatically.
  static List<CompareStat> buildStats({
    required CompareSubject? left,
    required CompareSubject? right,
    required List<GradeDefinition> definitions,
  }) {
    final sortedDefinitions = [...definitions]
      ..sort((first, second) => first.position.compareTo(second.position));

    return [
      _numericStat(
        title: 'Overall grade',
        left: left,
        right: right,
        read: (subject) => _overall(subject.character, sortedDefinitions),
        format: _formatOverall,
      ),
      for (final definition in sortedDefinitions)
        _numericStat(
          title: definition.name,
          left: left,
          right: right,
          read: (subject) => subject.character.grades[definition.id] ?? 0,
        ),
      _numericStat(
        title: 'Highest rank position',
        left: left,
        right: right,
        read: (subject) => subject.highestRank,
        format: (value) => '#$value',
        lowerIsBetter: true,
      ),
      _textStat('Age', left, right, (character) => character.age),
      _textStat('Height', left, right, (character) => character.height),
      _textStat(
        'Archetype',
        left,
        right,
        (character) => character.archetype,
        isLongText: true,
      ),
    ];
  }

  /// The best character goes first, equal ones keep their original order.
  static List<Character> sortByOverall(
    List<Character> characters,
    List<GradeDefinition> definitions,
  ) {
    final entries = [
      for (final (index, character) in characters.indexed)
        (
          index: index,
          character: character,
          overall: _overall(character, definitions) ?? 0,
        ),
    ]..sort((first, second) {
        final byOverall = second.overall.compareTo(first.overall);
        return byOverall != 0 ? byOverall : first.index.compareTo(second.index);
      });

    return [for (final entry in entries) entry.character];
  }

  static CompareStat _numericStat({
    required String title,
    required CompareSubject? left,
    required CompareSubject? right,
    required num? Function(CompareSubject subject) read,
    String Function(num value)? format,
    bool lowerIsBetter = false,
  }) {
    final leftValue = left == null ? null : read(left);
    final rightValue = right == null ? null : read(right);

    String display(CompareSubject? subject, num? value) {
      if (subject == null) {
        return '';
      }
      if (value == null) {
        return _missingValue;
      }
      return format?.call(value) ?? '$value';
    }

    return CompareStat(
      title: title,
      leftValue: display(left, leftValue),
      rightValue: display(right, rightValue),
      outcome: left == null || right == null
          ? CompareOutcome.notCompared
          : _compare(leftValue, rightValue, lowerIsBetter: lowerIsBetter),
    );
  }

  static CompareStat _textStat(
    String title,
    CompareSubject? left,
    CompareSubject? right,
    String Function(Character character) read, {
    bool isLongText = false,
  }) {
    String display(CompareSubject? subject) {
      if (subject == null) {
        return '';
      }
      final value = read(subject.character).trim();
      return value.isEmpty ? _missingValue : value;
    }

    return CompareStat(
      title: title,
      leftValue: display(left),
      rightValue: display(right),
      isLongText: isLongText,
    );
  }

  static CompareOutcome _compare(
    num? left,
    num? right, {
    required bool lowerIsBetter,
  }) {
    if (left == right) {
      return CompareOutcome.equal;
    }
    if (left == null) {
      return CompareOutcome.rightBetter;
    }
    if (right == null) {
      return CompareOutcome.leftBetter;
    }

    final isLeftBetter = lowerIsBetter ? left < right : left > right;
    return isLeftBetter ? CompareOutcome.leftBetter : CompareOutcome.rightBetter;
  }

  /// Rounded before comparing so equal-looking values are never highlighted.
  static double? _overall(
    Character character,
    List<GradeDefinition> definitions,
  ) {
    final overall = CharacterGradeService.calculateOverall(
      definitions: definitions,
      grades: character.grades,
    );
    return overall == null ? null : CharacterGradeService.roundOverall(overall);
  }

  static String _formatOverall(num value) {
    final text = value.toStringAsFixed(2);
    return text.endsWith('0') ? text.substring(0, text.length - 1) : text;
  }
}
